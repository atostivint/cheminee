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

## Exécutables (Blood)

- **Windows** : `cheminee.exe` (ou `jouer.cmd`) — terminal Blood natif (console Windows + son).
- **Linux x86_64** : `burning-logs-linux-x64` — portage POSIX Blood pur (terminal ANSI 24 bits, logs, feu, MIDI + son via `pw-play`/`paplay`/`aplay`/`ffplay`, ou PowerShell SoundPlayer sous WSL). Sur WSL sans lecteur : `sudo apt install pulseaudio-utils`.
- **Linux ARM64** : `burning-logs-linux-arm64` — même portage compilé sur le serveur Oracle ARM64.
- **Release à jour : `v1.1.0`** (la `v1.0.0` ne contenait pas le son Linux).
- **macOS / BSD** : non fournis pour l'instant.

Les deux binaires sont dans les releases GitHub : **https://github.com/atostivint/cheminee/releases** (remplacer par le bon lien ci-dessous).

Dépôt : **https://github.com/atostivint/cheminee**
