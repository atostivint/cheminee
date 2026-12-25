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

## Exécutables (Windows, Linux, macOS, BSD)

Pour lancer Burning Logs sans navigateur ouvert à la main, des exécutables autonomes sont publiés dans les releases GitHub :

**https://github.com/atostivint/cheminee/releases**

- Windows : `burning-logs-windows-amd64.exe`
- Linux : `burning-logs-linux-amd64` / `burning-logs-linux-arm64`
- macOS : `burning-logs-macos-amd64` / `burning-logs-macos-arm64`
- BSD : `burning-logs-freebsd-amd64`, `burning-logs-openbsd-amd64`, `burning-logs-netbsd-amd64`

Ils sont aussi téléchargeables directement depuis la page, avec le bouton `[dl]`. Double-clique (ou lance le fichier) : il ouvre la page dans ton navigateur par défaut. Laisse la fenêtre ouverte, Ctrl+C pour quitter. Options : `--no-open`, `--port N`. En SSH ou sans affichage, aucun navigateur n'est lancé : le programme affiche l'adresse et la commande `ssh -L ...` à copier pour ouvrir la page depuis ta machine.

## Le dépôt

**https://github.com/atostivint/cheminee**

La vidéo `cheminee.mp4` montre le terminal en vrai. Le dossier `web/` contient la version site, elle aussi entièrement écrite en Blood. Le dossier `launcher/` contient le petit lanceur qui embarque cette page dans les exécutables.
