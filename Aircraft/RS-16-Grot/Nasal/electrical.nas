# Instalacja elektryczna 28 V: akumulator, pradnica, zasilanie lotniskowe, jedna szyna.
# Pojemnosc, prady i opor wewnetrzny sa przyjete, nie pochodza z dokumentacji samolotu.
# Wyniki: /zasilanie/napiecie-v, /zasilanie/norm (jasnosc), /zasilanie/jest (odbiorniki dzialaja od 18 V).

var Z = "/zasilanie/";
var E = "/controls/electric/";
var L = "/controls/lighting/";
var POJEMNOSC = 28;       # [Ah]
var OPOR = 0.015;         # opor wewnetrzny akumulatora [om]
var V_PRADNICY = 28.5;
var MAKS_LADOWANIE = 40;  # [A]
var I_ROZRUSZNIKA = 300;  # [A]
var V_MIN = 18;           # ponizej odbiorniki nie dzialaja
var V_ROZRUSZNIKA = 16;

var czas = nil;
var pradnica = 0;

var tak = func(p) { return getprop(p) ? 1 : 0; }
var liczba = func(p) { return getprop(p) or 0; }
var sprawna = func { var s = getprop("/systems/electrical/serviceable"); return s == nil or s; }
var stoi = func { return (tak("/gear/gear[1]/wow") or tak("/gear/gear[2]/wow")) and liczba("/velocities/groundspeed-kt") < 2; }

# Napiecie akumulatora bez obciazenia; ponizej 10% ladunku szybko spada
var emf = func(q) { return q > 0.1 ? 23 + 2.5 * q : 232.5 * q; }

var pobor = func {
    var i = 12;                                                     # przyrzady i zyroskopy
    if (tak("/silnik/pracuje")) i += 10;                            # pompa paliwa
    if (tak(L ~ "nav-lights")) i += 5;
    if (tak(L ~ "beacon")) i += 5;
    if (tak("/swiatla/reflektor")) i += 18;
    i += 4 * liczba(L ~ "instruments-norm") + 2 * liczba(L ~ "dome-norm");
    return i;
}

var licz = func(dt) {
    var q = liczba(Z ~ "ladunek");
    var n = liczba("/silnik/n1");
    pradnica = tak(E ~ "engine[0]/generator") and tak(Z ~ "pradnica-sprawna") and n >= (pradnica ? 33 : 35);
    if (tak(E ~ "external-power") and !stoi()) { setprop(E ~ "external-power", 0); screen.log.write(jezyk.t("Zasilanie lotniskowe odlaczone"), 1, 0.9, 0.5); }
    var lotniskowe = tak(E ~ "external-power");
    var bat = tak(E ~ "battery-switch");
    var i_odb = pobor();
    var i_bat = 0;                                                  # + ladowanie, - rozladowanie
    var v = 0;
    if (sprawna()) {
        if (pradnica or lotniskowe) {
            v = V_PRADNICY;
            if (bat) i_bat = math.min(MAKS_LADOWANIE, (1 - q) * 200);
        } elsif (bat) {
            if (tak("/silnik/rozrusznik")) i_odb += I_ROZRUSZNIKA;
            v = math.max(0, emf(q) - OPOR * i_odb);
            i_bat = v > 0 ? -i_odb : 0;
        }
    }
    q = math.min(1, math.max(0, q + i_bat * dt / 3600 / POJEMNOSC));
    var jest = v >= V_MIN;
    setprop(Z ~ "ladunek", q);
    setprop(Z ~ "napiecie-v", v);
    setprop(Z ~ "prad-akumulatora-a", i_bat);
    setprop(Z ~ "pradnica", pradnica);
    setprop(Z ~ "jest", jest);
    setprop(Z ~ "norm", jest ? math.min(1, v / V_PRADNICY) : 0);
    setprop("/instrumentation/tablica/zasilanie-zyro", jest or getprop("/rs16/horyzont-awaryjny") ? 5 : 0);     # horyzont awaryjny wersji wspolczesnej ma wlasna bateryjke
    setprop("/systems/electrical/volts", v);
    setprop("/systems/electrical/outputs/adf", jest ? v : 0);
}

var krok = func {
    var t = getprop("/sim/time/elapsed-sec");
    var dt = czas == nil ? 0 : math.min(math.max(t - czas, 0), 0.5);
    czas = t;
    licz(dt);
}

var moze_krecic = func { return liczba(Z ~ "napiecie-v") >= V_ROZRUSZNIKA; }

var przelacz = func(p, nazwa) {
    var w = !tak(p);
    setprop(p, w);
    screen.log.write(jezyk.t(nazwa) ~ jezyk.t(w ? ": wl." : ": wyl."), 1, 0.9, 0.5);
}
var akumulator = func { przelacz(E ~ "battery-switch", "Akumulator"); }
var pradnica_przelacz = func { przelacz(E ~ "engine[0]/generator", "Pradnica"); }
var lotniskowe = func {
    if (!tak(E ~ "external-power") and !stoi()) { screen.log.write(jezyk.t("Zasilanie lotniskowe tylko na postoju"), 1, 0.9, 0.5); return; }
    przelacz(E ~ "external-power", "Zasilanie lotniskowe");
}
var stan = func {
    var zr = tak(E ~ "external-power") ? "zasilanie lotniskowe" : pradnica ? "pradnica" : tak(E ~ "battery-switch") ? "akumulator" : "brak";
    screen.log.write(sprintf(jezyk.t("Szyna %.1f V, zrodlo: %s. Akumulator %.0f%%, prad %+.0f A"), liczba(Z ~ "napiecie-v"), jezyk.t(zr), 100 * liczba(Z ~ "ladunek"), liczba(Z ~ "prad-akumulatora-a")), 1, 0.9, 0.5);
}

var zegar = maketimer(0, krok);
setlistener("/sim/signals/fdm-initialized", func {
    czas = nil;
    var zimny = tak("/silnik/zimny-start") and liczba("/position/altitude-agl-ft") < 20;
    setprop(E ~ "battery-switch", !zimny);
    setprop(E ~ "engine[0]/generator", !zimny);
    setprop(E ~ "external-power", 0);
    setprop(Z ~ "ladunek", 1);
    licz(0);
    zegar.start();
});