# Busola zyroindukcyjna i radiokompas.
# Zyroskop sam dochodzi do kursu magnetycznego 3 st./min (nie w zakrecie), a przycisk "Uzg. busoli" robi to szybko.
# Po zaniku pradu wskazowka stoi, wiec po jego powrocie trzeba busole uzgodnic. Predkosci sa przyjete.

var B = "/busola/";
var WOLNO = 0.05;      # st./s
var SZYBKO = 15;
var DRYF = 0.017;      # st./s w przechyleniu powyzej 10 st.
var czas = nil;

var norma = func(a) { while (a > 180) a -= 360; while (a < -180) a += 360; return a; }

var krok = func {
    var t = getprop("/sim/time/elapsed-sec");
    var dt = czas == nil ? 0 : math.min(math.max(t - czas, 0), 0.5);
    czas = t;
    var e = getprop(B ~ "blad-deg") or 0;
    if (!getprop("/zasilanie/jest")) {
        e = norma((getprop("/instrumentation/tablica/kurs") or 0) - getprop("/orientation/heading-magnetic-deg"));
        setprop(B ~ "uzgadnianie", 0);
    } else {
        if (getprop(B ~ "przycisk")) setprop(B ~ "uzgadnianie", 1);
        var szybko = getprop(B ~ "uzgadnianie");
        if (!szybko and math.abs(getprop("/orientation/roll-deg")) > 10) e += DRYF * dt;
        else {
            var d = (szybko ? SZYBKO : WOLNO) * dt;
            e = math.abs(e) <= d ? 0 : e - (e > 0 ? d : -d);
            if (szybko and e == 0 and dt > 0) setprop(B ~ "uzgadnianie", 0);
        }
    }
    setprop(B ~ "blad-deg", e);
}

# Stroi radiokompas na najblizsza radiolatarnie NDB
var najblizsza = func {
    var n = findNavaidsWithinRange(150, "ndb");
    if (n == nil or size(n) == 0) { screen.log.write(jezyk.t("Brak radiolatarni NDB w promieniu 150 NM"), 1, 0.9, 0.5); return; }
    var f = n[0].frequency / 100;     # Nasal podaje kHz razy 100
    setprop("/instrumentation/adf/frequencies/selected-khz", int(f + 0.5));
    var kd = courseAndDistance(n[0]);
    screen.log.write(sprintf(jezyk.t("Radiokompas: %s %s, %d kHz, %.0f km"), n[0].id, n[0].name, f + 0.5, kd[1] * 1.852), 1, 0.9, 0.5);
}

var zegar = maketimer(0, krok);
setlistener("/sim/signals/fdm-initialized", func { czas = nil; setprop(B ~ "blad-deg", 0); setprop(B ~ "uzgadnianie", 0); zegar.start(); });