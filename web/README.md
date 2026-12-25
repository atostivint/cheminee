# Burning Logs — le feu de logs, entièrement exécuté en Blood

> Un `tail -f` de logs d'erreur en anglais qui s'écrivent petit à petit, rougissent comme des braises et deviennent du charbon. Avec une horloge, un message de Noël, des commandes cliquables et six chants de Noël MIDI synthétisés.

**Toute la page est exécutée en Blood** : le module `cheminee.wasm` (compilé depuis `blood/`) fait tourner le générateur de logs, la combustion, le rendu pixel par pixel, l'horloge, le bandeau, les clics, le clavier et la synthèse audio. Le JavaScript de `index.html` n'est qu'un fil de quelques dizaines de lignes : charger le wasm, recopier l'image et le son, transmettre les événements. Aucune autre bibliothèque, aucun framework, aucun build Node.

Site **100 % statique**, prêt pour GitHub Pages sur **cheminee.tostivint.bzh**. Dépôt : **https://github.com/atostivint/cheminee**.

![Aperçu](preview.png)

## Lancer en local

Le wasm doit être servi en HTTP (pas en `file://`) :

```powershell
cd C:\Users\elekt\Projets\cheminee\web
python -m http.server 8765
# ouvrir http://localhost:8765
```

## Ce que fait le site

- **Flux de logs plein écran** (canvas 1024×576 logique, 128×36 cellules) : lignes simples écrites au caractère près, **blocs** Java/Python/Go/Node/Postgres livrés d'un coup, **flux kernel** (page fault, OOM, kernel panic) déroulés ligne par ligne très vite.
- **Feu de bois** : naissance jaune/orange incandescent, double vacillement par caractère, braises persistantes, refroidissement vers le charbon presque noir en montant, fond chaud, corruption légère et barres instables.
- **Bandeau** (dessiné par Blood en bas de l'écran) : horloge locale en direct, « Joyeux Noël et bon réveillon à vous », et commandes :
  - \`[gh]\` ou clic sur le bouton **gh** : ouvre le dépôt GitHub (\`https://github.com/atostivint/cheminee\`) dans un nouvel onglet — uniquement sur la version web ;
  - `f` ou clic sur **remettre des logs dans le feu** : flambée = plus de logs (les pauses se raccourcissent, le flux reçoit une avalanche de lignes) ; un clic n'importe où dans le feu déclenche aussi une flambée ;
  - `m` ou clic sur **musique** : active/coupe la bande-son (le son ne démarre qu'après un clic ou un appui sur `m`, règle d'autoplay oblige) ; l'état `on` / `off` s'affiche dans le bandeau ;
  - `p` / Espace ou clic sur **pause** : fige le feu (le libellé devient `reprendre`) ;
  - clic sur l'icône **plein écran** `[⛶]` en bout de bandeau.
- **Musique** : les six fichiers `.mid` de `music/` sont embarqués dans le module Blood (`blood/midi_data.blood`) et lus par le parseur SMF écrit en Blood (`blood/midi.blood`, mêmes règles que la version terminal : tempos, running status, multi-pistes → mélodie/basse/nappe, percussions ignorées). Blood synthétise ensuite chaque note en temps réel (boîte à musique, clochette, basse, nappe) avec les craquements de cheminée, et le fil JavaScript recopie les échantillons dans la sortie audio du navigateur.
- **Police** : bitmap 8×8 `font8x8` de Daniel Hepper / Marcel Sondaar (domaine public), embarquée dans `blood/font_data.blood` (ASCII + latin étendu pour les accents, blocs pour la corruption).

## Déployer sur GitHub Pages + cheminee.tostivint.bzh

1. Créer un dépôt vide sur GitHub, par exemple `cheminee` (compte `<user>`).
2. Le dépôt git local est à la racine du projet (`C:\Users\elekt\Projets\cheminee`) : il contient le terminal **et** le dossier `web/`. Depuis la racine :

   ```powershell
   cd C:\Users\elekt\Projets\cheminee
   git remote add origin https://github.com/<user>/cheminee.git
   git push -u origin main
   ```

3. Sur GitHub : **Settings → Pages → Build and deployment → Source : Deploy from a branch → Branch : `main` / dossier `/web` → Save**. Le fichier `web/.nojekyll` évite le traitement Jekyll et `web/CNAME` contient déjà `cheminee.tostivint.bzh`.
4. Chez le registrar de `tostivint.bzh`, configurer le DNS :

   | Type | Nom | Valeur |
   |---|---|---|
   | CNAME | `cheminee` | `<user>.github.io` |
   | CNAME | `www.cheminee` | `<user>.github.io` |

   (La zone `tostivint.bzh` reste chez le registrar ; seul le sous-domaine `cheminee` pointe vers GitHub Pages.)

5. Attendre la propagation DNS puis cocher **Enforce HTTPS** dans Settings → Pages. Le site sera en ligne sur https://cheminee.tostivint.bzh.

> Le dépôt local unique (terminal + web) et le CNAME sont prêts, mais le push GitHub et l'enregistrement DNS restent à faire (aucun identifiant GitHub n'est configuré ici).

## Reconstruire le module Blood

Le wasm versionné à la racine est produit depuis `blood/` (Blood 0.0.19, cible `wasm32-unknown-unknown`) :

```powershell
cd C:\Users\elekt\Projets\cheminee\web\blood
blood check
blood build cheminee --target wasm32-unknown-unknown --emit cdylib -o cheminee.wasm
Copy-Item -Force cheminee.wasm ..\cheminee.wasm
```

## Fichiers

```text
index.html              page minimale : un canvas + le fil de chargement (wasm, image, son, événements)
cheminee.wasm           page entière compilée depuis Blood (logs, feu, bandeau, clics, audio)
CNAME                   cheminee.tostivint.bzh
.nojekyll               pour GitHub Pages
preview.png             capture du site
og.png                  image d'aperçu Open Graph / Twitter (1200×630) pour les partages
music/*.mid             six MIDI de Noël (copies lisibles ; aussi embarqués dans blood/midi_data.blood)
music/SOURCES.md        URLs, crédits, licences
blood/package.blood     manifeste Blood (cible wasm32-unknown-unknown, exports p_*)
blood/main.blood        générateur de logs, combustion, horloge, bandeau, rendu RVBA, clics, clavier, synthèse audio
blood/midi.blood        lecteur Standard MIDI File en Blood pur
blood/midi_data.blood   les six fichiers MIDI embarqués en octets
blood/font_data.blood   police bitmap 8×8 (ASCII + latin étendu + blocs)
blood/cheminee.wasm     copie de build
```

## Exports WebAssembly

`p_init(seed, an, mois, jour, secondes_du_jour) -> handle`, `p_clock`, `p_frame(handle, ptr_image, dt_us)`, `p_key(handle, code)`, `p_click(handle, x, y)`, `p_music_on`, `p_audio(handle, ptr_echantillons, frames)`, `p_audio_reset`, `p_take_fs`, plus quelques sondes de test (`p_state`, `p_scroll`, `p_lines`, `p_burst_ms`, `p_flash`, `p_time_ms`, `p_events`, `p_total_ms`).

## Crédits musique

Voir [`music/SOURCES.md`](music/SOURCES.md). Aucun fichier audio n'est téléchargé : uniquement des fichiers MIDI symboliques (domaine public / libres) synthétisés par Blood.
