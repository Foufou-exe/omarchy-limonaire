# Limonaire

**Your phone's "now playing", on the [Omarchy](https://omarchy.org) bar.** A pill and a player card for Spotify, YouTube and any other MPRIS player.

[English](#limonaire) · [Français](#français)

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

---

## Français

**Le « lecture en cours » de ton téléphone, sur la barre [Omarchy](https://omarchy.org).** Une pastille et une carte pour Spotify, YouTube et tout autre lecteur MPRIS. L'animation en haut de page montre le résultat.

```bash
omarchy plugin add https://github.com/Foufou-exe/omarchy-limonaire.git --enable
```

- **Comme sur un téléphone :** une pastille de la couleur de la pochette, et une carte avec la pochette en fond et une barre de progression à vagues, où l'on peut avancer.
- **Un seul son à la fois :** quand un lecteur démarre, les autres se mettent en pause sur cet ordinateur. Activé par défaut, un interrupteur le coupe.
- **Six thèmes**, choisis au clic droit, appliqués tout de suite ([voir la planche](#themes)).
- **S'intègre à ta barre :** enlève le fond de la pastille pour ne garder que l'icône et le titre, comme tes autres widgets.
- **Rien à préparer :** aucun paquet en plus, aucun compte, aucun fichier de réglages à modifier.

### Est-ce pour toi ?

Omarchy fournit déjà un widget **Media** : le titre dans la barre, et une fenêtre avec la pochette, les boutons de lecture et le choix de la source. Garde-le s'il te suffit. Limonaire ajoute le look téléphone, la barre de progression, la lecture aléatoire, six thèmes, et la pause des autres dès qu'un lecteur démarre.

Limonaire montre un seul lecteur à la fois, sans choix de la source, sans paroles ni bibliothèque musicale. Pour cela, regarde [omarchy-lyrics](https://github.com/crmne/omarchy-lyrics) (paroles) ou [Omarchy-Spotify](https://github.com/stappmus/Omarchy-Spotify) (parcourir et gérer Spotify).

### Utilisation

La pastille apparaît quand quelque chose joue ou est en pause.

| Geste sur la pastille | Effet |
| --- | --- |
| Clic | ouvre la carte |
| Clic droit | personnaliser |
| Clic milieu | lecture / pause |
| Molette | piste suivante / précédente |

- Au survol, la pastille rappelle ce que fait chaque clic.
- Au clavier : `omarchy-shell limonaire toggle` ouvre la carte, `omarchy-shell limonaire customize` le menu. Associe-les à la touche de ton choix.
- L'icône haut-parleur de la carte ouvre le panneau audio d'Omarchy.
- Avec KDE Connect, ce que joue ton téléphone s'affiche aussi, marqué *Téléphone*. Si les deux jouent, cet ordinateur passe en premier.
- En français et en anglais, selon la langue d'Omarchy.

| Réglage | Choix |
| --- | --- |
| Thème | Pochette (par défaut), Sombre, Clair, Omarchy, Liquid Glass sombre, Liquid Glass clair |
| Titre dans la barre | icône seule, court, normal, long |
| Couleur de la progression | celle du thème, ou celle de la pochette |
| Interrupteurs | fond de la pastille, titre qui défile, vagues, couper les autres lecteurs |

Seul **Pochette** affiche la pochette derrière la carte. **Omarchy** reprend les couleurs, la police et les coins du thème de ton bureau. La carte **Liquid Glass** n'est transparente que si les fenêtres volantes du thème du bureau le sont aussi ; sinon elle reste quasi opaque.

### Un seul son à la fois

Quand un lecteur démarre, Limonaire met les autres en pause sur cet ordinateur (jamais ton téléphone). Pour le désactiver : clic droit sur la pastille, puis **Couper les autres lecteurs**.

Un navigateur présente tous ses onglets comme un seul lecteur : mettre un onglet en pause quand un autre démarre dépend donc du navigateur.

- **Firefox, Zen :** passe `media.audioFocus.management` à `true` dans `about:config`.
- **Chrome, Chromium :** ajoute `AudioFocusEnforcement` à la ligne `--enable-features=` de `~/.config/chrome-flags.conf` (ou `chromium-flags.conf`).

Le navigateur ne fait pas la différence entre la musique et une discussion : avec ce réglage, un salon vocal Discord dans un onglet peut couper la musique d'un autre. Aucun des deux réglages n'a d'exception par site : ouvre la discussion dans son application ou dans un autre navigateur, ou laisse le réglage désactivé.

### Mettre à jour, retirer

```bash
omarchy plugin update foufou-exe.limonaire && omarchy restart shell   # mettre à jour
omarchy plugin disable foufou-exe.limonaire                           # retirer de la barre
omarchy plugin remove foufou-exe.limonaire                            # désinstaller
```

### Ce qu'il touche

- Il n'écrit que sa propre entrée dans `~/.config/omarchy/shell.json`, avec tes choix du menu.
- C'est le lecteur qui annonce sa pochette : le plugin ne dessine donc jamais depuis cette adresse. Un script copie le fichier local, ou télécharge en `https`, carte ouverte, chez Spotify, YouTube, SoundCloud, Deezer ou Bandcamp seulement. Il accepte un PNG, JPEG ou WebP de 8 Mo au plus en 5 secondes, et écrit une copie de 1024 px au plus sous `$XDG_RUNTIME_DIR`, avec `curl` et ImageMagick, fournis avec Omarchy. Toute autre adresse n'affiche pas de pochette. Aucune autre requête réseau.
- Il commande tes lecteurs : lecture, pause, piste, position, aléatoire.
- Comme tout plugin Omarchy, il s'exécute sans bac à sable dans le shell. Le code est court : lis-le.

### État

Nouveau. Testé sur Omarchy 4.6.3 avec la barre horizontale. Un bug, une idée ? [Ouvre une issue](https://github.com/Foufou-exe/omarchy-limonaire/issues). Il te plaît ? [Offre-moi un café](https://buymeacoffee.com/thibautmaue).

## License / Licence

[MIT](LICENSE). `PlayerPopup.qml` is adapted from Omarchy, see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
