# Limonaire

**Your phone's "now playing", on the [Omarchy](https://omarchy.org) bar.** A pill and a player card for Spotify, YouTube and any other MPRIS player.

[English](README.md) · [Français](README.fr.md)

![Animation: the scrolling title on the bar, the player card, the six themes picked from the right-click menu, then the pill without its background](preview.gif)

```bash
omarchy plugin add https://github.com/Foufou-exe/omarchy-limonaire.git --enable
```

- **Phone-style:** a pill in the cover's colour, and a card with the cover behind it and a wavy progress bar you can seek on.
- **One sound at a time:** when a player starts, the others on this computer pause. On by default, [one switch](#one-sound-at-a-time) turns it off.
- **Six themes**, picked with a right click, applied at once.
- **Fits your bar:** remove the pill's background to leave just the icon and the title, like your other widgets.
- **Light to adopt:** no extra packages, no account, no settings file to edit.

## Themes

![The pill and the card in the six themes: Cover, Dark, Light, Omarchy, Liquid Glass dark and Liquid Glass light](docs/themes.png)

Only **Cover** shows the cover behind the card. **Omarchy** follows your desktop theme's colours, font and corners. The **Liquid Glass** card is see-through only when your desktop theme's own popups are (such a theme blurs what is behind them); otherwise it stays nearly opaque, so that nothing behind competes with the text.

## Is it for you?

Omarchy already ships a **Media** widget: the title on the bar, and a popup with the artwork, playback buttons and a source picker. Keep it if that is enough. Limonaire adds the phone look, a seek bar, shuffle, six themes, and the pause of the others as soon as a player starts.

Limonaire shows one player at a time and has no source picker, no lyrics and no music library. For those, look at [omarchy-lyrics](https://github.com/crmne/omarchy-lyrics) (lyrics) or [Omarchy-Spotify](https://github.com/stappmus/Omarchy-Spotify) (browse and manage Spotify).

## Usage

The pill appears when something is playing or paused.

| On the pill | Effect |
| --- | --- |
| Click | open the card |
| Right click | customize |
| Middle click | play / pause |
| Scroll | next / previous track |

- Hovering the pill shows what each click does.
- From the keyboard: `omarchy-shell limonaire toggle` opens the card, `omarchy-shell limonaire customize` the menu. Bind them to any key.
- The speaker icon on the card opens Omarchy's audio panel.
- With KDE Connect, what your phone plays shows up too, marked *Phone*. When both play, this computer wins.
- English and French, following Omarchy's language.

| Setting | Choices |
| --- | --- |
| Theme | Cover (default), Dark, Light, Omarchy, Liquid Glass dark, Liquid Glass light |
| Title on the bar | icon only, short, normal, long |
| Progress bar colour | the theme's, or the cover's |
| Switches | pill background, scrolling title, waves, pause the other players |

## One sound at a time

When a player starts, Limonaire pauses the others on this computer (never your phone). To turn that off, right-click the pill and switch **Pause other players** off.

A browser shows all its tabs as a single player, so pausing one tab when another starts is up to the browser:

- **Firefox, Zen:** set `media.audioFocus.management` to `true` in `about:config`.
- **Chrome, Chromium:** add `AudioFocusEnforcement` to the `--enable-features=` line of `~/.config/chrome-flags.conf` (or `chromium-flags.conf`).

The browser makes no difference between music and a chat: with this on, a Discord voice channel in one tab can pause the music in another. Neither setting has a per-site exception, so open the chat in its own app or in another browser, or leave the setting off.

## Update and remove

```bash
omarchy plugin update foufou-exe.limonaire && omarchy restart shell   # update
omarchy plugin disable foufou-exe.limonaire                           # take it off the bar
omarchy plugin remove foufou-exe.limonaire                            # uninstall
```

## What it touches

- It writes only its own entry in `~/.config/omarchy/shell.json`, with what you pick in the menu.
- The player names its cover, so the plugin never draws from that address. A script copies a local file, or fetches over `https` while the card is open, from Spotify, YouTube, SoundCloud, Deezer or Bandcamp only. It takes a PNG, JPEG or WebP of up to 8 MB within 5 seconds, and writes a copy of at most 1024 px under `$XDG_RUNTIME_DIR`, using `curl` and ImageMagick, both part of Omarchy. Any other address shows no cover. It makes no other network request.
- It controls your players: play, pause, skip, seek, shuffle.
- Like every Omarchy plugin, it runs unsandboxed inside the shell. The code is small: read it.

## Status

New. Tested on Omarchy 4.6.3 with the bar horizontal. Something broken, or an idea? [Open an issue](https://github.com/Foufou-exe/omarchy-limonaire/issues). To change the code, see [CONTRIBUTING.md](CONTRIBUTING.md). Enjoying it? [Buy me a coffee](https://buymeacoffee.com/thibautmaue).

A *limonaire* is the French mechanical organ that played at fairgrounds.

## License

[MIT](LICENSE). `PlayerPopup.qml` is adapted from Omarchy, see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
