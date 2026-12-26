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

## En fond d'écran (Wallpaper Engine)

Le site existe aussi comme wallpaper **web** pour Wallpaper Engine (Windows / Steam) : le feu, l'horloge, les vœux et la musique tournent seuls sur le bureau, avec quatre réglages (langue, musique, qualité/résolution interne, images par seconde).

Installation pour soi ou pour d'autres : voir **[wallpaper/README.md](wallpaper/README.md)**.
En résumé, dans `wallpaper\` : `powershell -ExecutionPolicy Bypass -File .\install.ps1`, puis relancer Wallpaper Engine → **Installed** → **Burning Logs** → **Apply**. Le dossier prêt à copier est `wallpaper\burning-logs`.

## Exécutables (Blood)

- **Windows** : `cheminee.exe` (ou `jouer.cmd`) — terminal Blood natif (console Windows + son).
- **Linux x86_64** : `burning-logs-linux-x64` — portage POSIX Blood pur (terminal ANSI 24 bits, logs, feu, MIDI + son via `pw-play`/`paplay`/`aplay`/`ffplay`, ou PowerShell SoundPlayer sous WSL). Sur WSL sans lecteur : `sudo apt install pulseaudio-utils`.
- **Linux ARM64** : `burning-logs-linux-arm64` — même portage compilé sur le serveur Oracle ARM64.
- **Musique** : `m` relance toujours un **autre** chant que le précédent (tirage aléatoire parmi les six) ; en fin de playlist, le site web enchaîne aussi sur un autre chant. Pour le terminal, le WAV est régénéré dans l'ordre à partir du chant tiré.
- **Release à jour : `v1.1.4`** — au lancement, le chant de départ est tiré au hasard (et non plus toujours le premier) ; chaque relance `m` change de chant — les six MIDI de Noël sont embarqués dans chaque exécutable : lancer le fichier seul (sans dossier `music/`) suffit pour avoir le feu **et la musique**. La `v1.0.0` n'avait pas le son Linux, la `v1.1.0` n'embarquait pas les MIDI.
- **macOS / BSD** : non fournis pour l'instant.

Les deux binaires sont dans les releases GitHub : **https://github.com/atostivint/cheminee/releases** (remplacer par le bon lien ci-dessous).

Dépôt : **https://github.com/atostivint/cheminee**
