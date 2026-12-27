# Midtown Madness 3, recompiled for Linux and Android

An unofficial native port of the Xbox version of Midtown Madness 3 (Europe/Australia disc, En/Fr/De/Es/It), made by static recompilation: the game's machine code is translated to C and compiled for x86-64 and arm64. No emulator.

![Paris on Linux](docs/screenshots/linux-paris.jpg)

| Linux | Android |
|---|---|
| ![](docs/screenshots/linux-mission.jpg) | ![](docs/screenshots/android-paris.jpg) |
| ![](docs/screenshots/linux-washington.jpg) | ![](docs/screenshots/android-washington.jpg) |
| ![](docs/screenshots/linux-briefing.jpg) | ![](docs/screenshots/android-loading.jpg) |
| ![](docs/screenshots/linux-car.jpg) | ![](docs/screenshots/android-mission.jpg) |

The red bar shows only during automated tests.

## State

Works on Linux: menus, films, music, saving, Cruise in Paris and Washington, the first Work Undercover mission of each city, and the settings menu (F1, or Back+Start on a pad). The picture is 16:9 in the world: the camera sees more at the sides. Menus, texts and dials are stretched. 4:3 is in the settings menu.

Works on Android: menus, Cruise in both cities, the first mission of each city. The touch controls have a layout of their own for driving.

The game itself stops at 30 fps in driving. Averages over 10 s, at render scale 1x:

| Device | fps in driving |
|---|---|
| PC with an Intel Pentium N6000 | Cruise 26-30, first Paris mission 24-29 |
| Redmi Note 11 Pro (Helio G96, Mali-G57) | Cruise: Paris 28.7-30, Washington 28.8-30 |

Not checked: Blitz and Checkpoint races, split screen, later missions, long sessions, a pad on Android, real touches while driving, other editions of the disc. There is no online play.

## Install on Android

1. Install the APK from Releases (Android 13 or newer, arm64, Vulkan 1.1).
2. Unpack the disc image of **your own** copy into a folder named `game_files` (`default.xbe` directly inside).
3. **Start the app once first**, so that it makes its own folder, then copy the files:
   `adb push game_files /sdcard/Android/data/local.mm3/files/`

No game data is in this repository or in the APK. Saves are in `saves/` beside `game_files`.

After loading, the game waits for START: on the touch screen that is the pause button at the top.

Touch: in menus a d-pad, A B X Y, LT and RT; in driving a steering stick, GAS, BRAKE, DRIFT (handbrake), HORN, RESET and VIEW. The layout changes by itself.

## Build

You need your own disc in `game_files/`, Python with `capstone`, CMake and Ninja.

1. `./regen.sh --disasm` translates `default.xbe` to C in `src/recomp/gen/`, which is not in the repository.
2. Linux: put SDL2, Vulkan and glslang (static) in `deps/{include,lib}`, then
   `cmake -S . -B build/linux -G Ninja -DCMAKE_BUILD_TYPE=Release && ninja -C build/linux mm3`, and run `./build/bin/mm3` from this folder.
3. Android: SDL2 and glslang come from Takedawn's `tools/android/fetch-deps.sh`; then `android/build-apk.sh`.

`MM3_PGO=gen` builds a version that records a profile, `use` (the default) compiles after one. The Android profile is `pgo/android.profdata`; the one for GCC belongs to one machine's folders, so make your own.

`run-test.sh` (Linux) plays on a copy of the saves; `android/bench.sh` drives on the phone and measures it, with saves of its own. It needs a player profile made beforehand, in `build/test/saves/UDATA`.

## What the game needed

- A W-buffer whose depth is also read as a texture, NV2A's dot-product texture modes and 3D textures: without them there is no sky, fog or car shadow.
- Films through the video overlay (`xboxrecomp/src/kernel/nv2a_overlay.c`).
- The loading screen: the game writes it with the CPU, straight into the displayed buffer, with no swap.
- Render targets that share memory stay on the GPU instead of being read back nine times a frame.
- 16:9: the game knows 4:3 only, so the camera's lens is widened (`src/recomp_manual.c`).
- A lock for the game's sound thread, which relied on the console having one processor.
- Speed: the guest's registers in one structure, the x87 stack behind a pointer, and guest memory typed so that the compiler may keep registers in registers. Each platform compiles after its own recorded profile.
- Functions the analysis does not find (`config/seed_functions.json`).

The game, the renderer, the vertex work and the sound run on separate cores. The game's own thread sets the pace.

## Thanks to

This port exists because of:

- **[xboxrecomp](https://github.com/sp00nznet/xboxrecomp)** by sp00nznet and its [contributors](xboxrecomp/CONTRIBUTORS.md): the Xbox recompiler and runtime.
- **[Takedawn](https://github.com/xenophobentx/takedawn)** by xenophobentx and contributors: the Burnout 3 port that showed the way, and [its fork of xboxrecomp](https://github.com/xenophobentx/xboxrecomp) with the Vulkan renderer, settings menu, touch controls and Android support used here.
- **[xemu](https://github.com/xemu-project/xemu)**: the sound processor and GPU register code.
- **SDL2, glslang, Dear ImGui**: window, input, shaders and the menu.
- **DICE and Microsoft**: the game.

Written with AI assistance (Claude).

## Licence

MIT, as xboxrecomp ([LICENSE](LICENSE)); the parts from xemu are LGPL-2.1-or-later ([NOTICE](NOTICE)). Not affiliated with or endorsed by Microsoft or DICE. Midtown Madness is a trademark of its owner.
