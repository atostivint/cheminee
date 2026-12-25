# Sources musicales (fichiers MIDI)

Cette fois, `cheminee` **lit directement des fichiers MIDI** (`.mid`) à l'exécution : aucun code de notes n'est généré à l'avance, aucun WAV ni MP3 n'est téléchargé.

Les six fichiers de `music/` sont des **Standard MIDI Files** générés par abcnotation.com (abc2midi) à partir des transcriptions ABC de la collection John Chambers / abcnotation.com :

| # | Fichier MIDI | Chant | Page source (ABC) | Crédit / licence |
|---|---|---|---|---|
| 1 | `music/01-silent-night.mid` | Silent Night (*Jouluyö, juhlayö* / *Stille Nacht*) | [Silent Night [C]](https://abcnotation.com/tunePage?a=trillian.mit.edu/~jc/music/abc/session/Xmas/Silent_Night/Silent_Night_Finland_C/0000) | Melody: Franz Gruber (1818), domaine public. Transcription ABC : John Chambers, 2009. MIDI : [jouluyo-juhlayo.mid](https://abcnotation.com/getResource/resources/media/jouluyo-juhlayo.mid?a=trillian.mit.edu/~jc/music/abc/session/Xmas/Silent_Night/Silent_Night_Finland_C/0000). |
| 2 | `music/02-jingle-bells.mid` | Jingle Bells | [Jingle Bells [G]](https://abcnotation.com/tunePage?a=trillian.mit.edu/~jc/music/abc/program/JingleBells/0002) | James Lord Pierpont, 1857, domaine public. ABC : John Chambers. MIDI : [jingle-bells-g.mid](https://abcnotation.com/getResource/resources/media/jingle-bells-g.mid?a=trillian.mit.edu/~jc/music/abc/program/JingleBells/0002). |
| 3 | `music/03-deck-the-halls.mid` | Deck the Halls | [Deck the Hall, The Everyday Song Book (1927)](https://abcnotation.com/tunePage?a=trillian.mit.edu/~jc/music/abc/book/EverydaySongBook/105_Deck_the_Hall/0000) | Air gallois traditionnel, domaine public. ABC : John Chambers, 2017. MIDI : [deck-the-hall.mid](https://abcnotation.com/getResource/resources/media/deck-the-hall.mid?a=trillian.mit.edu/~jc/music/abc/book/EverydaySongBook/105_Deck_the_Hall/0000). |
| 4 | `music/04-we-wish-you.mid` | We Wish You a Merry Christmas | [We Wish You A Merry Christmas [G]](https://abcnotation.com/tunePage?a=trillian.mit.edu/~jc/music/abc/England/xmas/WeWishYouAMerryChristmas_G/0000) | Traditionnel anglais, domaine public. ABC : Ted Neil (abcusers, 2002). MIDI : [we-wish-you-a-merry-christmas.mid](https://abcnotation.com/getResource/resources/media/we-wish-you-a-merry-christmas.mid?a=trillian.mit.edu/~jc/music/abc/England/xmas/WeWishYouAMerryChristmas_G/0000). |
| 5 | `music/05-o-christmas-tree.mid` | O Christmas Tree (*O Tannenbaum*) | [O Christmas Tree](https://abcnotation.com/tunePage?a=trillian.mit.edu/~jc/music/abc/mirror/www.stephenmerrony.co.uk/O_Christmas_Tree/0000) | « German Folk Song — Public Domain ». MIDI multi-pistes (5 voix) : [o-christmas-tree.mid](https://abcnotation.com/getResource/resources/media/o-christmas-tree.mid?a=trillian.mit.edu/~jc/music/abc/mirror/www.stephenmerrony.co.uk/O_Christmas_Tree/0000). |
| 6 | `music/06-joy-to-the-world.mid` | Joy to the World (*Antioch*) | [Antioch](https://abcnotation.com/tunePage?a=trillian.mit.edu/~jc/music/abc/mirror/www.stephenmerrony.co.uk/Antioch_1/0000) | Arrangement d'après G. F. Handel ; « Copyright © 2006 by Douglas D. Anderson ; Released To The Public Domain ». MIDI multi-pistes (4 voix) : [antioch.mid](https://abcnotation.com/getResource/resources/media/antioch.mid?a=trillian.mit.edu/~jc/music/abc/mirror/www.stephenmerrony.co.uk/Antioch_1/0000). |

## Ce que fait le lecteur MIDI de `cheminee` (`midi.blood`)

- Lit les chunks `MThd` / `MTrk`, formats 0 et 1, division PPQN (refuse le SMPTE), running status, messages Note On / Note Off (vélocité 0 = Note Off), et ignore les messages de contrôle, programme, pitch bend, sysex et percussions (canal 10).
- Lit les métas **Set Tempo** (`FF 51`) avec leur carte de tempos et **Track Name** (`FF 03`), et convertit les ticks en secondes.
- Trie les notes par pistes/canaux : sur un fichier multi-pistes, la piste de moyenne la plus aiguë devient la **mélodie** (boîte à musique), la plus grave devient la **basse**, les autres deviennent la **nappe** ; un fichier à une seule piste est joué tel quel en mélodie.
- Synthétise ensuite chaque `NoteEvent` (début, durée, hauteur MIDI, vélocité, voix) dans `build_playlist_wav` de `main.blood`, avec les craquements de feu par-dessus, et écrit le WAV dans `%TEMP%\cheminee-carols.wav` pour `PlaySoundA`.

## Utiliser ses propres MIDI

```powershell
.\cheminee.exe --playlist                 # liste les .mid chargés depuis music/
.\cheminee.exe --midi "C:\chemin\mon_chant.mid"   # joue un seul fichier MIDI
.\cheminee.exe --music "C:\chemin\dossier_midi"  # charge tous les .mid/.midi du dossier
```

Les fichiers sont lus **au démarrage**, pas compilés dans l'exécutable : déposer un `.mid` dans `music/` suffit pour l'ajouter à la playlist (tri alphabétique), sans reconstruire `cheminee.exe`.
