# RS-16 Grot dla FlightGear

[English version](README.md)

Dwumiejscowy odrzutowy samolot szkolny dla [FlightGear](https://www.flightgear.org/) 2024.1, oparty na niezrealizowanym polskim projekcie PZL TS-16 Grot z silnikiem RD-9. Pakiet zawiera dwie wersje i w całości działa po polsku i po angielsku.

| Prototypowa | Współczesna |
|---|---|
| ![Prototypowa w locie](docs/img/prototype-flight.jpg) | ![Współczesna w locie](docs/img/modern-flight.jpg) |
| ![Kabina Prototypowej](docs/img/prototype-cockpit-pl.jpg) | ![Kabina Współczesnej](docs/img/modern-cockpit-pl.jpg) |
| Samolot według projektu z lat 60., z klasyczną tablicą z zegarami. Lżejszy i trochę szybszy. | Hipotetyczna dzisiejsza wersja: trzy ekrany, mapa terenu z nawigacją, celownik przezierny i prowadnice na skrzydłach. Zostały trzy małe przyrządy awaryjne. |

## Instalacja w Windows

1. Pobierz plik ZIP z Releases i rozpakuj go w całości.
2. Kliknij dwukrotnie `Install.bat`, wybierz język i folder na samoloty.
3. Uruchom `RS-16-Grot_Start\Start_RS-16.bat` w folderze na samoloty. Zapyta, którą wersją chcesz lecieć.

Instalator nie zmienia samego FlightGear. Jeśli samolot jest już zainstalowany, stara kopia trafia do folderu zapasowego.

Wersję możesz też wybrać w programie startowym FlightGear. Otwórz **Add-ons (Dodatki)**, dodaj swój folder w **Additional aircraft folders** i znajdź RS-16 Grot na stronie **Aircraft**. Strzałki przy nazwie przełączają wersje.

**Instalacja ręczna, także w systemach Linux i macOS:** skopiuj `Aircraft/RS-16-Grot` do folderu, którego ścieżka nie zawiera polskich liter, i dodaj ten folder w programie startowym. Nie zmieniaj nazwy `RS-16-Grot`. Pakiet był sprawdzany tylko w Windows.

## Pierwszy lot

- Samolot wczytuje się z pracującym silnikiem. `Shift+B` zwalnia hamulec postojowy.
- Start: klapy 20°, pełny gaz, podnieś nos przy ok. 270 km/h (145 kt).
- Lądowanie: klapy 40° dopiero na prostej, podejście ok. 220 km/h (120 kt) z małą ilością paliwa.
- `Shift+S` uruchamia silnik automatycznie. Listy kontrolne są w menu Pomoc.
- Menu `RS-16 Grot` → `Jezyk / Language` przełącza język. Wybór się zapisuje.

Wszystkie przełączniki, dźwignie i klawisze: [opis kabin (PDF)](docs/RS-16_Grot_cockpits_PL.pdf).

## Osiągi modelu

| | Prototypowa | Współczesna |
|---|---|---|
| Prędkość przy ziemi, dopalacz | 1206 km/h | 1192 km/h |
| Prędkość na 9000 m, dopalacz | 1455 km/h | 1383 km/h |
| Wznoszenie przy ziemi, dopalacz | 94 m/s | 88 m/s |
| Zasięg na 11 000 m | ok. 1630 km | ok. 1560 km |

To wartości obliczone z tabel modelu. Opisują symulację, a nie prawdziwy samolot: TS-16 nigdy nie powstał, a wiele współczynników to szacunki.

Jak wyznaczono, sprawdzono i dopasowano te liczby: [charakterystyki modelu lotu (PDF, 36 slajdów)](docs/RS-16_Grot_characteristics_PL.pdf). Wersja Współczesna nazywa się tam RS-16B.

## Edytor modelu lotu

Otwórz `Aircraft/RS-16-Grot/flight_model_editor.html` w Chrome lub Edge, w tej kopii samolotu, którą latasz. U góry wybierz wersję i język, a potem otwórz folder `RS-16-Grot`. Możesz zmieniać geometrię, masy, tabele aerodynamiczne, stery, silnik i podwozie. Każdy zapis zostawia poprzednie pliki w folderze `Backups`. Strona działa bez internetu i niczego nie wysyła.

## Znane ograniczenia

- Przechylaniem steruje różnicowe wychylenie usterzenia poziomego, do ok. 90°/s.
- Obie kabiny wersji współczesnej pokazują te same ekrany.
- Mapa pokazuje tylko teren wczytany już przez FlightGear.
- Podwozie i klapy nie zależą od prądu.

## Autor i licencja

Copyright (C) 2026 Rafał Sarba. GNU GPL w wersji 3, zob. [LICENSE](LICENSE). Dźwięki silnika i instalacji powstały z innych samolotów na licencji GPL, więc przeróbki też trzeba udostępniać na GPL. Zob. [AUTHORS.md](AUTHORS.md).
