# Plan: Musica Theme Creator

A separate program for making and editing [Musica](https://github.com/musica-org/musica)
themes without writing JSON by hand: **Musica Theme Creator**
(`musica-theme-creator`). It writes the same theme files Musica reads
(Musica's `docs/themes.md`), into the same themes folder, so a theme made
with it is an ordinary theme that can be shared and edited by hand.

Decisions:
- **A standalone tool in its own repository** (`musica-org/theme-creator`),
  not a page inside Musica, with its own releases.
- **Musica as a git submodule** (`third_party/musica`, pinned to a commit):
  the creator builds Musica's theme code and controls from it, so there's one
  source of truth. Moving the pin picks up Musica's changes (new colours,
  layout keys, icons).
- **Everything, in layers.** The things most people change are up front:
  colours, font, icons, shapes, effects and motion. All the layout details
  (`docs/theme-details.md`) are in an "advanced" list that can be searched.
- **Built from existing parts.** There's no theme creator in the Figma: it
  uses Musica's controls (`OptionRow`, `OptionSlider`, `OptionCheckBox`,
  `Dropdown`, `IconButton`, popups, fields) and its page layout, and can be
  restyled later.

## What it does
- **Start**: a new theme from a base (any built-in or user theme, which it
  `extends`), or open a user theme to edit. Built-in themes can't be
  overwritten: editing one starts a copy.
- **Edit in sections** (a tab or a list on the left, like Options):
  1. **About**: name, author, description, the base theme.
  2. **Colours**: the 37 colours, grouped (background and surfaces, text,
     accent, icons, controls, states, errors), each with a swatch, a hex
     field and a colour picker. A contrast warning when text on its
     background is hard to read (WCAG ratio under 4.5).
  3. **Font**: an installed family, or a `.ttf`/`.otf` file copied into the
     theme's folder; the named text sizes.
  4. **Icons**: every icon of `ui/assets/icons/`, drawn in the theme's
     colours; "replace" takes an SVG (copied to the theme's `icons/`), "reset"
     goes back to the recoloured one.
  5. **Shapes and spacing**: the named keys (radii, heights, margins) as
     sliders with a number field.
  6. **Effects and motion**: the `effects` strengths, `animationSpeed`.
  7. **Advanced**: every detail key, grouped by screen, with a search field,
     its default, and whether this theme changes it.
- **Only changes are saved.** The file has the base in `extends` and the
  values that differ from it, like the built-in *oled* theme. Each value has a
  "reset to the base" button.
- **Saving**: a single `.json` file, or a folder theme (`theme.json` with
  `icons/` and the font) once it has its own icons or font. Save, save as,
  undo and redo.
- **Previews:**
  - In the creator: sample screens made of Musica's own components (a player
    bar, album tiles, a list, a popup, buttons, fields, sliders, menus),
    drawn with the theme being edited and changing as it's edited.
  - **In Musica itself, live:** Musica watches the file of the theme it's
    showing, and reapplies it when it changes. With Musica open on the theme
    being edited, every save shows up in the real app at once.
- **Mistakes caught as they're made**: values are checked as they're typed
  (a colour, a number in range), so a saved theme has nothing for Musica to
  ignore.

## How it's built
- **Same stack as Musica**: C++20, Qt Quick (Qt >= 6.5), CMake + Ninja. Its
  own `main.cpp` and QML; from the submodule it builds `app/Themes` (reading,
  merging, checking themes, recolouring icons), `app/Paths`, `ui/Theme.qml`,
  the generic controls, the icons and the built-in themes. It doesn't need
  FFmpeg, Lua, SQLite or Qt Multimedia.
- **Two looks in one window.** The creator's own controls use Musica's chosen
  theme (so a half-made theme with white text on white can't make the editor
  unreadable). The preview runs in a second QML engine with its own `Themes`
  fed from the theme in memory, shown inside the window. `Theme.qml` and
  `Themes` become per-engine instead of one global singleton.
- **Changes in Musica's repository** (made there, then the pin moves):
  `Themes` gains loading a theme from memory (for the preview), the list
  of colour and named keys with their groups, and its checks as a list of
  messages instead of log lines only.
- **The detail keys** come from Musica's `ui/themes/details.json`, written by
  its `docs/gen-theme-details.py` next to `docs/theme-details.md` (key, default,
  milliseconds or not, the screen it belongs to), so the creator needs no
  Python at build time and the list stays in step with the QML.
- **Musica's side** (in Musica's repository): a `QFileSystemWatcher` on the current theme's file (and
  folder), applying the change after a short delay. This also helps anyone
  editing a theme by hand.
- Text through `qsTr()`; no hard-coded colours or sizes, as in Musica.

## Order of work
Each step ends with something usable and committed:
1. *(done)* **Plumbing**: the build with the submodule, sharing code with Musica;
   open a theme, change a value, save only the changes; Musica reapplies a
   theme whose file changed.
2. *(done)* **About and colours**, with the colour picker, contrast warnings
   (on the colours the theme changes) and the preview (second engine, sample
   screens); the editor keeps a built-in theme, so no theme can make it
   unreadable.
3. *(done)* **Font, icons, shapes, effects and motion**; folder themes (a
   theme with its own font or icons saves as a folder).
4. **Advanced**: `details.json`, the searchable list.
5. **Undo/redo, checks, packaging** (a Windows zip from CI and a Linux
   tarball, as Musica's; launcher entry and icon on Linux), a first release,
   and docs (a README here, a pointer in Musica's `docs/themes.md`).

## Open questions
- Its name and icon: "Musica Theme Creator" with Musica's icon and a brush?
- Should Musica get an "edit in theme creator" button in Options › themes
  that opens the creator on the selected theme?
- Export/import as a zip for sharing, or leave folders as they are?
