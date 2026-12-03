# FreeRunway™

**An open source 3D airport tycoon game, made with Godot 4.**
Build runways, taxiways and stands, and watch your airport come to life.

**Status:** early prototype (phase 1). Expect bugs and missing features. Contributions are welcome!

## Features (phase 1)

- Free 3D camera: rotate, zoom, pan and tilt
- Build runways, taxiways and stands with click and drag; demolish with a 50% refund
- Aircraft arrive, land, taxi to a free stand, board, taxi back, wait for the runway and take off
- Money, clock and game speed (pause, 1x, 2x, 4x)
- Save and load
- Aircraft types defined in `data/aircraft.json`, so you can add new ones without touching the code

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
- [ ] Phase 2: terminal with passengers (check-in, security, gates)
- [ ] Phase 3: airline contracts and flight schedule
- [ ] Phase 4: ground vehicles, staff, delays, taxiway traffic control
- [ ] Phase 5: aviation eras and research
- [ ] Phase 6: UI polish, sound, tutorial, performance

## Project structure

- `scripts/sim/`: game logic, no graphics (easy to test)
- `scripts/view/`: everything drawn on screen
- `data/`: game content (aircraft types)
- `tests/`: automated tests, run them with `godot --headless -s res://tests/run_tests.gd`

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

- **Code:** [GNU GPL v3.0](LICENSE)
- **Name and logo:** "FreeRunway" and its logo are trademarks of the project owner and are **not** covered by the GPL. See [TRADEMARK.md](TRADEMARK.md).

