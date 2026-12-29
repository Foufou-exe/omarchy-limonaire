# Limonaire

**Le « lecture en cours » de ton téléphone, sur la barre [Omarchy](https://omarchy.org).** Une pastille et une carte pour Spotify, YouTube et tout autre lecteur MPRIS.

[English](README.md) · [Français](README.fr.md)

![Animation : le titre qui défile dans la barre, la carte du lecteur, les six thèmes choisis au clic droit, puis la pastille sans son fond](preview.gif)

```bash
omarchy plugin add https://github.com/Foufou-exe/omarchy-limonaire.git --enable
```

- **Comme sur un téléphone :** une pastille de la couleur de la pochette, et une carte avec la pochette en fond et une barre de progression à vagues, où l'on peut avancer.
- **Un seul son à la fois :** quand un lecteur démarre, les autres se mettent en pause sur cet ordinateur. Activé par défaut, [un interrupteur](#un-seul-son-à-la-fois) le coupe.
- **Six thèmes**, choisis au clic droit, appliqués tout de suite ([voir la planche](#thèmes)).
- **S'intègre à ta barre :** enlève le fond de la pastille pour ne garder que l'icône et le titre, comme tes autres widgets.
- **Rien à préparer :** aucun paquet en plus, aucun compte, aucun fichier de réglages à modifier.

## Thèmes

![La pastille et la carte dans les six thèmes : Pochette, Sombre, Clair, Omarchy, Liquid Glass sombre et Liquid Glass clair](docs/themes.png)

Seul **Pochette** affiche la pochette derrière la carte. **Omarchy** reprend les couleurs, la police et les coins du thème de ton bureau. La carte **Liquid Glass** n'est transparente que si les fenêtres volantes du thème du bureau le sont aussi ; sinon elle reste quasi opaque.

## Est-ce pour toi ?

Omarchy fournit déjà un widget **Media** : le titre dans la barre, et une fenêtre avec la pochette, les boutons de lecture et le choix de la source. Garde-le s'il te suffit. Limonaire ajoute le look téléphone, la barre de progression, la lecture aléatoire, six thèmes, et la pause des autres dès qu'un lecteur démarre.

Limonaire montre un seul lecteur à la fois, sans choix de la source, sans paroles ni bibliothèque musicale. Pour cela, regarde [omarchy-lyrics](https://github.com/crmne/omarchy-lyrics) (paroles) ou [Omarchy-Spotify](https://github.com/stappmus/Omarchy-Spotify) (parcourir et gérer Spotify).

## Utilisation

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


## Un seul son à la fois

Quand un lecteur démarre, Limonaire met les autres en pause sur cet ordinateur (jamais ton téléphone). Pour le désactiver : clic droit sur la pastille, puis **Couper les autres lecteurs**.

Un navigateur présente tous ses onglets comme un seul lecteur : mettre un onglet en pause quand un autre démarre dépend donc du navigateur.

- **Firefox, Zen :** passe `media.audioFocus.management` à `true` dans `about:config`.
- **Chrome, Chromium :** ajoute `AudioFocusEnforcement` à la ligne `--enable-features=` de `~/.config/chrome-flags.conf` (ou `chromium-flags.conf`).

Le navigateur ne fait pas la différence entre la musique et une discussion : avec ce réglage, un salon vocal Discord dans un onglet peut couper la musique d'un autre. Aucun des deux réglages n'a d'exception par site : ouvre la discussion dans son application ou dans un autre navigateur, ou laisse le réglage désactivé.

## Mettre à jour, retirer

```bash
omarchy plugin update foufou-exe.limonaire && omarchy restart shell   # mettre à jour
omarchy plugin disable foufou-exe.limonaire                           # retirer de la barre
omarchy plugin remove foufou-exe.limonaire                            # désinstaller
```

## Ce qu'il touche

- Il n'écrit que sa propre entrée dans `~/.config/omarchy/shell.json`, avec tes choix du menu.
- C'est le lecteur qui annonce sa pochette : le plugin ne dessine donc jamais depuis cette adresse. Un script copie le fichier local, ou télécharge en `https`, carte ouverte, chez Spotify, YouTube, SoundCloud, Deezer ou Bandcamp seulement. Il accepte un PNG, JPEG ou WebP de 8 Mo au plus en 5 secondes, et écrit une copie de 1024 px au plus sous `$XDG_RUNTIME_DIR`, avec `curl` et ImageMagick, fournis avec Omarchy. Toute autre adresse n'affiche pas de pochette. Aucune autre requête réseau.
- Il commande tes lecteurs : lecture, pause, piste, position, aléatoire.
- Comme tout plugin Omarchy, il s'exécute sans bac à sable dans le shell. Le code est court : lis-le.

## État

Nouveau. Testé sur Omarchy 4.6.3 avec la barre horizontale. Un bug, une idée ? [Ouvre une issue](https://github.com/Foufou-exe/omarchy-limonaire/issues). Il te plaît ? [Offre-moi un café](https://buymeacoffee.com/thibautmaue).

Un *limonaire* est l'orgue mécanique qui jouait dans les fêtes foraines.

## Licence

[MIT](LICENSE). `PlayerPopup.qml` est adapté d'Omarchy, voir [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
