# CardputerZero Calculator (`cp0-calculator0`)

<p align="center">
  <img src="share/images/cp0-calculator0.png" width="96" alt="Calculator0 icon" />
</p>

Classic retro LVGL-based scientific calculator app for M5Stack CardputerZero (`320×170`).

## Screenshots

| Ready / Idle | Scientific (`sin 30`) | Expression / Formula |
| :---: | :---: | :---: |
| ![Idle](store/screenshots/01-idle.png) | ![sin30](store/screenshots/02-sin30.png) | ![Formula](store/screenshots/03-formula.png) |

## Repository Layout

- `main/src/` - calculator application, engine, input, audio, and entry point
- `main/include/` - application headers
- `main/ui/` - generated LVGL UI sources and image assets
- `tests/` - calculator engine/input tests and UI test scripts
- `SConstruct` and `main/SConstruct` - SCons build scripts
- `config_defaults.mk` - default build configuration

Generated build outputs and test artifacts are intentionally ignored by git.

