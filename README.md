# ✦ cheminee — Burning Logs

**Joyeux Noël et bon réveillon à vous !** 🎄🔥

Un feu de bois fait uniquement de logs d'erreur : ils s'écrivent, rougeoient comme des braises, puis deviennent du charbon. Avec une horloge, des vœux et une petite musique de Noël.

## Lancer le terminal

```powershell
cd C:\Users\elekt\Projets\cheminee
.\cheminee.exe
```

ou double-clique sur `jouer.cmd`.

| Touche | Effet |
|---|---|
| `f` | Remettre des logs dans le feu |
| `m` | Musique on/off |
| `p` ou Espace | Pause |
| `q` | Quitter |

![Aperçu](preview.png)

## Ouvrir le site

En ligne : **https://cheminee.tostivint.bzh**

Ou en local :

```powershell
cd C:\Users\elekt\Projets\cheminee\web
python -m http.server 8765
# puis ouvrir http://localhost:8765
```

Mêmes commandes, en cliquable dans le bandeau : `[f]` remettre des logs dans le feu, `[m]` musique, `[p]` pause, `[gh]` ouvrir le dépôt GitHub, plein écran. Un clic dans le feu déclenche aussi une flambée.

## Exécutable Windows

`cheminee.exe` (ou `jouer.cmd`) lance la version terminal Blood directement dans la console Windows : logs, feu de bois, bandeau, musique MIDI et craquements. Rien d'autre à installer.

