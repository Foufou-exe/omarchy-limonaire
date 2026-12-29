# Contributing

Bug reports and ideas are welcome, in English or French: [open an issue](https://github.com/Foufou-exe/omarchy-limonaire/issues).

For a bug, say which player and browser you use, your Omarchy version (`omarchy version`) and what you expected.

## Code

| File | Role |
| --- | --- |
| `BarWidget.qml` | the pill, the choice of player, the actions |
| `PlayerCard.qml` | the card's content (title, buttons…) |
| `Artwork.qml`, `artwork.sh` | the checked, size-capped copy of the cover: nothing else opens the player's address |
| `WaveSeekBar.qml` | the progress bar and its waves |
| `PlayerPopup.qml` | the card's window |
| `CustomizeMenu.qml` | the right-click menu |
| `Look.qml` | the colours of each theme |
| `MarqueeText.qml` | the scrolling title |
| `PlayerModel.js` | the pure logic: player, site, durations (tested) |
| `i18n/` | the strings, one file per language |

```bash
git config core.hooksPath .githooks   # once after cloning
./check.sh                            # validates the plugin and runs the tests
omarchy restart shell                 # applies a change
```

`check.sh` needs Node and ImageMagick 7. Without Omarchy it skips the manifest validation, as on GitHub, where it runs for pull requests to `main`.

The README is in English (`README.md`) and French (`README.fr.md`): change both.

A new language is one file in `i18n/`, named after its Omarchy language code, with every key of `en.json`.
