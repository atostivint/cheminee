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

## Exécutables Blood (2026-12-26)

- Windows : `cheminee.exe` (Blood 0.0.19, Win32/WinMM) — terminal direct avec son.
- Linux ARM64 : source dans `linux/` (`package.blood` entry `cheminee_linux.main`, `main.blood`, `midi.blood`), portage POSIX du terminal : couche console `stty raw -echo` / `stty size` / lecture clavier non bloquante via libc (`Posix.system/read/fcntl`), sortie ANSI 24 bits (`encode_frame` réutilisé), moteur logs/combustion/MIDI repris du terminal Windows. Son Linux : génère `/tmp/cheminee-carols.wav` (build_playlist_wav), boucle en arrière-plan via le premier lecteur trouvé (`pw-play`, `paplay`, `aplay`, `ffplay`), toggle `m` via fichier `/tmp/cheminee-audio.on` + `pkill -f /tmp/cheminee-carols.wav`. Testé dans WSL : WAV 8 916 766 octets généré et `paplay` lancé en boucle (les libs Pulse du WSL n'étaient pas complètes pour écouter, mais la chaîne binary → WAV → lecteur est validée ; sur un desktop Linux avec paplay/pw-play le son sort). Le paquet `Ffi { symbols: ["system","read","fcntl"] }`.
- Compilation Linux (sur la session CUA `oracle-cua`, Ubuntu aarch64, Blood 0.0.23 installé dans `/var/lib/hermes-agent/.blood/bin`, clang/lld 18 installés par apt) :
  `export PATH=/var/lib/hermes-agent/.blood/bin:$PATH; cd /var/lib/hermes-agent/cheminee-linux && blood build --release -o cheminee-linux-arm64` (les sources locales `linux/` + `music/` y sont uploadées via CUA). Binaire ~607 Ko, testé sur Oracle : `--out` 1 frame OK, `--frames 3` live OK sans stderr.
- Linux x86_64 : compilé nativement dans WSL Ubuntu (Blood 0.0.23 installé via install.sh dans ~/.blood, clang/lld 18 extraits des .deb apt dans ~/llvmroot avec LD_LIBRARY_PATH, script /mnt/c/Users/elekt/AppData/Local/Temp/opencode/wsl_build2.sh) : `cd linux && blood build --release -o ../dist/burning-logs-linux-x64`. Testé dans WSL : `--out` 1 frame (125 Ko) et `--frames 3` OK sans stderr.
- macOS : désactivé (pas d'accès machine, pas de SDK). BSD : Blood ne les cible pas.
- Release GitHub **v1.1.1** (v1.1.0 supprimée : les MIDI n'étaient pas embarqués, donc pas de musique pour un exe lancé hors du dossier music/). `midi_data.blood` (6 MIDI en octets) est copié dans la racine et dans `linux/` ; `load_playlist` retombe sur `embedded_songs()` quand aucun fichier music/*.mid n'est trouvé. Testé exe Windows seul dans un dossier vide : `--wav-out` 8 916 766 octets ; Linux x64 et ARM64 idem : `burning-logs-windows-amd64.exe`, `burning-logs-linux-x64`, `burning-logs-linux-arm64`. Son Linux validé dans WSL avec `paplay` (WSLg `PULSE_SERVER=unix:/mnt/wslg/PulseServer`) : le binaire lance `paplay /tmp/cheminee-carols.wav` en boucle et l'arrête proprement ; sans paplay/pw-play/aplay/ffplay dans WSL, fallback PowerShell SoundPlayer (si interop activé) ; sinon installer `pulseaudio-utils`.

## Musique aléatoire à chaque relance (2026-12-26)

- Web wasm (`Page`) : `song_starts: Vec<f64>`, `song_cur: u64` ; `pick_any_song()` au démarrage, `pick_diff_song()` quand `music_on` repasse à vrai (touche/click m) et en fin de playlist (`a_time >= pl_total` dans `p_audio`), au lieu de repartir sur le chant 1/le même.
- Terminal Windows : `Audio { count, song_cur }`, `audio_prepare(cfg, start)` fait tourner le Vec de chants (`try_remove(0)` + `push`) avant `build_playlist_wav` ; tirage aléatoire au démarrage et à chaque relance via m (différent de `song_cur`).
- Linux : `AudioLinux { ready, count, song_cur }`, `audio_prepare_linux(cfg, start)` idem ; même tirage au démarrage et à la relance m.
- Release GitHub `v1.1.2` (v1.1.1 supprimée) ; wallpaper régénéré/réinstallé (`wallpaper/build.ps1`, `install.ps1`) avec le nouveau wasm.

## Démarrage sur un chant aléatoire (2026-12-26)

- Bug corrigé : côté terminaux, le tirage utilisait `sim.rng` seedé fixe (20261225) → toujours le même chant au lancement. Remplacé par `fresh_below(n)` (mélange de `std.sys.Clock.now()`) pour le chant de départ et les relances m, dans `main.blood` et `linux/main.blood`.
- Web : `pick_any_song()` au démarrage + `pick_diff_song()` aux relances/fin de playlist (déjà seed aléatoire via Date.now()^Math.random()) ; nouvel export sonde `p_song(h) -> u32` (song_cur). Vérifié Node : 8 seeds → départs 2,3,5,0,5,2,4,0 ; relances différentes à chaque fois.
- Release `v1.1.4` (v1.1.3 supprimée), binaires Windows / Linux x64 / Linux ARM64 reconstruits, wallpaper régénéré.

## Trilingue FR / EN / ES (2026-12-26)

- `lang` : 0 FR, 1 EN, 2 ES ; `l`/`L` ou bouton langue fait `(lang + 1) % 3` (web desktop `[en]`→`[es]`→`[fr]`, mobile `[en] English`→`[es] español`→`[fr] français`, terminal `[l] en`→`es`→`fr`).
- Espagnol : « A mis amigos, a mi familia, a mis colegas y a usted que está en esta página: ¡feliz Navidad, feliz Nochevieja y próspero Año Nuevo! », libellés `añadir logs al fuego`, `música`, `pausa`/`reanudar`, `salir`. Mêmes paliers de repli que FR/EN. Vérifié Edge desktop (2×l) et mobile (2 clics langue).
- Release `v1.1.3` (v1.1.2 supprimée) : Windows, Linux x64, Linux ARM64 reconstruits ; wallpaper régénéré.

## Bilingue FR / EN (2026-12-26)

- État `lang: u8` (0 = français, 1 = anglais) dans `Page` (web) et `Sim` (terminal Windows + port Linux). Bascule : touche `l`/`L` partout, clic sur le bouton `[en]`/`[fr]` du bandeau desktop, ou 4e bouton mobile `[en] English` / `[fr] français` (le bandeau mobile a 5 boutons : f, m, p, langue, gh). Hover id 8 = bouton langue.
- Textes traduits : message personnel (6 paliers FR / 6 paliers EN), libellés des commandes (`add logs to the fire`, `music`, `pause`/`resume`, `quit`), marquee mobile. Les logs restent des logs d'erreur anglais. Export wasm inchangé (p_key 108 = 'l').
- Terminal : `l` bascule le bandeau ; Linux ARM64 et Windows reconstruits.

## Crédits musique

Voir `music/SOURCES.md` et `web/music/SOURCES.md` (MIDI de Noël domaine public / libres, synthétisés par Blood ; aucun fichier audio téléchargé).

## Wallpaper Engine (2026-12-26)

- Dossier `wallpaper/` : wallpaper de type web pour Wallpaper Engine (Steam, Windows). `project.json` (`type: web`, propriétés `lang` fr/en et `music` bool), `adapter.js` (chargé avant le script principal : pont `wallpaperPropertyListener` → touches wasm 108/109 pour `lang`/`music`, plafonne `requestAnimationFrame` selon `fps` (défaut 15), fixe `window.__chemineeQuality` = min(1, cap/innerWidth) avec `quality` eco=1280 / equilibre=1920 (défaut) / native=0 ; redemande l'AudioContext via un `pointerdown` synthétique toutes les 500 ms puis s'arrête dès que `audioState()==='running'`), `build.ps1` (génère `wallpaper/burning-logs/` depuis `web/` : index.html + `<script src="adapter.js">`, wasm, music, preview.jpg via ffmpeg ou preview.png sinon), `install.ps1` (détecte Wallpaper Engine via registre Steam + libraryfolders.vdf, copie dans `projects/myprojects/burning-logs`, option `-WallpaperEnginePath`).
- Installé chez elekt : `C:\Program Files (x86)\Steam\steamapps\common\wallpaper_engine\projects\myprojects\burning-logs`. Instructions publiques : `wallpaper/README.md` (section aussi dans README.md et web/README.md). Pas encore publié sur le Steam Workshop.
- Après modif de `web/` ou de l'adaptateur : `wallpaper\build.ps1` puis `wallpaper\install.ps1`.

