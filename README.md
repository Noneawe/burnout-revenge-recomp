# Burnout Revenge, recompiled for Linux and Android

An unofficial native port of the Xbox version of Burnout Revenge (European En/Fr/De disc), made by static recompilation: the game's machine code is translated to C and compiled for x86-64 and arm64. No emulator.

![Race on Linux](docs/screenshots/pc-motor-city.jpg)

| Linux | Android |
|---|---|
| ![](docs/screenshots/pc-oncoming.jpg) | ![](docs/screenshots/android-helio.jpg) |
| ![](docs/screenshots/pc-hot-laps.jpg) | ![](docs/screenshots/android-snapdragon.jpg) |
| ![](docs/screenshots/pc-crashed.jpg) | ![](docs/screenshots/android-helio-finish.jpg) |
| ![](docs/screenshots/menu.jpg) | ![](docs/screenshots/car-select.jpg) |

The red bar on the phone pictures shows only during automated tests.

## State

Works: films, menus, saving, World Tour races from start to finish, 16:9, touch controls, the settings menu (F1, or Back+Start on a pad). The game and the renderer run side by side on two cores.

| Device | Resolution | fps in a race |
|---|---|---|
| Redmi Note 11 Pro (Helio G96, Mali-G57) | 960x720 | 51-59 |
| Xiaomi 2510ERA8BG (Snapdragon SM7635) | 960x720 | 56-60, about 40 s measured |
| PC with an Intel Pentium N6000 | 1280x960 | 25-35 |

Not checked: Crash mode, multiplayer, split screen, other editions of the disc.

## Install on Android

1. Install the APK from Releases (Android 13 or newer, arm64, Vulkan 1.1).
2. Unpack the disc image of **your own** copy into a folder named `game_files` (`default.xbe` directly inside).
3. Start the app once, then copy the folder to `Android/data/local.burnoutrevenge/files/`:
   `adb push game_files /sdcard/Android/data/local.burnoutrevenge/files/`

No game data is in this repository or in the APK. Saves are in `saves/` beside `game_files`.

## Build

You need your own disc in `game_files/`, Python with `capstone`, CMake and Ninja.

1. `./regen.sh --disasm` translates `default.xbe` to C in `src/recomp/gen/`, which is not in the repository.
2. Linux: put SDL2, Vulkan and glslang (static) in `deps/{include,lib}`, then
   `cmake -S . -B build/linux -G Ninja -DCMAKE_BUILD_TYPE=Release && ninja -C build/linux burnout_revenge`, and run `./build/bin/burnout_revenge` from this folder.
3. Android: SDL2 and glslang come from Takedawn's `tools/android/fetch-deps.sh`; then `android/build-apk.sh`.

`bench.sh` and `android/bench.sh` measure a race, `play.sh` lets the game's own AI drive. All of them play on a copy of the saves.

## What the game needed

- `NtSetTimerEx` in the runtime: the game's 100 Hz clock stood still and saving hung.
- An answer from the sound processor the game's DirectSound looks for, or it restarts the sound hardware every frame.
- 16 functions the analysis does not find (`config/seed_functions.json`).
- Two fixes for a race between threads in the game's own file reading (`config/fix_races.py`).

## Thanks to

This port exists because of:

- **[xboxrecomp](https://github.com/sp00nznet/xboxrecomp)** by sp00nznet and its [contributors](xboxrecomp/CONTRIBUTORS.md): the Xbox recompiler and runtime.
- **[Takedawn](https://github.com/xenophobentx/takedawn)** by xenophobentx and contributors: the Burnout 3 port that showed the way, and [its fork of xboxrecomp](https://github.com/xenophobentx/xboxrecomp) with the Vulkan renderer, settings menu, touch controls and Android support used here.
- **[xemu](https://github.com/xemu-project/xemu)**: the sound processor and GPU register code.
- **SDL2, glslang, Dear ImGui**: window, input, shaders and the menu.
- **Criterion Games and Electronic Arts**: the game.

Written with AI assistance (Claude).

## Licence

MIT, as xboxrecomp ([LICENSE](LICENSE)); the parts from xemu are LGPL-2.1-or-later ([NOTICE](NOTICE)). Not affiliated with or endorsed by Electronic Arts, Criterion Games or Microsoft. Burnout is a trademark of Electronic Arts.
