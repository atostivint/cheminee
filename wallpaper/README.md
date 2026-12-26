# Burning Logs — wallpaper pour Wallpaper Engine

Le feu de logs d'erreur de [cheminee.tostivint.bzh](https://cheminee.tostivint.bzh) en fond d'écran Windows, via **Wallpaper Engine** (Steam). C'est un wallpaper de type **web** : le site tourne tout seul (flambées automatiques, horloge, vœux, musique MIDI et craquements), sans clavier ni souris. Toute la page est exécutée en Blood (WebAssembly).

## Prérequis

- Windows avec **Wallpaper Engine** installé depuis Steam et lancé au moins une fois.
- Le dépôt **https://github.com/atostivint/cheminee** (bouton *Code → Download ZIP*, ou `git clone`).
- Rien d'autre : le dossier prêt à l'emploi `wallpaper/burning-logs` est déjà dans le dépôt (pas de compilation, pas de ffmpeg).

## Installation automatique (recommandée)

1. Récupérer et décompresser le dépôt.
2. Ouvrir PowerShell dans le dossier `cheminee\wallpaper` et lancer :

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```

   Le script localise Wallpaper Engine (registre Steam et bibliothèques Steam), copie le wallpaper dans `wallpaper_engine\projects\myprojects\burning-logs` et affiche le chemin obtenu.
   Si Wallpaper Engine est installé ailleurs :

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1 -WallpaperEnginePath "D:\Steam\steamapps\common\wallpaper_engine"
   ```

3. Relancer Wallpaper Engine (le quitter complètement puis le rouvrir).
4. Onglet **Installed** → **Burning Logs** → **Apply** (ou double-clic sur la vignette).

Si le script refuse d'écrire dans `Program Files`, relancer PowerShell en administrateur, ou passer par l'installation manuelle ci-dessous.

## Installation manuelle

1. Copier le dossier `wallpaper\burning-logs` tel quel dans :
   `...\Steam\steamapps\common\wallpaper_engine\projects\myprojects\burning-logs`
   (le dossier doit contenir `index.html`, `project.json`, `adapter.js`, `cheminee.wasm`, `preview.jpg` et `music/`).
2. Relancer Wallpaper Engine → onglet **Installed** → **Burning Logs** → **Apply**.

## Réglages (panneau de droite du wallpaper dans Wallpaper Engine)

| Réglage | Défaut | Effet |
|---|---|---|
| **Langue / Language** | Français | Bandeau et vœux en français ou en anglais (les logs restent en anglais) |
| **Musique de Noël** | Activée | Musique MIDI on/off ; les craquements du feu restent actifs |
| **Qualité / résolution interne** | Équilibré (1920) | Largeur interne du framebuffer : Économique = 1280 px (le plus léger), Équilibré = 1920 px, Native = résolution de l'écran. Le canvas est étiré en plein écran. Un changement recharge le wallpaper. |
| **Images par seconde** | 15 | Cadence de rendu du wallpaper (5 à 30). Plus bas = moins de CPU ; l'audio n'est pas affecté. |

**Empreinte** : le wallpaper plafonne la résolution interne (au lieu de rendre en pleine résolution 3440×1440) et la cadence de rendu, et arrête toute relance audio dès que le son tourne. Pour consommer le moins possible : *Qualité = Économique* et *Images par seconde = 8 à 10*.

- **Son** : Wallpaper Engine coupe le son des wallpapers par défaut. Vérifier que le volume du wallpaper n'est pas en sourdine (icône haut-parleur sur la vignette / réglages Audio de Wallpaper Engine). Le wallpaper redemande automatiquement le démarrage de l'audio, sans clic.
- **Résolution** : la grille s'adapte à la taille du bureau ; un changement de résolution recharge le wallpaper.
- **Bureau uniquement** : sur le bureau, les icônes interceptent les clics et le clavier n'arrive pas au wallpaper ; les boutons `[f] [m] [p] [gh]` et les touches ne servent donc que sur le site. Le feu tourne seul (flambées automatiques toutes les ~24–32 s).

## Désinstaller

Retirer Burning Logs dans Wallpaper Engine, puis supprimer le dossier
`wallpaper_engine\projects\myprojects\burning-logs`.

## Partager / publier sur le Steam Workshop

Le wallpaper n'est pas (encore) publié sur le Steam Workshop. Pour le partager publiquement, ouvrir le projet dans l'éditeur Wallpaper Engine puis l'envoyer sur le Workshop depuis l'éditeur (compte Steam requis). En attendant, partager le dépôt ou le seul dossier `wallpaper/burning-logs` suffit : il s'installe par `install.ps1` ou par copie manuelle.

## Reconstruire le dossier `burning-logs`

Après une modification du site (`web/index.html`, `web/cheminee.wasm`) ou de l'adaptateur :

```powershell
cd wallpaper
powershell -ExecutionPolicy Bypass -File .\build.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`build.ps1` régénère `wallpaper/burning-logs` à partir de `web/`, de `adapter.js` et de `project.json` (l'aperçu `preview.jpg` est recréé depuis `web/preview.png` si ffmpeg est disponible, sinon `preview.png` est utilisé).

## Fichiers

| Fichier | Rôle |
|---|---|
| `project.json` | Manifeste Wallpaper Engine (`type: web`, propriétés Langue et Musique, aperçu, titre) |
| `adapter.js` | Pont Wallpaper Engine → page : applique les propriétés (touches `l` / `m` envoyées au wasm) et relance l'AudioContext sans geste utilisateur |
| `build.ps1` | Assemble le dossier prêt à installer `burning-logs/` |
| `install.ps1` | Copie `burning-logs/` dans le dossier `myprojects` de Wallpaper Engine |
| `burning-logs/` | Dossier du wallpaper prêt à copier (généré par `build.ps1`) |
