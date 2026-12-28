# Szklany kokpit RS-16B: ekran lotu, mapa nawigacyjna, ekran silnika i systemow.
# Obraz trafia na obiekty ekran_lot, ekran_mapa i ekran_silnik z Models/Cockpit/panel.ac, w obu kabinach ten sam.
# Mapa korzysta tylko z danych FlightGear (lotniska, radiolatarnie, wczytana sceneria), nic nie pobiera z sieci.

var FN = "LiberationFonts/LiberationSans-Regular.ttf";
var FB = "LiberationFonts/LiberationSans-Bold.ttf";
var BIAL = [0.95, 0.96, 0.96]; var SZAR = [0.55, 0.60, 0.64]; var TLO = [0.02, 0.025, 0.035]; var CIEM = [0.07, 0.09, 0.11];
var ZIEL = [0.25, 0.95, 0.40]; var ZOLT = [1, 0.82, 0.20]; var CZER = [1, 0.25, 0.18]; var MAG = [1, 0.35, 0.95]; var CYJ = [0.30, 0.85, 1];
var g = func(p, d = 0) { var v = getprop(p); return v == nil ? d : v; };
var norma = func(a) { while (a > 180) a -= 360; while (a <= -180) a += 360; return a; };
var kat = func(a) { a = math.fmod(a, 360); return a < 0 ? a + 360 : a; };
var tn = func(x, a, b) math.min(b, math.max(a, x));
var czas_txt = func(s) { if (s > 359999) return "--:--"; return sprintf("%d:%02d", int(s / 3600), int(math.fmod(s, 3600) / 60)); };
# 12 345 z odstepem
var tys = func(x) { var a = int(math.abs(x) + 0.5); var z = x < -0.5 ? "-" : ""; return a < 10000 ? z ~ a : z ~ int(a / 1000) ~ " " ~ sprintf("%03d", math.fmod(a, 1000)); };

var stale = [];      # napisy, ktore zmieniaja sie tylko z jezykiem
var napis = func(gr, x, y, s, r, kol, al = "center-center", f = nil) {
    var e = gr.createChild("text").setTranslation(x, y).setAlignment(al).setFont(f or FB).setFontSize(r).setColor(kol).setText(jezyk.t(s));
    if (contains(jezyk.EN, s)) append(stale, [e, s]);
    return e;
};
var jezyk_zmieniony = func { foreach (var q; stale) q[0].setText(jezyk.t(q[1])); };
var linia = func(gr, kol, w) gr.createChild("path").setColor(kol).setStrokeLineWidth(w);
var pole = func(gr, x, y, w, h, kol, ob = nil) {
    var p = gr.createChild("path").rect(x, y, w, h).setColorFill(kol);
    if (ob != nil) p.setColor(ob).setStrokeLineWidth(3);
    return p;
};
var nowy = func(nazwa, w, h) {
    var c = canvas.new({ name: "RS-16B " ~ nazwa, size: [w, h], view: [w, h], mipmapping: 1 });
    c.addPlacement({ node: "ekran_" ~ nazwa });
    c.setColorBackground(TLO[0], TLO[1], TLO[2], 1);
    return c.createGroup();
};

# ------------------------------------------------------------------ cel nawigacyjny, wspolny dla obu ekranow
var cele = []; var nr_celu = 0; var cel_hash = nil; var z_trasy = 0;
var ustaw_cel = func(a) { cel_hash = { id: a.id, nazwa: a.name, lat: a.lat, lon: a.lon }; };
var cel = func(k) {
    if (z_trasy) { z_trasy = 0; k = 0; }
    if (!size(cele) or k == 0 or nr_celu + k >= size(cele)) {
        cele = [];
        foreach (var a; findAirportsWithinRange(160)) if (size(cele) < 12) append(cele, a);
        nr_celu = -k;
    }
    if (!size(cele)) { cel_hash = nil; return; }
    nr_celu += k; ustaw_cel(cele[nr_celu]);
};
var trasa = func {
    if (z_trasy) { cel(0); return; }
    if (g("/autopilot/route-manager/route/num") > 0) z_trasy = 1;
    else screen.log.write(jezyk.t("Brak trasy. Wpisz ja w menu Autopilot, Menedzer trasy (Route Manager)."), 1, 0.9, 0.5);
};
# zwraca nil albo {id, nazwa, kurs (magnetyczny), km}
var dane_celu = func {
    var c = cel_hash;
    if (z_trasy) {
        var fp = flightplan();
        if (fp == nil or fp.getPlanSize() == 0) { z_trasy = 0; }
        else { var i = tn(fp.current, 0, fp.getPlanSize() - 1); var w = fp.getWP(i); c = { id: w.wp_name, nazwa: jezyk.t("TRASA ") ~ (i + 1) ~ "/" ~ fp.getPlanSize(), lat: w.wp_lat, lon: w.wp_lon }; }
    }
    if (c == nil) return nil;
    var kd = courseAndDistance({ lat: c.lat, lon: c.lon });
    return { id: c.id, nazwa: c.nazwa, lat: c.lat, lon: c.lon, kurs: kat(kd[0] - g("/environment/magnetic-variation-deg")), km: kd[1] * 1.852 };
};

# ------------------------------------------------------------------ ekran lotu, 1024 x 1024
var Lot = {
    PX: 13,                                   # pikseli na stopien pochylenia
    new: func {
        var m = { parents: [Lot] }; var r = nowy("lot", 1024, 1024); m.r = r;
        var h = r.createChild("group").set("clip", "rect(120, 800, 800, 200)"); h.setTranslation(500, 460);
        m.prz = h.createChild("group"); m.poch = m.prz.createChild("group");
        pole(m.poch, -1400, -2700, 2800, 2700, [0.10, 0.36, 0.72]); pole(m.poch, -1400, 0, 2800, 2700, [0.36, 0.23, 0.12]);
        linia(m.poch, BIAL, 5).moveTo(-1400, 0).lineTo(1400, 0);
        var l = linia(m.poch, BIAL, 4);
        for (var p = -85; p <= 85; p += 5) {
            if (p == 0) continue;
            var y = -p * me.PX; var s = math.fmod(math.abs(p), 10) == 0 ? 105 : 48;
            l.moveTo(-s, y).lineTo(s, y);
            if (s == 105) { napis(m.poch, -140, y, "" ~ math.abs(p), 30, BIAL); napis(m.poch, 140, y, "" ~ math.abs(p), 30, BIAL); }
        }
        var sk = linia(h, BIAL, 4);                                          # podzialka przechylenia
        foreach (var a; [-60, -45, -30, -20, -10, 0, 10, 20, 30, 45, 60]) {
            var q = a * D2R; var d = math.fmod(math.abs(a), 30) == 0 ? 30 : 18;
            sk.moveTo(306 * math.sin(q), -306 * math.cos(q)).lineTo((306 + d) * math.sin(q), -(306 + d) * math.cos(q));
        }
        m.prz.createChild("path").moveTo(0, -304).lineTo(-14, -280).lineTo(14, -280).close().setColorFill(ZOLT);
        m.kul = h.createChild("path").rect(-18, -277, 36, 7).setColorFill(ZOLT);
        m.wek = h.createChild("group");                                      # wektor lotu
        linia(m.wek, ZIEL, 5).circle(13, 0, 0).moveTo(-42, 0).lineTo(-13, 0).moveTo(13, 0).lineTo(42, 0).moveTo(0, -13).lineTo(0, -30);
        linia(h, [0, 0, 0], 13).moveTo(-150, 0).lineTo(-55, 0).lineTo(-55, 24).moveTo(150, 0).lineTo(55, 0).lineTo(55, 24);
        linia(h, ZOLT, 7).moveTo(-150, 0).lineTo(-55, 0).lineTo(-55, 24).moveTo(150, 0).lineTo(55, 0).lineTo(55, 24);
        pole(h, -5, -5, 10, 10, ZOLT);
        m.ostrz = napis(r, 500, 730, "", 46, CZER);
        # predkosc, km/h
        var t = r.createChild("group").set("clip", "rect(120, 188, 800, 0)"); pole(t, 0, 120, 188, 680, CIEM); t.setTranslation(0, 0);
        m.pr = t.createChild("group"); var l2 = linia(m.pr, BIAL, 4);
        for (var v = 0; v <= 1800; v += 20) { var y = -v * 1.7; var d = math.fmod(v, 100) == 0; l2.moveTo(188, y).lineTo(d ? 158 : 172, y); if (d) napis(m.pr, 146, y, "" ~ v, 36, BIAL, "right-center"); }
        pole(r, 6, 424, 176, 72, [0, 0, 0], BIAL); m.prt = napis(r, 166, 460, "", 52, BIAL, "right-center"); napis(r, 94, 98, "km/h", 28, SZAR);
        # wysokosc, m
        var u = r.createChild("group").set("clip", "rect(120, 962, 800, 812)"); pole(u, 812, 120, 150, 680, CIEM);
        m.wy = u.createChild("group"); var l3 = linia(m.wy, BIAL, 4);
        for (var v = -200; v <= 18000; v += 50) { var y = -v * 0.62; var d = math.fmod(v, 200) == 0; l3.moveTo(812, y).lineTo(d ? 838 : 826, y); if (d) napis(m.wy, 848, y, "" ~ v, 32, BIAL, "left-center"); }
        pole(r, 806, 424, 162, 72, [0, 0, 0], BIAL); m.wyt = napis(r, 958, 460, "", 46, BIAL, "right-center"); napis(r, 887, 98, "m", 28, SZAR);
        m.cis = napis(r, 887, 828, "", 30, CYJ); m.rad = napis(r, 500, 688, "", 40, ZIEL);
        # wznoszenie, m/s, skala do 100
        linia(r, SZAR, 3).moveTo(980, 160).lineTo(980, 760).moveTo(972, 460).lineTo(1000, 460);
        m.wzn = r.createChild("path").setColorFill(ZIEL); m.wznt = napis(r, 1018, 828, "", 30, ZIEL, "right-center"); napis(r, 990, 98, "m/s", 28, SZAR);
        # kurs
        var k = r.createChild("group").set("clip", "rect(870, 800, 985, 200)"); pole(k, 200, 870, 600, 115, CIEM);
        m.ku = k.createChild("group"); var l4 = linia(m.ku, BIAL, 4); var N = { "0": "N", "90": "E", "180": "S", "270": "W" };
        for (var a = -60; a <= 420; a += 5) { var x = a * 9; var d = math.fmod(math.abs(a), 10) == 0; l4.moveTo(x, 0).lineTo(x, d ? 26 : 15); if (math.fmod(math.abs(a), 30) == 0) { var q = "" ~ kat(a); napis(m.ku, x, 56, contains(N, q) ? N[q] : sprintf("%02d", kat(a) / 10), 38, BIAL); } }
        m.zc = k.createChild("path").moveTo(-13, 0).lineTo(13, 0).lineTo(0, 24).close().setColorFill(MAG);
        m.zr = k.createChild("path").moveTo(-13, 0).lineTo(13, 0).lineTo(0, 24).close().setColorFill(ZOLT);
        r.createChild("path").moveTo(500, 872).lineTo(486, 846).lineTo(514, 846).close().setColorFill(BIAL);
        pole(r, 440, 806, 120, 46, [0, 0, 0], BIAL); m.kut = napis(r, 500, 830, "", 38, BIAL);
        # dane
        m.mach = napis(r, 14, 830, "", 34, BIAL, "left-center"); m.alfa = napis(r, 14, 884, "", 34, BIAL, "left-center"); m.gg = napis(r, 14, 938, "", 34, BIAL, "left-center");
        m.celt = napis(r, 500, 42, "", 36, MAG); m.cel2 = napis(r, 500, 90, "", 32, MAG); m.zeg = napis(r, 14, 42, "", 32, SZAR, "left-center"); m.gs = napis(r, 1010, 42, "", 32, SZAR, "right-center");
        m.klap = napis(r, 1010, 884, "", 32, BIAL, "right-center"); m.podw = napis(r, 1010, 938, "", 32, ZIEL, "right-center");
        return m;
    },
    odswiez: func {
        var ph = g("/orientation/roll-deg"); var th = g("/orientation/pitch-deg"); var v = g("/instrumentation/airspeed-indicator/indicated-speed-kt") * 1.852;
        var al = g("/orientation/alpha-deg"); var wys = g("/instrumentation/altimeter/indicated-altitude-ft") * 0.3048; var ku = kat(g("/instrumentation/tablica/kurs"));
        me.prz.setRotation(-ph * D2R); me.poch.setTranslation(0, th * me.PX);
        me.kul.setTranslation(tn(-g("/instrumentation/slip-skid-ball/indicated-slip-skid") * 30, -60, 60), 0);
        var w = v > 90; me.wek.setVisible(w);
        if (w) { var a = al * me.PX; var b = g("/orientation/side-slip-deg") * me.PX; me.wek.setTranslation(tn(b, -270, 270), tn(a, -300, 320)); }
        me.pr.setTranslation(0, 460 + v * 1.7); me.prt.setText(sprintf("%.0f", v));
        me.wy.setTranslation(0, 460 + wys * 0.62); me.wyt.setText(tys(wys));
        me.cis.setText(sprintf("%.0f hPa", g("/instrumentation/altimeter/setting-hpa", 1013)));
        var R = g("/position/altitude-agl-ft") * 0.3048 - 1.28; me.rad.setText(R < 1500 ? jezyk.t("RW") ~ sprintf(" %.0f", math.max(0, R)) : "");
        var z = g("/instrumentation/vertical-speed-indicator/indicated-speed-fpm") * 0.00508; var hz = tn(z, -100, 100) * 3;
        me.wzn.reset().rect(984, hz > 0 ? 460 - hz : 460, 18, math.max(1, math.abs(hz))).setColorFill(ZIEL); me.wznt.setText(math.abs(z) < 0.5 ? "0" : sprintf("%+.0f", z));
        me.ku.setTranslation(500 - ku * 9, 870); me.kut.setText(sprintf("%03d", math.fmod(int(ku + 0.5), 360)));
        me.mach.setText(sprintf("Ma  %.2f", g("/instrumentation/airspeed-indicator/indicated-mach"))); me.alfa.setText(v > 90 ? sprintf("α  %.0f°", al) : "α  --"); me.gg.setText(sprintf("G  %.1f", g("/accelerations/pilot-g", 1)));
        var c = nawig; me.zc.setVisible(c != nil);
        if (c != nil) { me.celt.setText(c.id ~ "   " ~ sprintf("%03.0f°   %.1f km", c.kurs, c.km)); me.cel2.setText(substr(c.nazwa, 0, 26)); me.zc.setTranslation(500 + tn(norma(c.kurs - ku) * 9, -288, 288), 961); }
        else { me.celt.setText(jezyk.t("BRAK CELU")); me.cel2.setText(""); }
        var ra = g("/instrumentation/tablica/lampka-radio"); me.zr.setVisible(ra);
        if (ra) me.zr.setTranslation(500 + tn(norma(g("/instrumentation/tablica/radio-namiar") - ku) * 9, -288, 288), 961);
        var s = int(g("/sim/time/local-day-seconds")); me.zeg.setText(sprintf("%02d:%02d:%02d", s / 3600, math.fmod(int(s / 60), 60), math.fmod(s, 60)));
        me.gs.setText(sprintf("GS %.0f", g("/velocities/groundspeed-kt") * 1.852));
        me.klap.setText(jezyk.t("KLAPY") ~ sprintf(" %.0f°", g("/instrumentation/tablica/klapy-norm") * 40));
        var n = 0; for (var i = 0; i < 3; i += 1) n += g("/gear/gear[" ~ i ~ "]/position-norm");
        me.podw.setText(jezyk.t(n > 2.97 ? "PODW. WYP." : n < 0.02 ? "PODW. SCH." : "PODW. RUCH")).setColor(n > 2.97 ? ZIEL : n < 0.02 ? SZAR : ZOLT);
        me.ostrz.setText(jezyk.t(al > 17 and v > 120 and R > 2 ? "PRZECIĄGNIĘCIE" : g("/instrumentation/tablica/lampka-podwozie") ? "WYPUŚĆ PODWOZIE" : g("/instrumentation/tablica/lampka-hamulce") ? "HAMULCE" : ""));
    },
};

# ------------------------------------------------------------------ mapa, 1024 x 1024
var ZAS = [10, 20, 40, 80, 160]; var nz = 1; var teren_wl = 1; var kurs_gora = 1; var nawig = nil;
var zasieg = func(k) { nz = tn(nz + k, 0, size(ZAS) - 1); if (Mapa.ja != nil) Mapa.ja.buduj(); };
var teren = func { teren_wl = !teren_wl; };
var obrot = func { kurs_gora = !kurs_gora; };
var Mapa = {
    ja: nil, SX: 512, SY: 610, R: 400, N: 96,
    new: func {
        var m = { parents: [Mapa] }; var r = nowy("mapa", 1024, 1024); m.r = r;
        var o = r.createChild("group").set("clip", "rect(0, 1024, 1024, 0)"); o.setTranslation(me.SX, me.SY);
        m.obr = o.createChild("group"); m.swiat = m.obr.createChild("group");
        m.ob = [];
        foreach (var n; ["a", "b"]) append(m.ob, m.swiat.createChild("image").set("src", "Aircraft/RS-16-Grot/Modern/Models/Cockpit/terrain_" ~ n ~ ".png").setSize(me.N, me.N).setVisible(0));
        m.akt = 0; m.pasy = linia(m.swiat, BIAL, 7); m.lot = linia(m.swiat, CYJ, 4); m.nav = linia(m.swiat, ZIEL, 4); m.tr = linia(m.swiat, BIAL, 4); m.dc = linia(m.swiat, MAG, 5);
        m.op = m.swiat.createChild("group"); m.opisy = [];
        for (var i = 0; i < 44; i += 1) append(m.opisy, napis(m.op, 0, 0, "", 28, BIAL, "left-center").setVisible(0));
        # roza kursow i kregi zasiegu
        linia(o, SZAR, 3).circle(me.R, 0, 0); linia(o, [0.45, 0.5, 0.54], 2).circle(me.R / 2, 0, 0);
        m.roza = o.createChild("group"); var l = linia(m.roza, BIAL, 4); var N = { "0": "N", "90": "E", "180": "S", "270": "W" };
        for (var a = 0; a < 360; a += 10) {
            var q = a * D2R; var d = math.fmod(a, 30) == 0 ? 24 : 13;
            l.moveTo(me.R * math.sin(q), -me.R * math.cos(q)).lineTo((me.R - d) * math.sin(q), -(me.R - d) * math.cos(q));
            if (d == 24) napis(m.roza, 370 * 0.955 * math.sin(q), -370 * 0.955 * math.cos(q), contains(N, "" ~ a) ? N["" ~ a] : sprintf("%02d", a / 10), 32, BIAL).setRotation(q);
        }
        m.ndb = o.createChild("group"); linia(m.ndb, ZOLT, 5).moveTo(0, 340).lineTo(0, 60).moveTo(0, -60).lineTo(0, -340).moveTo(-16, -305).lineTo(0, -340).lineTo(16, -305);
        m.zn = o.createChild("group"); m.zn.createChild("path").moveTo(0, -me.R - 2).lineTo(-15, -me.R - 28).lineTo(15, -me.R - 28).close().setColorFill(MAG);
        m.sam = o.createChild("group"); m.sam.createChild("path").moveTo(0, -34).lineTo(6, -8).lineTo(30, 12).lineTo(6, 8).lineTo(5, 22).lineTo(14, 32).lineTo(-14, 32).lineTo(-5, 22).lineTo(-6, 8).lineTo(-30, 12).lineTo(-6, -8).close().setColorFill(ZOLT).setColor([0, 0, 0]).setStrokeLineWidth(2);
        # pasek danych
        pole(r, 0, 0, 1024, 118, TLO); linia(r, SZAR, 2).moveTo(0, 118).lineTo(1024, 118);
        m.c1 = napis(r, 14, 34, "", 40, MAG, "left-center"); m.c2 = napis(r, 14, 86, "", 32, MAG, "left-center");
        m.d1 = napis(r, 1010, 34, "", 36, BIAL, "right-center"); m.d2 = napis(r, 1010, 86, "", 32, SZAR, "right-center");
        pole(r, 430, 126, 164, 52, [0, 0, 0], BIAL); m.kur = napis(r, 512, 153, "", 40, BIAL);
        m.zt = napis(r, 14, 152, "", 32, CYJ, "left-center"); m.zp = napis(r, 1010, 152, "", 30, SZAR, "right-center");
        m.poz = napis(r, 14, 1000, "", 28, SZAR, "left-center"); m.ter = napis(r, 1010, 1000, "", 28, ZOLT, "right-center");
        m.ref = nil; m.wiersz = 999; m.skan = nil; m.stary = 0; m.pok = nil;
        return m;
    },
    # polozenie wzgledem punktu odniesienia, px: x na wschod, y na poludnie
    px: func(lat, lon) { var s = me.R / ZAS[nz]; return [(lon - me.ref[1]) * 111.32 * me.cos * s, -(lat - me.ref[0]) * 111.19 * s]; },
    buduj: func {
        me.ref = [g("/position/latitude-deg"), g("/position/longitude-deg")]; me.cos = math.cos(me.ref[0] * D2R); var Z = ZAS[nz]; var lim = me.R * 1.9; var n = 0;
        var opis = func(q, s, k) { if (n >= size(me.opisy)) return; me.opisy[n].setTranslation(q[0], q[1]).setText("  " ~ s).setColor(k).setVisible(1); n += 1; };
        me.pasy.reset(); me.lot.reset(); me.nav.reset();
        var i = 0;
        foreach (var a; findAirportsWithinRange(Z * 1.9 / 1.852)) {
            if (i >= 22) break; i += 1; var q = me.px(a.lat, a.lon);
            if (Z <= 40) foreach (var k; keys(a.runways)) {
                var w = a.runways[k]; var p = me.px(w.lat, w.lon); var h = w.heading * D2R; var L = w.length / 1000 * me.R / Z;
                me.pasy.moveTo(p[0], p[1]).lineTo(p[0] + L * math.sin(h), p[1] - L * math.cos(h));
            }
            if (Z > 10) me.lot.moveTo(q[0] - 13, q[1]).arcSmallCW(13, 13, 0, 26, 0).arcSmallCW(13, 13, 0, -26, 0);
            opis([q[0] + 10, q[1] - 20], a.id, CYJ);
        }
        foreach (var t; ["vor", "ndb"]) {
            var j = 0;
            foreach (var a; findNavaidsWithinRange(Z * 1.9 / 1.852, t)) {
                if (j >= 11) break; j += 1; var q = me.px(a.lat, a.lon);
                if (t == "vor") me.nav.moveTo(q[0] - 14, q[1]).lineTo(q[0] - 7, q[1] - 12).lineTo(q[0] + 7, q[1] - 12).lineTo(q[0] + 14, q[1]).lineTo(q[0] + 7, q[1] + 12).lineTo(q[0] - 7, q[1] + 12).lineTo(q[0] - 14, q[1]);
                else me.nav.moveTo(q[0], q[1] - 14).lineTo(q[0] + 13, q[1] + 10).lineTo(q[0] - 13, q[1] + 10).lineTo(q[0], q[1] - 14);
                opis([q[0] + 10, q[1] + 22], a.id, ZIEL);
            }
        }
        for (var i = n; i < size(me.opisy); i += 1) me.opisy[i].setVisible(0);
        me.uloz(); me.skanuj();
    },
    # teren: kwadrat o boku 3,8 zasiegu, probkowany z wczytanej scenerii po kilka wierszy
    skanuj: func { me.skan = { lat: me.ref[0], lon: me.ref[1], cos: me.cos, bok: ZAS[nz] * 3.8 }; me.wiersz = 0; },
    krok_terenu: func {
        if (me.wiersz >= me.N or !teren_wl) return;
        var s = me.skan; var im = me.ob[1 - me.akt]; var wys = g("/position/altitude-ft") * 0.3048; var lata = g("/position/altitude-agl-ft") > 150;
        for (var k = 0; k < 3 and me.wiersz < me.N; k += 1) {
            var lat = s.lat + (0.5 - (me.wiersz + 0.5) / me.N) * s.bok / 111.19;
            for (var i = 0; i < me.N; i += 1) {
                var e = geodinfo(lat, s.lon + ((i + 0.5) / me.N - 0.5) * s.bok / 111.32 / s.cos); var c = [0.03, 0.04, 0.05, 1];
                if (e != nil) {
                    var h = e[0]; var f = tn(h / 1500, 0, 1);
                    if (e[1] != nil and !e[1].solid) c = [0.03, 0.13, 0.30, 1];
                    elsif (lata and h > wys - 100) c = [0.70, 0.08, 0.05, 1];
                    elsif (lata and h > wys - 300) c = [0.62, 0.48, 0.05, 1];
                    else c = [0.08 + 0.34 * f, 0.24 + 0.06 * f, 0.10 + 0.08 * f, 1];
                }
                im.setPixel(i, me.N - 1 - me.wiersz, c);
            }
            me.wiersz += 1;
        }
        if (me.wiersz >= me.N) {
            im.dirtyPixels(); me.akt = 1 - me.akt; me.stary = systime();
            me.pok = s; me.uloz(); me.ob[1 - me.akt].setVisible(0);
        }
    },
    # obraz terenu przeskalowany do biezacego zasiegu
    uloz: func {
        if (me.pok == nil) return;
        var b = me.pok.bok * me.R / ZAS[nz]; var q = me.px(me.pok.lat, me.pok.lon); me.ob[me.akt].setSize(b, b).setTranslation(q[0] - b / 2, q[1] - b / 2);
    },
    odswiez: func {
        var lat = g("/position/latitude-deg"); var lon = g("/position/longitude-deg");
        if (me.ref == nil) me.buduj();
        var p = me.px(lat, lon); if (math.abs(p[0]) + math.abs(p[1]) > me.R * 0.45) { me.buduj(); p = me.px(lat, lon); }
        if (me.wiersz >= me.N and systime() - me.stary > 25) me.skanuj();
        me.krok_terenu();
        me.ob[me.akt].setVisible(teren_wl and me.pok != nil);
        var ku = kat(g("/instrumentation/tablica/kurs")); var od = g("/environment/magnetic-variation-deg"); var obr = kurs_gora ? ku + od : 0;     # kurs rzeczywisty u gory
        me.obr.setRotation(-obr * D2R); me.swiat.setTranslation(-p[0], -p[1]); me.roza.setRotation((od - obr) * D2R); me.sam.setRotation((ku + od - obr) * D2R);
        foreach (var t; me.opisy) t.setRotation(obr * D2R);
        var c = nawig; me.dc.reset(); me.tr.reset(); me.zn.setVisible(c != nil);
        if (z_trasy) { var fp = flightplan(); for (var i = 0; i < fp.getPlanSize(); i += 1) { var w = fp.getWP(i); var q = me.px(w.wp_lat, w.wp_lon); if (i) me.tr.lineTo(q[0], q[1]); else me.tr.moveTo(q[0], q[1]); } }
        if (c != nil) {
            var q = me.px(c.lat, c.lon); me.dc.moveTo(p[0], p[1]).lineTo(q[0], q[1]); me.zn.setRotation((c.kurs + od - obr) * D2R);
            var gs = g("/velocities/groundspeed-kt") * 1.852;
            me.c1.setText(sprintf("%s  %03.0f°  %.1f km", c.id, c.kurs, c.km)); me.c2.setText(substr(c.nazwa, 0, 20) ~ "  " ~ (gs > 60 ? czas_txt(c.km / gs * 3600) : "--:--"));
        } else { me.c1.setText(jezyk.t("BRAK CELU")); me.c2.setText(""); }
        me.d1.setText(sprintf("GS %.0f km/h", g("/velocities/groundspeed-kt") * 1.852));
        me.d2.setText(jezyk.t("WIATR") ~ sprintf(" %03.0f° / %.0f km/h", kat(g("/environment/wind-from-heading-deg") - od), g("/environment/wind-speed-kt") * 1.852));
        me.kur.setText(sprintf("%03d°", math.fmod(int(ku + 0.5), 360))); me.zt.setText(jezyk.t("ZASIĘG ") ~ ZAS[nz] ~ " km"); me.zp.setText(jezyk.t(kurs_gora ? "KURS U GÓRY" : "PÓŁNOC U GÓRY"));
        var ra = g("/instrumentation/tablica/lampka-radio"); me.ndb.setVisible(ra); if (ra) me.ndb.setRotation((g("/instrumentation/tablica/radio-namiar") + od - obr) * D2R);
        me.poz.setText(sprintf("%.4f° %s   %.4f° %s", math.abs(lat), lat < 0 ? "S" : "N", math.abs(lon), lon < 0 ? "W" : "E")); me.ter.setText(teren_wl ? "" : jezyk.t("TEREN WYŁ."));
    },
};

# ------------------------------------------------------------------ silnik i systemy, 1024 x 328
var Sil = {
    new: func {
        var m = { parents: [Sil] }; var r = nowy("silnik", 1024, 328); m.r = r; m.w = {};
        var i = 0;
        foreach (var q; [["OBROTY", "%", 110, 100], ["TEMP. GAZÓW", "°C", 900, 700], ["PALIWO", "kg", 1600, 0]]) {
            var y = 54 + i * 100; napis(r, 14, y - 22, q[0], 28, SZAR, "left-center"); pole(r, 14, y, 400, 26, CIEM, SZAR);
            m.w[i] = { b: r.createChild("path"), t: napis(r, 560, y + 6, "", 48, BIAL, "right-center"), y: y, max: q[2], gr: q[3] }; napis(r, 572, y + 10, q[1], 28, SZAR, "left-center");
            if (q[3]) linia(r, CZER, 5).moveTo(14 + 400 * q[3] / q[2], y - 6).lineTo(14 + 400 * q[3] / q[2], y + 32);
            i += 1;
        }
        linia(r, SZAR, 2).moveTo(640, 14).lineTo(640, 314);
        m.p = []; var i = 0;
        foreach (var s; ["ZUŻYCIE", "ZOSTAŁO", "NAPIĘCIE", "WYWAŻENIE", "KABINA", "SILNIK"]) { var y = 34 + i * 52; napis(r, 656, y, s, 28, SZAR, "left-center"); append(m.p, napis(r, 1010, y, "", 34, BIAL, "right-center")); i += 1; }
        m.t0 = nil; m.f0 = 0; m.zuz = nil;
        return m;
    },
    odswiez: func {
        var kg = g("/instrumentation/tablica/paliwo-lb") * 0.45359237; var v = [g("/instrumentation/tablica/obroty"), g("/instrumentation/tablica/temp-gazow-c"), kg];
        for (var i = 0; i < 3; i += 1) {
            var w = me.w[i]; var k = i == 2 ? (kg < 250 ? CZER : ZIEL) : v[i] > w.gr + (i ? 0 : 1.5) ? CZER : ZIEL;
            w.b.reset().rect(16, w.y + 2, tn(v[i] / w.max, 0.001, 1) * 396, 22).setColorFill(k); w.t.setText(sprintf("%.0f", v[i]));
        }
        var t = g("/sim/time/elapsed-sec"); var f = g("/consumables/fuel/total-fuel-lbs") * 0.45359237;      # zuzycie z ubytku paliwa
        if (me.t0 == nil or t < me.t0 or f > me.f0 + 0.01) { me.t0 = t; me.f0 = f; me.zuz = nil; }
        elsif (t - me.t0 > 4) { me.zuz = (me.f0 - f) / (t - me.t0) * 3600; me.t0 = t; me.f0 = f; }
        me.p[0].setText(me.zuz == nil ? "--" : sprintf("%.0f kg/h", me.zuz)); me.p[1].setText(me.zuz == nil or me.zuz < 30 ? "--:--" : czas_txt(f / me.zuz * 3600));
        var u = g("/instrumentation/tablica/napiecie-v"); me.p[2].setText(sprintf("%.1f V", u)).setColor(u < 22 ? CZER : BIAL);
        var y = g("/controls/flight/elevator-trim") * 100; me.p[3].setText(math.abs(y) < 0.5 ? "0" : sprintf("%s %.0f%%", jezyk.t(y > 0 ? "NOS" : "OGON"), math.abs(y)));
        me.p[4].setText(sprintf("%.1f km", g("/instrumentation/tablica/kabina-wysokosc-km")));
        var pr = g("/silnik/pracuje"); me.p[5].setText(jezyk.t(g("/instrumentation/tablica/lampka-dopalacz") ? "DOPALACZ" : pr ? "PRACUJE" : g("/silnik/rozrusznik") ? "ROZRUCH" : "STOP")).setColor(g("/instrumentation/tablica/lampka-dopalacz") ? ZOLT : pr ? ZIEL : CZER);
    },
};

# ------------------------------------------------------------------ petla
var e = nil; var n = 0; var wl = nil;
var krok = func {
    var z = g("/zasilanie/jest") ? 1 : 0;
    if (z != wl) { wl = z; foreach (var q; e) q.r.setVisible(z); }
    setprop("/ekrany/zasieg-km", ZAS[nz]); setprop("/ekrany/teren", teren_wl); setprop("/ekrany/kurs-u-gory", kurs_gora); setprop("/ekrany/z-trasy", z_trasy); setprop("/ekrany/cel", nawig == nil ? "" : nawig.id);
    n += 1; if (!z or (!g("/sim/current-view/internal") and math.fmod(n, 20))) return;
    if (math.fmod(n, 5) == 1 or nawig == nil) nawig = dane_celu();
    e[0].odswiez(); if (n & 1) e[1].odswiez(); if (math.fmod(n, 6) == 0) e[2].odswiez();
};
var zegar = maketimer(0.05, krok);
setlistener("/sim/signals/fdm-initialized", func {
    if (e == nil) { e = [Lot.new(), Mapa.new(), Sil.new()]; Mapa.ja = e[1]; } else e[1].ref = nil;
    cele = []; cel(0); zegar.start();
});
