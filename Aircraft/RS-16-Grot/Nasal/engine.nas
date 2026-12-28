# Silnik RD-9: rozrusznik, zaplon, odciecie paliwa, gaszenie i automatyczny start.
# Rozruch do 40% obrotow liczymy tutaj (/silnik/n1). Dopiero potem wlaczamy silnik w JSBSim, ktory podaje obroty, ciag i zuzycie.
# Czasy i obroty rozruchu sa przyblizone, nie pochodza z instrukcji RD-9.

var S = "/silnik/";
var C = "/controls/engines/engine[0]/";
var N_ZAPLON = 12;      # od tych obrotow mozna podac paliwo
var N_ROZRUSZNIK = 20;  # tyle osiaga sam rozrusznik
var N_JALOWY = 40;
var LIMIT = 45;         # najdluzsza praca rozrusznika [s]

var komunikat = func(t) { screen.log.write(jezyk.t(t), 1, 0.9, 0.5); }
var brak_paliwa = func { return (getprop("/consumables/fuel/total-fuel-lbs") or 0) < 1; }
# JSBSim wlacza silnik zawsze z pelnym gazem, wiec obroty ustawiamy zaraz potem wedlug przepustnicy
var jsb_wlacz = func {
    setprop("/fdm/jsbsim/propulsion/set-running", 0);
    var g = getprop("/controls/engines/engine[0]/throttle") or 0;
    g = g > 0.9 ? 1 : g / 0.9;
    setprop("/fdm/jsbsim/propulsion/engine[0]/n1", 40 + 60 * g);
    setprop("/fdm/jsbsim/propulsion/engine[0]/n2", 45 + 55 * g);
}     # 0 to numer silnika
var na_ziemi = func { return getprop("/gear/gear[1]/wow") or getprop("/gear/gear[2]/wow"); }

var czas = nil;
var czas_rozruchu = 0;
var guzik = 0;
var auto = 0;           # 0 nic, 1 czeka na obroty zaplonu, 2 czeka na bieg jalowy, 3 gaszenie
var auto_t = 0;

var stop_rozrusznika = func { setprop(S ~ "rozrusznik", 0); czas_rozruchu = 0; }

var rozrusznik = func {
    if (getprop(S ~ "pracuje")) { komunikat("Silnik juz pracuje"); return 0; }
    if (!elektryka.moze_krecic()) { komunikat("Brak pradu do rozrusznika: wlacz akumulator albo zasilanie lotniskowe"); return 0; }
    czas_rozruchu = 0;
    setprop(S ~ "rozrusznik", 1);
    return 1;
}

var krok = func {
    var t = getprop("/sim/time/elapsed-sec");
    var dt = czas == nil ? 0 : math.min(math.max(t - czas, 0), 0.5);
    czas = t;
    var n = getprop(S ~ "n1");
    var pracuje = getprop(S ~ "pracuje");
    var fdm = getprop("/engines/engine[0]/n1") or 0;

    # przycisk rozrusznika (klawisz s): wystarczy nacisnac
    var g = getprop(C ~ "starter") ? 1 : 0;
    if (g and !guzik) rozrusznik();
    guzik = g;
    if (dt == 0) return;
    if (getprop(S ~ "rozrusznik") and !elektryka.moze_krecic()) { stop_rozrusznika(); auto = 0; komunikat("Rozrusznik stanal: za niskie napiecie"); }
    var roz = getprop(S ~ "rozrusznik");

    if (pracuje) {
        if (getprop(C ~ "cutoff") or brak_paliwa()) {
            setprop(S ~ "pracuje", 0); setprop(S ~ "pelna-moc", 0); stop_rozrusznika();
            komunikat(brak_paliwa() ? "Silnik zgasl: brak paliwa" : "Silnik zgaszony");
        } elsif (getprop(S ~ "pelna-moc")) {
            n = fdm;
        } else {
            n += dt * (n < 25 ? 1.6 : 2.4);                        # rozpedzanie do biegu jalowego
            if (n >= 35 and roz) stop_rozrusznika();
            if (n >= N_JALOWY) { n = N_JALOWY; jsb_wlacz(); setprop(S ~ "pelna-moc", 1); komunikat("Silnik pracuje, bieg jalowy"); }
        }
    } else {
        var wiatrak = math.min((getprop("/velocities/airspeed-kt") or 0) * 0.045, 25);   # autorotacja w locie
        var cel = roz ? math.max(N_ROZRUSZNIK, wiatrak) : wiatrak;
        if (n < cel) n = math.min(cel, n + dt * (roz ? 2.2 : 1.0));
        else n = cel + (n - cel) * math.exp(-dt / 7);
        if (roz) {
            czas_rozruchu += dt;
            if (n >= N_ZAPLON and !getprop(C ~ "cutoff") and !brak_paliwa() and getprop(C ~ "throttle") < 0.1) {
                setprop(S ~ "pelna-moc", 0); setprop(S ~ "pracuje", 1);
            } elsif (czas_rozruchu > LIMIT) {
                stop_rozrusznika();
                komunikat("Rozruch przerwany. Sprawdz paliwo, zawor odcinajacy i gaz na zero");
                auto = 0;
            }
        }
    }
    setprop(S ~ "n1", n);

    if (auto == 1 and n >= N_ZAPLON + 1) { setprop(C ~ "cutoff", 0); auto = 2; }
    if (auto == 2 and getprop(S ~ "pelna-moc")) auto = 0;
    if (auto == 3) {
        if (getprop(C ~ "throttle") > 0.05) auto = 0;              # pilot dodal gazu: rezygnacja
        elsif (t - auto_t > 3) { setprop(C ~ "cutoff", 1); auto = 0; }
    }
}

var autostart = func {
    if (getprop(S ~ "pracuje")) { komunikat("Silnik juz pracuje"); return; }
    if (auto == 1 or auto == 2) return;
    if (brak_paliwa() or (getprop("/consumables/fuel/tank[0]/level-lbs") or 0) < 5) { komunikat("Brak paliwa, rozruch niemozliwy"); return; }
    setprop("/controls/electric/battery-switch", 1);
    setprop("/controls/electric/engine[0]/generator", 1);
    elektryka.licz(0);
    if (!rozrusznik()) return;
    setprop(C ~ "throttle", 0);
    setprop(C ~ "cutoff", 1);
    if (na_ziemi()) setprop("/controls/gear/brake-parking", 1);
    auto = 1;
    komunikat(jezyk.t("Automatyczny start silnika, ok. 20 s") ~ (na_ziemi() ? jezyk.t(". Hamulec postojowy wlaczony (Shift+B)") : ""));
}

var gaszenie = func {
    if (!getprop(S ~ "pracuje")) { komunikat("Silnik nie pracuje"); return; }
    setprop(C ~ "throttle", 0);
    auto = 3; auto_t = getprop("/sim/time/elapsed-sec");
    komunikat("Gaszenie silnika");
}

var zawor = func {
    var c = !getprop(C ~ "cutoff");
    setprop(C ~ "cutoff", c); auto = 0;
    komunikat(c ? "Paliwo odciete" : "Paliwo otwarte");
}

var zegar = maketimer(0, krok);
var poczatek = func {
    czas = nil; auto = 0; stop_rozrusznika();
    var zimny = getprop(S ~ "zimny-start") and (getprop("/position/altitude-agl-ft") or 0) < 20;
    setprop(C ~ "cutoff", zimny ? 1 : 0);
    setprop(S ~ "pracuje", zimny ? 0 : 1); setprop(S ~ "pelna-moc", zimny ? 0 : 1); setprop(S ~ "n1", zimny ? 0 : 40);
    # JSBSim zaczyna od pelnych obrotow; drugie wlaczenie, juz po odczytaniu gazu, ustawia bieg jalowy
    if (!zimny) { jsb_wlacz(); settimer(jsb_wlacz, 0.05); }
    zegar.start();
}
setlistener("/sim/signals/fdm-initialized", poczatek);