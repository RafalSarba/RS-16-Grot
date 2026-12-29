# RS-16 Grot for FlightGear

[Polska wersja](README.pl.md)

A two-seat jet trainer for [FlightGear](https://www.flightgear.org/) 2024.1, based on the unbuilt Polish PZL TS-16 Grot project with an RD-9 engine. The package contains two versions, and everything in it works in Polish and English.

| Prototype (Prototypowa) | Modern (Współczesna) |
|---|---|
| ![Prototype in flight](docs/img/prototype-flight.jpg) | ![Modern version in flight](docs/img/modern-flight.jpg) |
| ![Prototype cockpit](docs/img/prototype-cockpit-en.jpg) | ![Modern cockpit](docs/img/modern-cockpit-en.jpg) |
| The aircraft as designed in the 1960s, with a classic analogue panel. Lighter and slightly faster. | A hypothetical present-day version with three screens, a terrain map with navigation, a head-up sight and rails on the wings. Three small standby instruments remain. |

## Installation on Windows

1. Download the ZIP file from Releases and extract all of it.
2. Double-click `Install.bat`, then choose the language and the aircraft folder.
3. Run `RS-16-Grot_Start\Start_RS-16.bat` in the aircraft folder. It asks which version you want to fly.

The installer does not change FlightGear itself. If the aircraft is already installed, the old copy is moved to a backup folder.

To choose the version in the FlightGear launcher instead, open **Add-ons**, add your aircraft folder under **Additional aircraft folders**, and find RS-16 Grot on the **Aircraft** page. The arrows next to the name switch between versions.

**Manual installation, also on Linux and macOS:** copy `Aircraft/RS-16-Grot` to a folder whose path contains only English letters, and add that folder in the launcher. Do not rename `RS-16-Grot`. The package was tested on Windows only.

## First flight

- The aircraft loads with the engine running. `Shift+B` releases the parking brake.
- Take-off: flaps 20°, full throttle, raise the nose at about 270 km/h (145 kt).
- Landing: flaps 40° on final only, approach at about 220 km/h (120 kt) with little fuel.
- `Shift+S` starts the engine automatically. Checklists are in the Help menu.
- Menu `RS-16 Grot` → `Jezyk / Language` switches between Polish and English. The choice is saved.

All switches, levers and keys: [cockpit guide (PDF)](docs/RS-16_Grot_cockpits_EN.pdf).

## Performance of the model

| | Prototype | Modern |
|---|---|---|
| Speed at sea level, afterburner | 1206 km/h | 1192 km/h |
| Speed at 9000 m, afterburner | 1455 km/h | 1383 km/h |
| Climb at sea level, afterburner | 94 m/s | 88 m/s |
| Range at 11,000 m | about 1630 km | about 1560 km |

These are calculated from the model tables. They describe this simulation, not a real aircraft: the TS-16 was never built, and many coefficients are estimates.

How the numbers were derived, checked and tuned: [flight model characteristics (PDF, 36 slides)](docs/RS-16_Grot_characteristics_EN.pdf). It calls the Modern version RS-16B.

## Flight model editor

Open `Aircraft/RS-16-Grot/flight_model_editor.html` in Chrome or Edge, in the copy of the aircraft that you fly. Choose the version and the language at the top, then open the `RS-16-Grot` folder. You can change geometry, masses, aerodynamic tables, controls, engine and landing gear. Every save keeps the previous files in the `Backups` folder. The page works offline and sends nothing.

## Known limitations

- Roll control uses differential tailplane deflection, up to about 90°/s.
- Both cockpits of the modern version show the same screens.
- The map shows only terrain that FlightGear has already loaded.
- The gear and flaps do not depend on electrical power.

## Author and licence

Copyright (C) 2026 Rafał Sarba. GNU GPL version 3, see [LICENSE](LICENSE). The engine and system sounds are derived from other GPL aircraft, so derived works must also be distributed under the GPL. See [AUTHORS.md](AUTHORS.md).
