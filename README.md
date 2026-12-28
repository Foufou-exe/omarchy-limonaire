# Limonaire

[English](#limonaire) · [Français](#français)

A phone-style media pill and player card for the [Omarchy](https://omarchy.org) bar. A *limonaire* is the French mechanical organ that played at fairgrounds.

![The pill on the bar and the player card, with demo data](preview.png)

- **Pill:** site or app logo, scrolling title, colour taken from the cover.
- **Card:** cover as background, wavy progress bar, play / pause, next, previous, shuffle.
- Works with any MPRIS player. YouTube is recognised by the page address (Firefox, Zen) or by the window title (Chromium).

## Install

```bash
omarchy plugin add https://github.com/Foufou-exe/omarchy-limonaire.git --enable
```

## Requirements

- Omarchy with its Quickshell shell (tested on 4.6.3). No extra packages.
- Cover art is loaded from the address the player gives (a local file, an `https` or a `data:` image). The plugin makes no other network request and writes no files.
- Clicking the output icon runs `omarchy-shell shell toggle omarchy.audio`.

## Usage

| On the pill | Effect |
| --- | --- |
| Click | open the card |
| Middle click | play / pause |
| Scroll | next / previous track |

- Open the card from the keyboard: `omarchy-shell limonaire toggle`
- Remove it from the bar: `omarchy plugin disable foufou-exe.limonaire`
- Uninstall it: `omarchy plugin remove foufou-exe.limonaire`

### One thing at a time

When a player starts, the plugin pauses the others on this computer (never your phone). To turn that off: `omarchy bar set foufou-exe.limonaire pauseOthers false --json`.

A browser shows all its tabs as a single player, so pausing one tab when another starts is up to the browser:

- **Firefox, Zen:** set `media.audioFocus.management` to `true` in `about:config`.
- **Chrome, Chromium:** add `AudioFocusEnforcement` to the `--enable-features=` line of `~/.config/chrome-flags.conf` (or `chromium-flags.conf`).

## Development

| File | Role |
| --- | --- |
| `BarWidget.qml` | the pill, the choice of player, the actions |
| `PlayerCard.qml` | the card's content (title, buttons…) |
| `WaveSeekBar.qml` | the progress bar and its waves |
| `PlayerPopup.qml` | the card's window |
| `MarqueeText.qml` | the scrolling title |
| `PlayerModel.js` | the pure logic: player, site, durations (tested) |
| `i18n/` | the strings |

```bash
git config core.hooksPath .githooks   # once after cloning
./check.sh                            # validates the plugin and runs the tests
omarchy restart shell                 # applies a change
```

`check.sh` needs Omarchy and Node.

---

## Français

Pastille et carte média pour la barre [Omarchy](https://omarchy.org), sur le modèle d'un téléphone. Un limonaire est l'orgue mécanique des fêtes foraines.

- **Pastille :** logo du site ou de l'appli, titre qui défile, couleur tirée de la pochette.
- **Carte :** pochette en fond, barre de progression à vagues, lecture / pause, suivant, précédent, aléatoire.
- Lit tout lecteur MPRIS. YouTube est reconnu par l'adresse de la page (Firefox, Zen) ou par le titre de la fenêtre (Chromium).

### Installation

```bash
omarchy plugin add https://github.com/Foufou-exe/omarchy-limonaire.git --enable
```

### Prérequis

- Omarchy avec son shell Quickshell (testé en 4.6.3). Aucun paquet en plus.
- La pochette est chargée depuis l'adresse donnée par le lecteur (fichier local, image `https` ou `data:`). Le plugin ne fait aucune autre requête réseau et n'écrit aucun fichier.
- Un clic sur l'icône de sortie audio lance `omarchy-shell shell toggle omarchy.audio`.

### Utilisation

| Geste sur la pastille | Effet |
| --- | --- |
| Clic | ouvre la carte |
| Clic milieu | lecture / pause |
| Molette | piste suivante / précédente |

- Ouvrir la carte au clavier : `omarchy-shell limonaire toggle`
- Retirer de la barre : `omarchy plugin disable foufou-exe.limonaire`
- Désinstaller : `omarchy plugin remove foufou-exe.limonaire`

### Un seul son à la fois

Quand un lecteur démarre, le plugin met les autres en pause sur cet ordinateur (jamais ton téléphone). Pour le désactiver : `omarchy bar set foufou-exe.limonaire pauseOthers false --json`.

Un navigateur présente tous ses onglets comme un seul lecteur : mettre un onglet en pause quand un autre démarre dépend donc du navigateur.

- **Firefox, Zen :** passe `media.audioFocus.management` à `true` dans `about:config`.
- **Chrome, Chromium :** ajoute `AudioFocusEnforcement` à la ligne `--enable-features=` de `~/.config/chrome-flags.conf` (ou `chromium-flags.conf`).

### Développement

Les fichiers et les commandes sont décrits dans la section [Development](#development).

## License / Licence

[MIT](LICENSE). `PlayerPopup.qml` is adapted from Omarchy, see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
