# Now Playing

Pastille et carte média pour la barre [Omarchy](https://omarchy.org), sur le modèle d'un téléphone.

![La carte ouverte, avec des données d'exemple](preview.png)

- Pastille : logo du site ou de l'appli, titre qui défile, couleur tirée de la pochette.
- Carte : pochette en fond, barre de progression à vagues, lecture / pause, suivant, précédent, aléatoire.
- Lit tout lecteur MPRIS. YouTube est reconnu par l'adresse de la page (Firefox, Zen) ou par le titre de la fenêtre (Chromium).

## Installation

```bash
omarchy plugin add https://github.com/Foufou-exe/omarchy-nowplaying.git --enable
```

## Utilisation

| Geste sur la pastille | Effet |
| --- | --- |
| Clic | ouvre la carte |
| Clic milieu | lecture / pause |
| Molette | piste suivante / précédente |

- Ouvrir la carte au clavier : `omarchy-shell nowplaying toggle`
- Retirer de la barre : `omarchy plugin disable thibaut.nowplaying`

## Développement

| Fichier | Rôle |
| --- | --- |
| `BarWidget.qml` | la pastille, le choix du lecteur, les actions |
| `PlayerCard.qml` | le contenu de la carte (titre, boutons…) |
| `WaveSeekBar.qml` | la barre de progression et ses vagues |
| `PlayerPopup.qml` | la fenêtre de la carte |
| `MarqueeText.qml` | le titre qui défile |
| `PlayerModel.js` | la logique pure : lecteur, site, durées (testée) |
| `i18n/` | les textes |

```bash
git config core.hooksPath .githooks   # une fois après un clone
./check.sh                            # validation du plugin et tests
omarchy restart shell                 # applique une modification
```

`check.sh` demande Omarchy et Node.

## Licence

[MIT](LICENSE). `PlayerPopup.qml` est adapté d'Omarchy : voir [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
