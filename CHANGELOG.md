# Changelog

## 1.0.2 (2026-12-30)

- Fixed both versions pitching up past 90° at full stick at low and medium speed: the model now includes the nose-down moment of a stalled wing and the loss of tailplane effectiveness at high angles. The values are estimates. / Poprawiono błąd obu wersji: przy małej i średniej prędkości pełny drążek zadzierał nos powyżej 90°; model uwzględnia teraz moment opuszczający nos po przeciągnięciu płata i spadek skuteczności płyt przy dużych kątach. Wartości są szacunkowe.
- Reduced tailplane deflection at high speed: full stick now gives about 8 g instead of about 11 g at 1000 m. Above about 830 km/h the aircraft also responds more gently to small stick movements. The 8 g limit is an assumption, not strength data. / Zmniejszono wychylenie płyt przy dużej prędkości: pełny drążek daje na 1000 m ok. 8 g zamiast ok. 11 g. Od ok. 830 km/h samolot łagodniej reaguje także na małe ruchy drążka. Granica 8 g jest założona, nie wynika z danych o wytrzymałości.
- Flight model editor: “Package values” now match this version. / Edytor modelu lotu: „Wartości z pakietu” odpowiadają tej wersji.
- Added a presentation on how the flight model characteristics were derived, in English and Polish (`docs`). / Dodano prezentację o wyznaczaniu charakterystyk modelu lotu, po angielsku i po polsku (`docs`).

## 1.0.1 (2026-12-28)

- Fixed both versions being thrown into the air at random when braking to a full stop: the drag formula is now bounded near zero speed. / Poprawiono błąd obu wersji: przy hamowaniu do zera samolot bywał wyrzucany w górę; wzór na opór jest teraz ograniczony przy prędkości bliskiej zera.

## 1.0.0 (2026-12-28)

- First public package: Prototype and Modern versions in one folder. / Pierwszy publiczny pakiet: wersje Prototypowa i Współczesna w jednym folderze.
- Polish and English in the cockpit, menus, checklists, messages and editor. / Polski i angielski w kabinie, menu, listach kontrolnych, komunikatach i edytorze.
- Windows installer and start script with a version choice. / Instalator dla Windows i skrypt startowy z wyborem wersji.
