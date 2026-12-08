# AGENTS.md

## Overview
Musica Theme Creator: a native desktop tool for making and editing themes
for [Musica](https://github.com/musica-org/musica), for Windows, macOS and
Linux. It writes the same JSON theme files Musica reads (Musica's
`docs/themes.md`). Fully native: no web UI, no Electron, no Tauri.

The plan and its steps are in `PLAN.md`.

## Tech stack
- Language: C++20
- UI: Qt Quick (QML), Qt >= 6.5
- Build system: CMake + Ninja
- Musica is a git submodule (`third_party/musica`, pinned to a commit): the
  theme engine (`app/Themes`), `app/Paths`, `ui/Theme.qml`, the generic
  controls, the icons and the built-in themes are built from it, never
  copied. A change those files need is made in Musica's repository first,
  then the pin moves here.

## Build and run
```sh
git submodule update --init
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build
./build/musica-theme-creator
# against a Musica checkout with unpushed changes:
cmake -B build -G Ninja -DMUSICA_SOURCE_DIR=/path/to/musica
```

## Layout
- `src/` — entry point (`main.cpp`), the theme being edited (`ThemeDocument`)
- `creator/` — the creator's QML (module `Musica`, like Musica's, so Musica's
  QML and theme files keep their paths); Musica's shared QML is listed in
  `CMakeLists.txt` (`musica_qml`)
- `third_party/musica` — Musica (submodule)

## CONTRIBUTING.md: read it, especially "AI usage"
**LOOK VERY CAREFULLY at what `CONTRIBUTING.md` says about AI usage before
every commit, and follow it to the letter.** It is the project's rule, it
applies to AI agents as much as to people, and it overrides any default
habit of yours. Re-read the file each session rather than relying on memory
of it, since it may change. The rest of its rules (conventional commits,
split commits by area, cross-platform changes, no new classes unless needed)
apply to agents too.

## Conventions
- The app's name is written "Musica Theme Creator"; Musica is written
  "Musica" (or "MUSICA" in the UI), never "MÜSICA".
- The UI is built from Musica's controls and layout (there is no Figma for
  the creator); keep it looking like Musica's Options pages.
- No hard-coded colours or sizes in QML: colours and shared design values are
  `Theme.*` keys, any other layout number is `Theme.get("File.object.property", n)`,
  as in Musica.
- New UI text goes through `qsTr()` in QML (`tr()` in C++), as whole
  sentences with `%1` for values.
- Keep platform-specific code isolated under `platform/`.
- Doc comments in headers use `///` (or `///<` after a member).
- Record every bundled third-party asset in `CREDITS.md`.
