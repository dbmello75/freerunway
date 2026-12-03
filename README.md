# FreeRunway™

**An open source 3D airport tycoon game, made with Godot 4.**
Build runways, taxiways and stands, and watch your airport come to life.

> 🇧🇷 [Versão em português abaixo](#português)

**Status:** early prototype (phase 1). Expect bugs and missing features. Contributions are welcome!

## Features (phase 1)

- Free 3D camera: rotate, zoom, pan and tilt
- Build runways, taxiways and stands with click and drag; demolish with a 50% refund
- Aircraft arrive, land, taxi to a free stand, board, taxi back, wait for the runway and take off
- Money, clock and game speed (pause, 1x, 2x, 4x)
- Save and load
- Aircraft types defined in `data/aircraft.json`, so you can add new ones without touching the code

## Running the game

1. Install [Godot 4.3 or newer](https://godotengine.org/download) (the standard version, not .NET).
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

---

## Português

**Jogo open source de construir e administrar aeroportos em 3D, feito com Godot 4.**

**Situação:** protótipo inicial (fase 1). Contribuições são bem-vindas!

### Como jogar

1. Instale o [Godot 4.3 ou mais novo](https://godotengine.org/download), a versão normal (não a .NET). No Zorin/Ubuntu também dá para instalar com `flatpak install flathub org.godotengine.Godot`.
2. Clone este repositório.
3. No Godot, clique em **Importar**, escolha o `project.godot` e clique em **Importar e Editar**.
4. Aperte **F5** para jogar.

### Regras de construção

- A pista precisa ser uma linha **reta** com pelo menos **8 blocos**.
- A taxiway liga a pista aos estacionamentos. O avião não atravessa a pista taxiando.
- O estacionamento precisa encostar numa taxiway.

### Controles

Botão direito ou Q/E giram a câmera; WASD anda; a rodinha dá zoom; R/F inclinam a câmera. As teclas 1/2/3/4 escolhem pista, taxiway, estacionamento e demolir. Espaço pausa, F5 salva, F9 carrega e H mostra a ajuda.

### Licença

O código é livre (GPL v3). O nome "FreeRunway" e o logo são marcas do dono do projeto (veja [TRADEMARK.md](TRADEMARK.md)).
