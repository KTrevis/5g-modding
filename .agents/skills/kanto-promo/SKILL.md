---
name: kanto-promo
description: Créer, remonter ou vérifier un trailer, une miniature, un teaser ou un YouTube Short de Pokémon Kanto 5G avec les captures Eidos, Remotion et la carte Discord. Inclut la programmation sur Nikev si elle est demandée. Pour une simple preuve de mission, suivre AGENTS.md.
---

# Pokémon Kanto 5G — montage promotionnel

Répondre en français. Écrire les accroches, titres et légendes vidéo en anglais par défaut. Si la demande porte sur le scénario, proposer les plans et attendre le feu vert avant de produire. Une demande de montage seule se termine par un fichier local. Pour une demande de publication, lire aussi [YouTube Studio](references/youtube.md).

## Retrouver le projet

Partir de la racine du dépôt. Le projet existant est [kanto-promo](../../../kanto-promo/README.md). Lire sa chronologie et les sources concernées avant de changer les points de coupe. Conserver les masters validés.

- Utiliser Node compatible avec `kanto-promo/package.json`, npm, FFmpeg et ffprobe. Installer avec `npm ci --prefix kanto-promo` si nécessaire.
- Les médias de jeu fournis restent locaux. Vérifier `kanto-promo/public/local/`. Si des fichiers manquent, restaurer les fichiers absents depuis la sauvegarde locale avec les commandes ci-dessous. Sur un autre worktree, chercher la sauvegarde dans le checkout d’origine. Ni Git ni npm ne livrent ces médias.
- Les Shorts historiques utilisent le mix du master local `kanto-promo/out/Kanto-5G-v13.mp4`. À défaut, rendre le trailer depuis les sources correspondantes ou fournir un autre mix local autorisé et ajuster son point d’entrée. Ne pas récupérer de musique en ligne. Signaler précisément les sources manquantes.

```sh
mkdir -p kanto-promo/public/local
rsync -a --ignore-existing build-atlas/promo/media/ kanto-promo/public/local/
```

## Filmer et monter

- Montrer une action concrète du mod. Distinguer une nouveauté Kanto d’une fonction du moteur Eidos. Pour la nostalgie, associer un lieu reconnaissable à une nouveauté visible.
- Suivre les consignes Eidos du dépôt. Capturer en session masquée avec `./play-test --window --layout one` ou une session contrôlée `./eidosctl start` masquée en écran unique. Thème Plasma pour les interfaces, personnage natif de Black. Privilégier les prises haute définition à vitesse normale. Pour le Conseil 4, suivre le recadrage documenté dans le README.
- Faire courir le personnage vers la droite avec B + Droite. Garder la caméra sur lui. Couper en pleine foulée à la même phase, sans transition. Un cycle vaut 16 images à 60 i/s ou 8 à 30 i/s. Afficher le nom de zone dans un coin. Contrôler tout le trajet pour éviter murs, PNJ, bâtiments et bords de carte.
- Employer les glyphes de Black, les pixels nets, le bleu nuit, le cyan et l’or du montage existant. Préserver les indices de texte. Ajouter les nouveaux libellés en fin de liste. Vérifier les apostrophes, les tirets et la casse du lien Discord.
- Garder le son des prises muet si le mix contient déjà les bruitages. Écouter les raccords et le fondu final. Pour les choix détaillés, lire [Montage et nouveaux épisodes](references/montage.md).

Pour les vidéos horizontales, réutiliser [la fin du trailer V13](../../../kanto-promo/public/Kanto5G-Outro.mp4) en plein écran. Ce fichier muet de 6 s à 60 i/s contient le carton Discord original et « 2027 ». Conserver le cadrage et la taille du QR code. Continuer le mix du montage sous le carton.

## Rendre sans écraser un export

Depuis la racine, choisir la commande utile. Chaque appel crée un dossier unique sous `kanto-promo/out/previews/`. Le script n’ouvre pas YouTube.

```sh
node .agents/skills/kanto-promo/scripts/render.mjs TrailerThumbnail
node .agents/skills/kanto-promo/scripts/render.mjs DiscordCard
node .agents/skills/kanto-promo/scripts/render.mjs ShortShiny
node .agents/skills/kanto-promo/scripts/render.mjs Kanto5G
```

Pour la miniature du trailer, conserver « KANTO REMADE IN GEN 5 » et le face-à-face de Chen avec la dresseuse à Bourg Palette. TrailerThumbnail produit un PNG 1920 × 1080. Si nécessaire, copier `maps/plans/prof-oak.png` dans `kanto-promo/public/local/` et régénérer les textes t59 et t60 avec `assets.py`. Vérifier le cadrage à 320 × 180.

Compositions verticales disponibles : `ShortRun`, `ShortShiny`, `ShortStarter`, `ShortGyms`, `ShortArcade`, `ShortLeague`. Livrer le fichier **-Discord.mp4**. Le fichier sans suffixe contient seulement le montage de base. La version publique historique de Run n’avait pas la carte. Ne pas la remplacer sans demande.

## Vérifier et livrer

- Après modification de code, exécuter `npm run lint --prefix kanto-promo`. Contrôler les dimensions, la cadence, les pistes et la durée avec ffprobe. Décoder le fichier complet avec `ffmpeg -v error -xerror -i "$video" -f null -`.
- Regarder le début, les coupes, les textes et la fin à taille mobile. Inspecter le son et les animations. Le script contrôle automatiquement la durée des deux pistes du Short, le nombre d’images et la destination QR à trois instants, dont un à 360 px de large. Ce test ne vérifie pas la validité de l’invitation sur Discord.
- Lier les fichiers finaux, donner les durées, préciser les éventuelles prises accélérées, sauvegardes préparées et limites des contrôles. Distinguer les rendus locaux, brouillons, programmations et publications.
