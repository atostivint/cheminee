This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

# Notes techniques (terminal + site web)

## Dépôt

Un seul dépôt : `C:\Users\elekt\Projets\cheminee` → https://github.com/atostivint/cheminee (branche `main`).
Les README sont volontairement simples (vœux + comment lancer) ; les instructions techniques vivent ici.

- Terminal : `main.blood`, `midi.blood`, `package.blood`, `music/*.mid`, `preview.png`, `cheminee.mp4`, `tools/record_video.py`, `jouer.cmd`.
- Site web : `web/` (Blood compilé en wasm32-unknown-unknown), `web/CNAME` = `cheminee.tostivint.bzh`, `web/.nojekyll`, `web/og.png` (Open Graph 1200×630), `web/music/*.mid`, `web/blood/`.

## Terminal (Windows, Blood 0.0.19)

```powershell
blood check
blood lint
blood test
blood build
.\cheminee.exe
```

- 10 tests Blood. FFI Win32 + WinMM (`PlaySoundA`), WAV 16 bits mono 22 050 Hz (~3 min 22, ~8,9 Mo) écrit dans `%TEMP%\cheminee-carols.wav` puis bouclé.
- Options : `--playlist`, `--midi FICHIER`, `--music DOSSIER`, `--no-music`, `--frames N`, `--warm S`, `--seed N`, `--width/--height`, `--out FICHIER`, `--wav-out FICHIER`.
- MIDI lus à l'exécution dans `music/` (tri alphabétique) ; `midi.blood` est un parseur SMF pur Blood.
- Logs : 34 modèles d'incidents en anglais ; modes ligne simple / bloc atomique / flux kernel (`event_mode_for`). Flambée `f` : `burst_left = 4.6`, drain des pauses ×3.2, frappe ×1.6, pauses de blocs ×0.3 ; aussi auto toutes ~24–32 s.
- Bandeau : horloge locale, « Joyeux Noël et bon réveillon à vous », `[f]` `[m]` `[p]` `[q]` ; s'adapte aux terminaux étroits.
- `cheminee.mp4` : 30 s, 1280×720, 24 i/s, H.264+AAC, enregistrée via ConPTY par `tools/record_video.py` (nécessite pywinpty, Pillow, fonttools, ffmpeg).
- Le projet voisin `C:\Users\elekt\Projets\crashworks` (feu d'artifice de logs) est conservé à part.

## Site web (Burning Logs)

- `web/index.html` : canvas 1024×576 + mince fil JS (charger `cheminee.wasm`, copier l'image, transmettre clavier/souris, brancher l'audio). Tout le visible et l'audio sont exécutés par le wasm Blood.
- `web/blood/main.blood` : logs, combustion, glitchs, bandeau, clics/clavier, rendu RVBA, synthèse audio temps réel (44 100 Hz, ScriptProcessor 4096).
- `web/blood/midi_data.blood` : six MIDI embarqués en octets (983 notes, ~202,2 s en boucle) ; `web/blood/font_data.blood` : police 8×8 (font8x8 domaine public, ASCII + latin étendu + blocs).
- Exports : `p_init(seed, an, mois, jour, secondes_du_jour, vw, vh) -> handle u64`, `p_fb_width`, `p_fb_height`, `p_clock`, `p_frame(h, ptr_image, dt_us)`, `p_key(h, code)` (f=102, m=109, p=112, espace=32), `p_click(h, x, y)`, `p_hover(h, x, y)` (1 f, 2 m, 3 p, 4 gh, 5 plein écran), `p_take_fs`, `p_take_git`, `p_music_on`, `p_audio(h, ptr, frames)`, `p_audio_reset`, sondes `p_state`, `p_scroll`, `p_lines`, `p_burst_ms`, `p_flash`, `p_time_ms`, `p_events`, `p_total_ms`.
- Bouton `[gh]` : uniquement web ; `p_take_git` → JS ouvre `https://github.com/atostivint/cheminee` (`_blank`, `noopener,noreferrer`).
- Le bandeau utilise des espaces de 1 cellule entre commandes ; quand musique + pause sont actifs, le libellé `f` passe en version courte « + de logs ».
- Musique ON par défaut (`music_on: true` dans `Page.new`). Le JS crée l'AudioContext au chargement (souvent suspendu par la politique d'autoplay), puis `unlockAudio` sur `pointerdown`/`keydown`/`touchstart` le reprend sans avoir à appuyer sur `m`. `m` reste le mute on/off.
- Firefox : ne jamais garder une `ImageData` construite sur un ancien `memory.buffer` — quand le wasm grandit sa mémoire, l'ancien buffer est détaché et `putImageData` figeait/cassait l'onglet. `imageData()` compare `fbBuffer` (référence au buffer stocké) à `ex.memory.buffer` et recrée l'ImageData après croissance.
- Grille adaptative (pas de taille fixe) : `p_init(seed, an, mois, jour, secondes, vw, vh)` calcule `cols = vw / 10` (min 24), `fb_w = cols * cell_w`, `target_h = vh * fb_w / vw`, `log_rows = (target_h - footer_px) / cell_h` (min 12). Desktop : `cell 8×16`, `footer_px 16`, `rows = log_rows + 1`, `fb 1536×864` pour 1920×1080, `2752×1152` pour 3440×1440 (~12 ms/image), `1088×608` pour 1366×768. Le canvas CSS remplit `100vw × 100dvh` (aucun plafond) ; le JS lit `p_fb_width`/`p_fb_height` après `p_init` pour dimensionner canvas et framebuffer, et recharge la page (debounce 350 ms) si la largeur change de plus de 60 px ou, en desktop, la hauteur de plus de 120 px. Plein écran : `skipResizeReload()` (flag `fsPending` ou `document.fullscreenElement`) empêche tout rechargement pendant le plein écran ; `fullscreenchange` remet `startW/startH` à jour pour que l'entrée/sortie ne déclenche pas de reload ; le canvas 100vw×100dvh s'étire simplement.

- Mobile : mode déclenché si `vw <= 820 && vh > vw` (téléphone/tablette portrait) : `cell 16×32`, `footer_px 112`, `cols = vw/10` (39 → fb 624×1344 pour 390×844), `log_rows = (target_h - 112)/32`. Bandeau dessiné en pixels (`mobile_footer`) : une ligne de 4 boutons `bw = (fb_w - 40)/4`, hauteur 68, y = `log_rows*32 + 30` — `[f] remettre / des logs`, `[m] musique / on-off`, `[p] pause / en cours-figé`, `[gh] / GitHub` ; pas de plein écran. Hitboxes en pixels, seuil de clic `top = log_rows*32 + 24` (mobile) ou `log_rows*16` (desktop). Sur mobile, la date est retirée des logs (`make_log_line`, largeur <= 48). JS : `mobile = innerWidth <= 820 && innerHeight > innerWidth` (sert à ignorer pointermove et le resize vertical).
- Message d'accueil (Noël 2027 remplacé) : `g_full` = « À mes amis, à ma famille, mes collègues et vous qui êtes sur cette page, je vous souhaite un bon réveillon et de bonnes fêtes de fin d'année ! » (142 car.), puis `g_a` 119, `g_mid` 95, `g_short` 78, `g_b` 61, `g_tiny` 31, choisis selon la largeur (web desktop). Web mobile : même message complet en marquee au-dessus des 4 boutons (`footer_px = 112`, boutons à `footer_y + 30`, `draw_text_window_px`). Terminal : mêmes paliers (142 / 119 / 95 / 78 / 53 / 31 ; le palier 53 « À mes amis, ma famille, mes collègues, bonnes fêtes ! » tient sur 128 colonnes).
- Audio séparé : `p_audio` synthétise toujours les craquements (gain 0.030 + 0.080·unit, tic grave 0.050, ~8.5/s) et ne joue les notes MIDI que si `music_on` (le curseur musique est figé quand elle est coupée). Côté JS, l'AudioContext tourne en continu dès qu'il est débloqué ; `m` ne coupe que la musique, jamais les craquements. `createScriptProcessor(AUDIO_FRAMES, 1, 1)`.
- Vérifier le wasm : test Node sur `p_state`, `p_burst_ms`, `p_take_git`, `p_hover`, RMS audio musique on (~0.14) vs off (~0.009, craquements seuls) ; Edge headless desktop 1600×900 + émulation mobile 390×844 (clics [f], [m], [p]) ; Firefox réel via CUA si besoin.

### Reconstruire le wasm

```powershell
cd C:\Users\elekt\Projets\cheminee\web\blood
blood check
blood build cheminee --target wasm32-unknown-unknown --emit cdylib -o cheminee.wasm
Copy-Item -Force cheminee.wasm ..\cheminee.wasm
```

(`blood build` sans nom de package échoue ; utiliser `blood build cheminee`. Les `provide { std.Unsafe }` ne sont acceptés que dans les fonctions `@export` pub ; le buffer image est alloué côté JS par `blood_alloc` et passé en `u32`.)

### Déploiement

- GitHub Pages en mode **GitHub Actions** : `.github/workflows/pages.yml` publie le dossier `web/` à chaque push sur `main` touchant `web/**` (ou `workflow_dispatch`). L'API Pages n'accepte que `/` ou `/docs` comme source de branche, d'où le workflow.
- Pages configuré avec `build_type=workflow`, `cname=cheminee.tostivint.bzh`, HTTPS non encore forcé (certificat à émettre après DNS).
- DNS attendu : CNAME `cheminee` → `atostivint.github.io`. Actuellement `*.tostivint.bzh` (wildcard A) pointe vers `92.167.225.150` (Yunohost), donc `cheminee.tostivint.bzh` tombe encore sur Yunohost et `atostivint.github.io/cheminee/` redirige vers ce domaine. Une fois le CNAME en place : attendre le certificat puis `gh api -X PUT repos/atostivint/cheminee/pages -F https_enforced=true`.
- Open Graph / Twitter : `web/og.png` (1200×630) + balises `og:image`, `og:title` etc. dans `web/index.html` ; URL absolues vers `https://cheminee.tostivint.bzh`.
- Vérification conseillée après modification du wasm : test Node sur les exports (`p_state`, `p_burst_ms`, `p_take_git`, `p_hover`) + Edge headless via CDP (clavier f/m/p, clic sur les boutons du bandeau, `window.open` pour `[gh]`).

## Exécutables autonomes (Windows, Linux, macOS, BSD)

- `launcher/main.go` (Go, module `launcher/`, CGO désactivé) : petit serveur HTTP local (127.0.0.1, port libre automatique) qui embarque `site/index.html` + `site/cheminee.wasm` via `//go:embed` et ouvre le navigateur par défaut (`rundll32 url.dll,FileProtocolHandler` sur Windows, `open` sur macOS/FreeBSD, `xdg-open` sur Linux/OpenBSD/NetBSD). Options : `--port N`, `--no-open`. La page reste 100 % Blood wasm ; le lanceur ne fait que servir les deux fichiers embarqués.
- La page web propose un bouton `[dl]` (desktop et mobile) qui ouvre un panneau dessiné par Blood (`dl_overlay`, 8 lignes + `[X] Fermer`, `p_take_dl` → index 1..8) ; le JS déclenche un téléchargement direct via un `<a download>` vers `https://github.com/atostivint/cheminee/releases/latest/download/<fichier>`. Échap ferme le panneau. Nouveaux exports : `p_take_dl` ; hover 6 = bouton dl, 7 = élément du panneau.
- SSH / sans affichage : le lanceur détecte `SSH_CONNECTION`/`SSH_CLIENT`/`SSH_TTY` ou l'absence de `DISPLAY`/`WAYLAND_DISPLAY` (hors Windows/macOS), n'essaie pas d'ouvrir de navigateur et affiche la commande `ssh -L <port>:127.0.0.1:<port> <user>@<hote>` à copier. En PowerShell local, il ouvre le navigateur par défaut et écrit l'adresse en ASCII (lisible dans tous les terminaux).
- Compilation : `powershell -NoProfile -ExecutionPolicy Bypass -File tools/build_executables.ps1` → `dist/` : `burning-logs-windows-amd64.exe`, `burning-logs-linux-amd64`, `burning-logs-linux-arm64`, `burning-logs-macos-amd64`, `burning-logs-macos-arm64`, `burning-logs-freebsd-amd64`, `burning-logs-openbsd-amd64`, `burning-logs-netbsd-amd64` (~7-8 Mo chacun, `-trimpath -ldflags "-s -w"`). `launcher/site/` et `dist/` sont ignorés par git ; les binaires se publient en GitHub Release (`gh release create ... dist/*`).
- Pourquoi Go pour le lanceur : Blood ne cross-compile pas depuis Windows vers BSD/macOS/Linux sans sysroots (testé : FreeBSD n'est pas une cible Blood, macOS/Linux échouent au link faute de crt/libc). Le cœur applicatif (logs, feu, bandeau, MIDI, craquements) reste le wasm Blood.

## Crédits musique

Voir `music/SOURCES.md` et `web/music/SOURCES.md` (MIDI de Noël domaine public / libres, synthétisés par Blood ; aucun fichier audio téléchargé).
