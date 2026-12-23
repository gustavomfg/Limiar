# Assets

`fonts/`: Bricolage Grotesque ExtraBold (clock) and Medium (everything else),
under the SIL Open Font License (`fonts/OFL.txt`). Loaded by `FontLoader` in
`components/theme/Theme.qml`; the package also installs the license under
`/usr/share/licenses/limiar-greeter/`.

`icons/relogio/*.svg`: the "relógio janela" icon set, rounded strokes, drawn
at 20 px by `UiIcon.qml` (`arrow-right`, `check`, `chevron-down`, `moon`,
`power`, `power-soft`, `restart`). No icon-font glyphs.

`icons/relogio/grain.png`: a small tiled noise texture laid over the blurred
veil at 6% opacity, to dither the gradient on 16-bit surfaces.

The background is the user's own wallpaper (`LIMIAR_WALLPAPER` or
`/var/lib/limiar/current`); no wallpaper is bundled. Without one, a pastel
gradient is drawn in QML.

`docs/screenshots/` holds direct Qt captures from `scripts/capture-preview.sh`,
not concept images: `final/` in pt-BR, `en/` in English.
