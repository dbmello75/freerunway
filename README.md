# FreeRunway™

**A free, open-source 3D airport building and management game, made with Godot 4.**
Build your own airport and run it through real aviation history: start in 1919 with tiny mail biplanes on a grass field, and grow as new aircraft and technologies arrive over the decades.

**Status:** early prototype. Expect bugs and missing features. Contributions are welcome, and most of them need no programming (see [How to help](#how-to-help)).

## Features so far

- Free 3D camera: rotate, zoom, pan and tilt
- Build runways, taxiways and stands with click and drag; demolish with a 50% refund
- Aircraft arrive, land, taxi to a free stand, board, taxi back, wait for the runway and take off
- **Historical calendar:** choose your start era and how much history passes each game day (1 month to 4 years); at midnight the date jumps forward with a news summary
- **14 fictional aircraft inspired by real ones (1918–1936)** that enter service and retire on their historical dates
- Flights only in daylight in the early years
- Money, clock and game speed (pause, 1x, 2x, 4x)
- Save and load
- Game content as data (`data/aircraft.json`, `data/eras.json`), so you can add aircraft without touching the code

## Running the game

1. Install [Godot 4.3 or newer](https://godotengine.org/download) (the standard version, not .NET). On Ubuntu-based Linux you can also use `flatpak install flathub org.godotengine.Godot`.
2. Clone this repository.
3. In Godot, click **Import**, pick `project.godot` and click **Import & Edit**.
4. Press **F5** to play.

Runs on Linux and Windows.

## Controls

| Action | How |
|---|---|
| Rotate camera | Right mouse drag, or Q / E |
| Pan | WASD, arrow keys, or middle mouse drag |
| Zoom | Mouse wheel |
| Tilt | R / F |
| Runway / Taxiway / Stand / Demolish | 1 / 2 / 3 / 4 |
| Stop building | Esc |
| Pause | Space |
| Save / Load | F5 / F9 |
| Help | H |

## Roadmap

- [x] Phase 1: building, camera, landing and takeoff cycle, money, save/load
- [ ] Phase 2 (in progress): historical calendar and eras, aircraft by year, mail flights first
- [ ] Phase 2b: upgrade line (technologies unlocked through history)
- [ ] Phase 3: terminal with passengers (check-in, security, gates)
- [ ] Phase 4: fictional airlines, contracts and flight schedule
- [ ] Phase 5: ground traffic, ground vehicles and equipment, staff
- [ ] Phase 6: UI polish, sound, tutorial, translations, performance

The full game design lives in [docs/design/](docs/design/README.md).

## How to help

- **Play** the prototype and report bugs in [Issues](https://github.com/dbmello75/freerunway/issues).
- **Share ideas** and talk with us in [Discussions](https://github.com/dbmello75/freerunway/discussions).
- **3D models, sounds and UI design** (CC0, CC BY or CC BY-SA licenses).
- **Aviation history:** aircraft, airlines and airports through the decades.
- **Translations** (coming later through Godot's translation system).
- **Code** in GDScript: see [CONTRIBUTING.md](CONTRIBUTING.md).

## Project structure

- `scripts/sim/`: game logic, no graphics (easy to test)
- `scripts/view/`: everything drawn on screen
- `data/`: game content (aircraft types, eras)
- `tests/`: automated tests, run them with `godot --headless -s res://tests/run_tests.gd`

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

- **Code:** [GNU GPL v3.0](LICENSE)
- **Name and logo:** "FreeRunway" and its logo are trademarks of the project owner and are **not** covered by the GPL. See [TRADEMARK.md](TRADEMARK.md).

