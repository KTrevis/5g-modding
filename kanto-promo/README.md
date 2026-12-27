# Pokémon Kanto 5G · production vidéo

Lire la [charte du skill](../.agents/skills/kanto-promo/SKILL.md) et les [exemples de montage](../.agents/skills/kanto-promo/references/montage.md). Toutes les commandes de cette page partent de **kanto-promo/**.

## Installation et médias

Utiliser Node compatible avec [package.json](package.json), npm, FFmpeg et ffprobe. Exécuter `npm ci` sur un nouveau checkout, puis `npm run lint`. Pour prévisualiser les compositions, utiliser `npm run dev`.

Git contient le projet Remotion et [la fin horizontale](public/Kanto5G-Outro.mp4). Les captures de jeu, les PNG de la police, les pistes, les masters et les journaux de campagne restent locaux. Un clone seul permet de réutiliser la fin 16:9. Il ne contient pas les rushes nécessaires aux compositions historiques.

1. Inspecter `public/local/`, `out/`, `out/previews/` et `../build-atlas/promo/media/`. Lister les autres checkouts avec `git worktree list`. Chercher les mêmes chemins dans chacun, y compris les fichiers ignorés. Vérifier les cibles des liens symboliques avant toute copie.
2. Pour la Tour, chercher `kanto-promo/out/previews/tour-v4/` pour les prises, `tour-v5/` pour le mix synchronisé et `tour-v6/Kanto-5G-Trainer-Tower-60fps.mp4` pour la référence. Vérifier la durée et les pistes avec ffprobe. Ces dossiers peuvent exister dans un seul worktree. Pour la série initiale, le mix vient de `out/Kanto-5G-v13.mp4`.
3. Récupérer uniquement les fichiers utiles. Pour restaurer le cache depuis une sauvegarde locale identifiée, ajuster la source si elle vient d’un autre checkout.

```sh
mkdir -p public/local
rsync -a --ignore-existing ../build-atlas/promo/media/ public/local/
```

Si une prise manque, refaire la capture en suivant [AGENTS.md](../AGENTS.md) ou utiliser un autre extrait approuvé. Si seul un master existe, signaler ses textes déjà incrustés et les limites de recadrage. Si le mix manque, utiliser un mix local autorisé ou livrer une prévisualisation explicitement muette. Indiquer les sources manquantes. Ne pas télécharger de musique ni écraser un master.

Les plans de coupe ponctuels restent avec la production locale. Dans le worktree du nettoyage, les copies antérieures sont dans `out/archives/da40daf24/`. Le commit `da40daf24` permet aussi de consulter les anciens scripts avec Git. Il ne contient pas les prises.

## Outils partagés

- [footage.py](footage.py) convertit une plage de BMP Eidos à 60 Hz en MP4 muet. Le dossier contient les fichiers `eidos_boot_frameN_window.bmp`. Début inclus, fin exclue. Choisir une sortie neuve. Exemple pour deux secondes à la résolution de capture :

```sh
python3 footage.py "$captures" public/local/prise.mp4 900 1020
```

Le défaut garde chaque image. Les options historiques `--step 2` et `--step 3` donnent 30 et 20 i/s. `--field` applique le recadrage de terrain V13 à 90 % puis redimensionne à 1536 × 864. Contrôler le HUD avant de l’utiliser.

- [ds_font.py](ds_font.py) utilise Pillow et la police extraite de Black par Eidos dans `~/Library/Application Support/eidos/extract/data/a/0/2/3`. Exemple indépendant du mix et des sprites :

```sh
python3 ds_font.py "Eight floors. One clock." public/local/tower-caption.png
```

- [assets.py](assets.py) génère les textes tN et les planches animées Better Shinies. [leaders.py](leaders.py) extrait VS, poses, sprites et badges depuis le mod et le [catalogue local HGSS](../scenario/sprites/hgss/README.md). Pour la miniature, copier si absent [le sprite de Chen](../maps/plans/prof-oak.png) dans `public/local/`. Le visuel VS du joueur vient de `ffmpeg -n -ss 3.5 -i public/local/brock.mp4 -frames:v 1 public/local/introFrame.png`.
- [shorts.py](shorts.py) prépare les libellés sN et les WAV des six compositions verticales historiques. [shorts-v13.json](shorts-v13.json) associe leur nom au début et à la durée dans V13, en secondes. Les générateurs de série réécrivent leurs dérivés. Pour un épisode isolé, privilégier les commandes ciblées.
- [sounds.py](sounds.py) lit les effets locaux de Black. [music.py](music.py) réutilise une archive HeartGold fournie localement avec NCSF123. Utiliser les WAV existants en priorité. Pour les régénérer, passer le SDAT local en argument ou le ZIP local avec ndspy installé. Le lecteur attendu est `../build-atlas/promo/ncsftool/NCSF123/bin/Release/net10.0/NCSF123.dll` ([NCSF](https://github.com/CyberBotX/NCSF), révision d80eccf5b552ff37994355b4ebc24bbdc73b717f, cible net10.0).
- [discord_qr.py](discord_qr.py) génère le QR vertical via OpenCV. Garder l’invitation [discord.gg/JbwcPaezHH](https://discord.gg/JbwcPaezHH) cohérente avec les textes et les tests.

## Rendus locaux

Le [script du skill](../.agents/skills/kanto-promo/scripts/render.mjs) écrit dans un nouveau dossier sous `out/previews/`. Choisir le rendu voulu. Aucun de ces appels ne publie.

```sh
node ../.agents/skills/kanto-promo/scripts/render.mjs Kanto5G
node ../.agents/skills/kanto-promo/scripts/render.mjs TrailerThumbnail
node ../.agents/skills/kanto-promo/scripts/render.mjs DiscordCard
node ../.agents/skills/kanto-promo/scripts/render.mjs ShortShiny
```

Les autres compositions historiques sont ShortRun, ShortStarter, ShortGyms, ShortArcade et ShortLeague. La version publique initiale de Run n’avait pas de carte. Le rendu du skill fournit la base et la version avec Discord.

### Ajouter la carte à un MP4 vertical

Pour un épisode monté hors Remotion, préparer un MP4 1080 × 1920 à 30 ou 60 i/s et un mix continu couvrant aussi les quatre secondes finales. Adapter les deux chemins. La fonction conserve la cadence, remplace le son par le mix et teste le QR sur le MP4 final.

```sh
mkdir -p out/previews
d=$(mktemp -d out/previews/short-XXXXXX)
npx remotion still DiscordCard "$d/card.png" --frame=0
node --input-type=module - "$d" <<'JS'
import {appendCard} from './discord-shorts.mjs';
const dir = process.argv[2];
appendCard({name: 'Preview', video: 'out/base.mp4', mix: 'out/mix.wav', start: 0,
  card: dir + '/card.png', file: dir + '/final.mp4'});
JS
```

### Carte IA, sur demande seulement

`node ai-card.mjs montage.mp4` écrit `montage-AI.mp4` avec 4 s de carte « AI-Assisted » à la toute fin, en 16:9 ou 9:16. Ne pas l’ajouter sans demande explicite. [ai_card.py](ai_card.py) (Pillow et police locale de Black) régénère les deux images suivies dans `public/`.

### Diffusion

Voir le skill [youtube-upload](../.agents/skills/youtube-upload/SKILL.md). `node youtube.mjs list` affiche la chaîne et `node youtube.mjs upload manifeste.json` envoie ou programme une vidéo ou un Short. Les autres outils Playwright et le planning gardent les paramètres de la campagne initiale. La commande directe `node discord-shorts.mjs` réécrit ses cinq exports locaux. Pour une nouvelle campagne, définir un nouveau manifeste et contrôler les dates avant tout envoi.
