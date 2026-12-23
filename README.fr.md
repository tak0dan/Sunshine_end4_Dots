[English](README.md) | [Українська](README.uk.md) | [Español](README.es.md) | [Français](README.fr.md)

# Sunshine end-4 Dots

Les [dots Hyprland illogical-impulse d'end-4](https://github.com/end-4/dots-hyprland), avec les
changements de Sunshine par-dessus : raccourcis clavier retravaillés, les notifications ne volent plus le focus, dispositions de clavier par fenêtre
qui apprennent vos habitudes, tapotements du pavé tactile avec repli automatique, thèmes btop, Spotify et icônes
pilotés par le fond d'écran, terminaux transparents, un message d'accueil fastfetch avec vos propres dates
importantes et `cpmatrix`.

Le projet d'origine est installé tel qu'end-4 le livre, épinglé au commit
[`2f2a376f`](https://github.com/end-4/dots-hyprland/commit/2f2a376fdb2ad738bf55f693dd0b474b64bb0ab8)
(celui sur lequel le correctif est fait), et [`patch/dots-hyprland.patch`](patch/dots-hyprland.patch)
est appliqué par-dessus avant que quoi que ce soit ne soit copié dans votre dossier personnel.

## Installation

Sur un système basé sur Arch (Arch, EndeavourOS, Garuda, CachyOS, ...), avec votre utilisateur normal :

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/tak0dan/Sunshine_end4_Dots/main/install.sh)
```

Utilisez exactement cette forme `bash <(...)`, pas `curl ... | bash` : les installateurs posent des questions et ont besoin
de votre clavier. Déconnectez-vous puis reconnectez-vous une fois terminé.

Ce qu'il fait, dans l'ordre :

1. récupère ce dépôt dans `~/.cache/sunshine_end4_dots`
2. place les dots d'end-4 au commit épinglé dans `~/.cache/sunshine_end4_dots-upstream` et applique le correctif
3. exécute l'installateur propre à end-4 (`./setup install`) : ses dépendances, services et fichiers de configuration,
   désormais avec ces changements. Il propose de sauvegarder toute configuration qu'il écraserait.
4. copie ce que l'installateur d'end-4 ne copie pas : `~/.config/hypr/scripts/` et `cpmatrix`
5. installe les paquets supplémentaires de [`packages.txt`](packages.txt) (demande pour les facultatifs)
6. pose des questions sur vos choix ([`scripts/configure.sh`](scripts/configure.sh), Entrée conserve l'existant, relancez-le quand vous voulez) :
   dispositions de clavier ; touches du terminal et de fermeture (préréglage sun `Super+Q` / `Super+C`, préréglage end4 `Super+Enter` / `Super+Q`) ;
   sur les machines Lenovo, la rotation automatique (désactivée sauf si vous dites oui) ; logo fastfetch ; les fonds d'écran Sunshine ; quelles applications
   prennent leurs couleurs du fond d'écran (btop, Spotify, icônes)
7. demande les dates importantes que fastfetch doit compter (voir ci-dessous)
8. exécute [`services.sh`](services.sh), qui s'assure que chaque service nécessaire est activé et en marche

Relancer la commande en une ligne met tout à jour vers la dernière version de ce dépôt. Vos dates
importantes sont conservées.

Options (après la commande, p. ex. `bash <(curl ...) --skip-packages`) :

| option | effet |
|---|---|
| `--skip-end4` | ne pas exécuter l'installateur d'end-4 (seulement le correctif et les extras) |
| `--skip-packages` | ne pas installer les paquets supplémentaires |
| `--skip-dates` | ne pas demander les dates importantes |
| `--skip-services` | ne pas exécuter `services.sh` |
| `--skip-options` | ne pas demander les dispositions, touches, logo, fonds d'écran et couleurs |
| `-y`, `--yes` | ne pas demander pour les paquets facultatifs (n'installe que les requis) |
| `-- ARGS` | transmis au `./setup install` d'end-4, p. ex. `-- --skip-fish` |

## Changements par rapport à end-4

### Raccourcis clavier

| touches | end-4 | Sunshine |
|---|---|---|
| `Super+Q` | fermer la fenêtre | ouvrir le terminal |
| `Super+C` | éditeur de code | fermer la fenêtre |
| `Super+Shift+C` | pipette à couleurs (hyprpicker) | tuer de force la fenêtre au focus |
| `Super+Shift+Alt+Q` | cliquer sur une fenêtre pour la tuer | tuer de force la fenêtre au focus |
| `Super+B` | barre latérale gauche (`Super+A` / `Super+O` l'ouvrent toujours) | navigateur (`Super+W` aussi) |
| `Super+Space` | — | basculer mosaïque/flottante (`Super+Alt+Space` fonctionne toujours) |
| `Super+Shift+flèches` | déplacer la fenêtre | redimensionner la fenêtre (se répète tant qu'on maintient) |
| `Super+Alt+flèches` | — | déplacer la fenêtre |
| `Super+Shift+chiffre` | — | déplacer la fenêtre vers cet espace de travail et la suivre |
| `Ctrl+Super+chiffre` | — | déplacer la fenêtre vers cet espace de travail, en restant où vous êtes |
| `Super+Alt+chiffre` | déplacer la fenêtre vers l'espace de travail en silence | — (utilisez `Ctrl+Super+chiffre`) |
| `Super+chiffre` | aller à l'espace de travail | idem ; appuyé sur l'espace de travail actuel, revient au précédent |
| `Alt+Tab` / `Alt+Shift+Tab` | — | fenêtre suivante / précédente de l'espace de travail ; une fenêtre plein écran ou maximisée transmet son mode à la suivante |
| `Shift+Alt` (maintenir Shift) | — | changer la disposition du clavier pour la seule fenêtre au focus |
| `Alt+Shift` (maintenir Alt) | — | changer la disposition du clavier partout |
| `Ctrl+Super+Backslash` | redimensionner à 640×480 (cassé dans la config Lua) | corrigé |

Appuyer sur `Super` seul ouvre toujours la recherche. Depuis Hyprland 0.57, le relâchement de `Super` est signalé
même après qu'une autre touche a été pressée avec lui ; dans la config d'end-4, chaque combinaison avec `Super` ouvrait donc aussi
la recherche. Désormais chaque raccourci qui utilise `Super` indique aussi au shell qu'il s'agissait d'une combinaison, si bien que seul
un appui isolé ouvre la recherche.

Les touches numériques de la rangée du haut ne sont liées que par nom de touche. end-4 les liait aussi par code de touche brut, pour
les dispositions dont la rangée de chiffres tape d'autres caractères (AZERTY, par exemple). Les deux liaisons se déclenchaient sur un seul
appui, ce qui cassait la bascule « retour à l'espace de travail précédent » ; le jeu de codes de touche a donc été supprimé.
Sur de telles dispositions, utilisez le pavé numérique, qui reste lié.

### Fenêtres et notifications

- **Les notifications ne vous tirent plus vers un autre espace de travail.** end-4 a `focus_on_activate = true` :
  quand une application réclame de l'attention (un nouveau message Telegram, un lien ouvert dans un navigateur en
  arrière-plan), Hyprland bascule dessus. C'est désactivé ; la fenêtre est marquée urgente à la place.
  Telegram a aussi sa propre règle, comme filet de sécurité pour les applications qui passent par le chemin d'activation X11.
- **Démarrage automatique :** le terminal par défaut exécutant `cpmatrix` sur l'espace de travail 1 et le navigateur par défaut sur
  l'espace de travail 2. « Par défaut » désigne les réglages `terminal` et `browser` d'end-4 (le premier installé de
  leurs listes), ou les vôtres dans `~/.config/hypr/custom/variables.lua`. Ils ne sont placés sur leur espace de travail qu'au
  démarrage ; les fenêtres ouvertes plus tard vont sur l'espace de travail courant.
- **Dispositions de clavier :** `us`, `es`, `ua`. Chaque fenêtre retient sa propre disposition
  (`Tak0-Per-Window-Switch.py`). `layout_tracker.py` apprend aussi quelle disposition vous utilisez dans chaque application :
  `python3 ~/.config/hypr/hyprland/scripts/layout_tracker.py stats`. Les deux s'exécutent comme services utilisateur et
  se rattachent après un redémarrage de Hyprland au lieu de surveiller des sockets morts.
- **Pavé tactile :** un tapotement à un doigt = clic gauche, tapotement en bas à droite = clic droit, tapotement puis maintien = glisser
  (`tak0-touchpad-taps`). Si ce service s'arrête, le tapotement natif de libinput prend automatiquement le relais, sauf sur
  libinput 1.33.0, qui a fait avorter Hyprland : là, une notification s'affiche et appuyer sur le pavé clique toujours.
- **L'indicateur de disposition de la barre** suit un changement immédiatement et affiche toujours la disposition du
  clavier sur lequel vous tapez. La version d'end-4 prenait le dernier événement de n'importe quel périphérique, y compris les
  virtuels, cherchait chaque nom avec un processus distinct (perdant des changements rapides successifs)
  et animait chaque changement.
- **Zen Browser est le navigateur par défaut** : il est installé, défini comme défaut du système pour les liens et
  les fichiers HTML (`services.sh`), et premier dans la liste des navigateurs de Hyprland (Zen, Firefox, Brave, Chromium,
  puis Google Chrome ; end-4 essaie Chrome d'abord), que le démarrage automatique et `Super+W` / `Super+B` utilisent.
- La bordure de la fenêtre active est la couleur d'accent unie (end-4 : un contour discret).

### Menu des fichiers de configuration

Un bouton document dans la barre (entre le widget multimédia et les espaces de travail) et dans la barre latérale
droite (à côté de Réglages) ouvre la liste de tous les fichiers de configuration de cet ensemble, groupés en Hyprland,
vos surcharges, shell et terminaux, applications et thèmes, et scripts et services. Cliquez sur un fichier pour l'ouvrir
dans votre éditeur de texte par défaut (l'application par défaut du système pour le texte brut) ; clic droit pour ouvrir
son dossier. Les fichiers qui n'existent pas sur votre machine sont masqués. Aussi disponible via
`qs -c ii ipc call configFiles toggle` et comme raccourci global `quickshell:configFilesToggle`.

### Terminaux et shell

- **foot** (le terminal par défaut) : `Ctrl+C` interrompt (end-4 : copier), copier est `Ctrl+Shift+C`,
  coller `Ctrl+Shift+V`. 20 % de transparence.
- **kitty** : `Ctrl+C` interrompt (end-4 : copier ou interrompre), copier est `Ctrl+Shift+C`. 40 % de transparence,
  réglable. Sa configuration est fournie avec le correctif.
- Le jeu de couleurs du terminal ne force plus un arrière-plan opaque, la transparence se voit donc.
- **fish** : exécute fastfetch à chaque nouveau shell, `Ctrl+V` colle depuis le presse-papiers, `~/.local/bin`
  est ajouté au PATH.
- **starship** : l'invite affiche l'heure.

### Thèmes pilotés par le fond d'écran

Régénérés à chaque changement de fond d'écran (`Ctrl+Super+T`) par
`~/.config/matugen/templates/wallpaper-theme/wallpaper-theme.py`. Il échantillonne le fond d'écran, regroupe
ses couleurs en familles de teintes, les numérote, et complète la palette avec des teintes complémentaires,
complémentaires divisées, en triade et analogues sur le cercle chromatique du peintre. Un fond d'écran vert et noir
reçoit aussi du rose et de l'ocre. Les rôles sont ensuite attribués avec une hiérarchie fixe, une échelle de tons et un
budget de chroma, calibrés sur Material/matugen, de sorte que le résultat reste calme.

- **btop** : `~/.config/btop/themes/wallust.theme`, rechargé dans les instances btop en cours d'exécution. btop reçoit aussi
  un arrière-plan transparent et se rafraîchit toutes les 100 ms (défaut de btop : 2 s).
- **Spotify** (avec spicetify) : le thème « Wallpaper », appliqué sans redémarrer Spotify.
- **Icônes** : Wallpaper-dark et Wallpaper-light, recolorées à partir de Breeze et utilisées par les applications KDE/Qt.
- matugen écrit aussi un `matugen.theme` de style Material pour btop, que vous pouvez choisir dans les options de btop.

### Autres

- **Dolphin** : fichiers cachés affichés dans le panneau des dossiers ; la vue et la barre latérale légèrement transparentes.
- **fastfetch** : un logo de soleil et des compteurs pour vos dates importantes.
- **cpmatrix** dans `~/.local/bin` : une pluie hexadécimale façon cmatrix avec des fenêtres de piratage de Cyberpunk 2077 et
  des widgets système en direct. Lancez `cpmatrix` (`q` quitte, `cpmatrix -h` pour les options). Il ne nécessite que Python.

## Dates importantes

fastfetch affiche depuis combien de temps date chaque événement, par exemple :

```
│ ├󰃭 Running Linux (since 2024-03-17)
│ │ └2 years 7 months
│ └󰃭 At my job (since 2025-09-01)
│   └428 days
```

L'installateur les demande. Modifiez-les à tout moment avec :

```bash
~/.cache/sunshine_end4_dots/scripts/set-dates.sh
```

Elles sont enregistrées dans `~/.config/fastfetch/custom-info.json`.

## Services

`services.sh` vérifie et corrige si nécessaire :

- `tak0-per-window-switch.service` (utilisateur) : l'écouteur de disposition de clavier par fenêtre
- `hypr-layout-tracker.service` (utilisateur) : le suivi d'usage des dispositions par application
- `tak0-touchpad-taps.service` (utilisateur) : tapotement à un doigt = clic / tapotement en bas à droite = clic droit
- `ydotool.service` (utilisateur) et `bluetooth.service`, sur lesquels s'appuie le shell d'end-4
- l'appartenance aux groupes `video` et `input`
- numpy et pillow de Python (générateur de thèmes) et `~/.local/bin` dans le PATH (cpmatrix)
- Zen Browser comme navigateur par défaut du système
- le thème btop généré et les thèmes d'icônes, et les réglages de spicetify si spicetify est installé

```bash
~/.cache/sunshine_end4_dots/services.sh --check   # rapport seulement
~/.cache/sunshine_end4_dots/services.sh           # rapport et correction
```

Pour le thème de Spotify, spicetify a besoin d'un accès en écriture au dossier de Spotify une fois. C'est l'étape
documentée de spicetify, elle vous est donc laissée : `sudo chmod a+wr /opt/spotify -R && spicetify backup apply`.

## Paquets supplémentaires

En plus des dépendances d'end-4 (voir [`packages.txt`](packages.txt)) :

- requis : `foot`, `btop`, `fastfetch`, `socat`, `libnotify`, `python-numpy`, `python-pillow` et,
  depuis l'AUR, `zen-browser-bin`
- facultatifs : `lm_sensors` (températures dans btop), `easyeffects` (end-4 le lance mais ne l'installe pas),
  et depuis l'AUR `spotify` et `spicetify-cli`

Les paquets AUR sont installés avec `paru` ou `yay` si l'un d'eux est installé.

## Mettre à jour le correctif (mainteneurs)

Modifiez la configuration en place, puis :

```bash
tools/build-patch.sh
```

Il reconstruit `patch/dots-hyprland.patch` à partir des fichiers listés dans `patch/files.txt`, remplace
les fichiers de `tools/examples/` (dates personnelles et le démarrage automatique publié dans
`hypr/hyprland/execs.lua`, donc modifiez cette copie pour les changements de démarrage automatique), et vérifie que le correctif s'applique à un checkout propre d'end-4
et reproduit les fichiers en place.

## Désinstaller

Utilisez le désinstallateur d'end-4 : `cd ~/.cache/sunshine_end4_dots-upstream && ./setup uninstall`. Puis
supprimez les extras : `~/.local/bin/cpmatrix`, `~/.config/hypr/scripts/` et les services utilisateur :

```bash
for u in tak0-per-window-switch.service hypr-layout-tracker.service tak0-touchpad-taps.service; do
    systemctl --user disable --now "$u"
    rm -f "$HOME/.config/systemd/user/$u"
done
```

## Licence

GPL-3.0, comme les dots d'end-4 sur lesquels il est basé. Voir [LICENSE](LICENSE). Tout le mérite du projet
d'origine revient à [end-4](https://github.com/end-4/dots-hyprland).
