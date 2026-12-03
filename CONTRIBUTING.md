# Contributing to FreeRunway

Thanks for your interest! Contributions of any size are welcome: code, bug reports, ideas, 3D models, sounds and translations.

## How to contribute

1. Open an **issue** first to describe the bug or the idea, so we can talk about it before you spend time on it.
2. Fork the repository and create a branch (`fix/runway-detection`, `feature/terminal`...).
3. Make your change. Keep pull requests small and focused on one thing.
4. Run the tests: `godot --headless -s res://tests/run_tests.gd`
5. Open a pull request explaining what changed and how to test it.

## Using AI assistants

AI-assisted contributions are welcome. The project rules for AI coding agents are in [AGENTS.md](AGENTS.md), which most tools (Claude Code, Codex, Cursor, Copilot, Gemini CLI, Aider...) read automatically. You are still responsible for reviewing and testing what you submit.

## Code guidelines

- **Simulation and graphics stay separate.** Game logic lives in `scripts/sim/` and must not depend on nodes or rendering. Anything drawn on screen lives in `scripts/view/`.
- **Content is data.** New aircraft, buildings and so on go in `data/` files whenever possible.
- **Saving must keep working.** If you add new state to the simulation, add it to `to_dict()` and `load_dict()`.
- Use GDScript with static types where practical, and tabs for indentation (Godot's default).
- Add or update a test in `tests/` for logic changes.

## Licensing of contributions

- By contributing **code**, you agree that it is licensed under the project's license (GNU GPL v3.0). You keep the copyright of your contribution.
- **Art and sound** contributions must say which license they use (CC BY 4.0 or CC BY-SA 4.0 preferred) and must be your own work or properly licensed.
- The name "FreeRunway" and its logo are not covered by these licenses. See [TRADEMARK.md](TRADEMARK.md).

---

**Language:** everything in this project (code, comments, UI text, docs, commit messages, issues and pull requests) is written in English. Translations of the game itself will be added later through Godot's translation system.
