# ✦ cheminee — le flux de logs qui brûle

> **Un `tail -f` de logs d'erreur. Rien d'autre à l'écran (ou presque). Et pourtant, on dirait un feu de bois.**

`cheminee` affiche des **logs d'erreur réalistes, en anglais**, plein écran, avec juste un bandeau discret en bas : **horloge locale en direct**, **« Joyeux Noël et bon réveillon à vous »**, et les **commandes visibles** `[f]`, `[m]`, `[p]`, `[q]`. Pas de compteur, pas d'indicateur `STREAMING` / `FLARE-UP`.

## Comment les logs arrivent

- **Lignes simples** : une erreur isolée s'écrit **petit à petit**, caractère par caractère, puis laisse une pause de 0,2 à 1,5 s.
- **Blocs** : les exceptions et traces applicatives (**Java**, **Python**, **Go**, **Node**, **Rust**, PostgreSQL, deadlocks SQL, OOM Java…) sont poussées **d'un seul coup**, en bloc : la ligne d'exception et toutes les lignes `at …` / `File …` / `goroutine …` arrivent ensemble et font monter le flux de plusieurs lignes. Horodatage commun ou absent sur les frames, comme dans un vrai log.
- **Flux kernel** : page faults, OOM killer, segfaults, NFS/CIFS et **kernel panic** se **déroulent ligne par ligne, très vite** (~200–370 car/s, pauses de 25 à 70 ms), pas en bloc.
- Horodatages cohérents (ISO, syslog `Dec 25 …`, `[ 4572.917362]`, logfmt), ordre chronologique respecté.

## L'animation : comme un feu de bois

- **Le texte naît orange/rouge incandescent** (jaune doré pour les braises les plus vives), puis passe au rouge sombre, au brun, et finit **charbon presque noir** en haut de l'écran.
- La combustion combine le temps (~24 s) et la position verticale : le haut reste charbon même quand un bloc fait défiler plusieurs lignes d'un coup.
- **Double vacillement** par caractère (respiration lente + scintillement rapide), **braises persistantes** qui rougeoient plus longtemps, fond chaud du brun-braise au noir.
- **Corruption** : quelques caractères mutent en blocs ou symboles bruités (`█ ▓ ▒ ░ # % & @`) et de petites barres instables traversent les lignes les plus cuites.

![Aperçu](preview.png)

## Lancer

```powershell
cd C:\Users\elekt\Projets\cheminee
.\cheminee.exe
```

ou double-cliquer sur `jouer.cmd`, ou `blood run`.

| Touche | Effet |
|---|---|
| `q`, `Échap`, `Ctrl+C` | Quitter proprement (terminal, curseur et son restaurés) |
| `m` | Activer / couper la musique et les craquements (la touche s'illumine dans le bandeau) |
| `p` ou `Espace` | Pause |
| `f` | **Flambée** : on remet des logs dans le feu, c'est-à-dire plus de logs d'un coup ; la touche `[f]` s'illumine |

Une flambée se déclenche aussi toute seule toutes les ~24–32 s : les pauses se raccourcissent et le flux reçoit une avalanche de logs. Rien ne l'annonce à l'écran : il y a simplement plus de logs.

## Vidéo

`cheminee.mp4` : **30 s**, 1280×720, 24 i/s, H.264 + AAC (~18,8 Mo). Enregistrée depuis le vrai terminal (ConPTY) par `tools/record_video.py`, qui rend chaque trame ANSI en pixels et y mêle la bande-son synthétisée (MIDI + craquements). La vidéo montre le bandeau, l'horloge, le message de Noël et le bouton `[f]` qui s'illumine à chaque pression (à 5,5 s, 15,5 s et 24,5 s).

```powershell
python tools\record_video.py   # nécessite pywinpty, Pillow, fonttools, ffmpeg
```

## La musique : de vrais fichiers MIDI lus à l'exécution

`cheminee` **lit directement des fichiers Standard MIDI (`.mid`)** au démarrage — pas de table générée, pas de WAV téléchargé. `music/` contient six MIDI de Noël (domaine public / libres, crédités dans [`music/SOURCES.md`](music/SOURCES.md)) :

1. **Silent Night** — `01-silent-night.mid`
2. **Jingle Bells** — `02-jingle-bells.mid`
3. **Deck the Halls** — `03-deck-the-halls.mid`
4. **We Wish You a Merry Christmas** — `04-we-wish-you.mid`
5. **O Christmas Tree** — `05-o-christmas-tree.mid` (5 voix)
6. **Joy to the World** — `06-joy-to-the-world.mid` (4 voix)

`midi.blood` est un lecteur SMF écrit en Blood : `MThd` / `MTrk`, formats 0 et 1, division PPQN, running status, Note On/Off (vélocité 0 = Note Off), tempos (`FF 51`) et carte des tempos, titres de pistes (`FF 03`), sysex et contrôles ignorés, percussions (canal 10) ignorées ; ticks convertis en secondes. Sur un MIDI multi-pistes, la piste la plus aiguë devient la **mélodie** (boîte à musique), la plus grave la **basse**, les autres une **nappe** ; une piste unique est jouée en mélodie. Chaque note (début, durée, hauteur MIDI, vélocité, voix) est ensuite **émulée par `cheminee`** (sinusoïdes + harmoniques de clochette, basse douce, nappe, craquements de feu aléatoires). WAV 16 bits mono 22 050 Hz (~3 min 22, ~8,9 Mo) écrit dans `%TEMP%\cheminee-carols.wav` et bouclé via `PlaySoundA` (`winmm`).

```powershell
.\cheminee.exe --playlist                         # liste les MIDI chargés
.\cheminee.exe --midi "C:\chemin\mon_chant.mid"   # joue un seul fichier MIDI
.\cheminee.exe --music "C:\chemin\dossier_midi"  # charge tous les .mid/.midi du dossier
```

Les MIDI sont lus **au démarrage, pas compilés** : déposer un `.mid` dans `music/` suffit pour l'ajouter à la playlist (tri alphabétique), sans reconstruire `cheminee.exe`.

## Version web : Burning Logs (dans ce même dépôt)

La version web, titrée **Burning Logs**, est dans le dossier **`web/`** de ce projet, donc dans le même dépôt git : **toute la page est exécutée en Blood** (compilée en WebAssembly depuis `web/blood/` → `web/cheminee.wasm`) — même flux de logs, même feu de bois, horloge, message de Noël, commandes cliquables (dont `[f] remettre des logs dans le feu` et `[gh]` pour ouvrir le dépôt GitHub), et les six MIDI lus et synthétisés par Blood en temps réel. Le `web/index.html` ne contient qu'un canvas et un mince fil de chargement. Site 100 % statique, `web/CNAME` = `cheminee.tostivint.bzh`, prêt pour GitHub Pages (branche `main`, dossier `/web`). Voir [`web/README.md`](web/README.md) pour le DNS et le déploiement.

## Options

```text
--playlist         Affiche les chants MIDI chargés et quitte
--midi FICHIER     Joue un seul fichier MIDI (.mid / .midi)
--music DOSSIER    Dossier des fichiers MIDI à jouer (défaut : music)
--no-music         Coupe la musique et les craquements dès le départ
--frames N         Quitte après N images (30 i/s)
--warm S           Secondes de simulation avant la première image (défaut 4.2)
--seed N           Graine aléatoire (défaut 20261225)
--width / --height Taille de grille pour --out (défaut 120×36)
--out FICHIER      Écrit la dernière image ANSI et quitte, sans console
--wav-out FICHIER  Écrit la playlist MIDI synthétisée + craquements en WAV et quitte
-h, --help         Aide
```

## Ce qu'il y a dedans

- **Blood 0.0.19**, Windows uniquement (console Win32 + WinMM via FFI, aucune dépendance externe).
- **Logs d'erreur en anglais uniquement** : 34 modèles d'incidents réalistes (HTTP 502/504, panics Go, stack traces Java/Python/Node, page faults et OOM kernel, FATAL PostgreSQL, timeouts Redis/nginx, erreurs TLS, Rust panic, systemd, containerd, NFS, Kafka, DNS, certificats expirés, Kubernetes, deadlocks SQL, disque plein, etc.), en ASCII pur, sans texte français.
- **Trois modes de livraison** : ligne simple écrite au caractère près, bloc applicatif atomique, flux kernel ligne à ligne très rapide (`event_mode_for`, `Sim.begin_event`).
- **Bandeau** : horloge locale réelle (`std.time.local`), message « Joyeux Noël et bon réveillon à vous », commandes cliquables au clavier avec illumination à l'appui ; il s'adapte à la largeur du terminal (version complète, intermédiaire ou courte).
- **Combustion de bois** : `burn_progress` / `burn_cell` (orange doré → rouge → brun → charbon, double vacillement par cellule, braises persistantes, fond chaud).
- **Sortie** : quitter affiche un petit bilan en français : « N erreurs consumées. 0 corrigée. Les 0 corrections ont été appliquées avec succès. Il reste de la place pour une bûche. Joyeux Noël. »

## Développement

```powershell
blood check
blood test
blood lint
blood build
```

10 tests couvrent le formatage, l'encodage UTF-8, la lecture MIDI + synthèse WAV, les logs anglais réalistes (dont la présence d'un bloc multi-lignes), l'écriture progressive, la classification bloc/ligne/kernel, la combustion de bois, la flambée (« plus de logs »), le redimensionnement et les niveaux/fond.

```text
package.blood            manifeste Blood + symboles FFI + winmm
main.blood               FFI, console, flux de logs, combustion, bandeau, rendu, MIDI, boucle, tests
midi.blood               lecteur Standard MIDI File (SMF) en Blood pur
music/*.mid              six fichiers MIDI téléchargés (lus à l'exécution)
music/SOURCES.md         URLs, crédits et licences des six MIDI
cheminee.exe             binaire compilé
cheminee.mp4             vidéo 30 s (terminal réel + bande-son)
tools/record_video.py    capture ConPTY -> rendu pixels -> MP4
preview.png              capture (128×36, --out)
jouer.cmd                lanceur Windows
web/                     page web Blood (wasm), MIDI embarqués, CNAME cheminee.tostivint.bzh
```

Projet voisin : `C:\Users\elekt\Projets\crashworks` — le feu d'artifice à base de logs d'erreur, conservé complet et fonctionnel.
