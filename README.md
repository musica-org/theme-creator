# Musica Theme Creator

Make and edit themes for [Musica](https://github.com/musica-org/musica)
without writing JSON by hand. Work in progress: see [PLAN.md](PLAN.md).

## Build
Musica is a git submodule, so clone with it:

```sh
git clone --recurse-submodules https://github.com/musica-org/theme-creator.git
```

Then, with Qt 6.5 or newer (Quick, Svg and Widgets), CMake and Ninja:

```sh
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build
./build/musica-theme-creator
```

To try it against a Musica checkout with changes that aren't pushed yet, add
`-DMUSICA_SOURCE_DIR=/path/to/musica` to the first command.

Themes are saved in Musica's themes folder. Musica watches it: with Musica
showing the theme you're editing, each save shows up in it at once.

## License
MIT, like Musica: see [LICENSE](LICENSE).
