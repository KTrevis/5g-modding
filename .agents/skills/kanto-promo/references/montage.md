# Choisir le montage selon les images

Les exemples décrivent des décisions validées pour ces vidéos. Adapter les durées, les textes et le cadrage au nouveau sujet. Les chemins ci-dessous partent de `kanto-promo/`.

## Trois exemples

**Trailer V13, 113 s.** De 27,2 à 40 s, la dresseuse court vers la droite avec B + Droite. Le badge de zone change à chaque coupe. Aligner les appuis sur le cycle de 16 images à 60 i/s, soit 8 à 30 i/s. À 42 s, les huit champions se succèdent avec bandeau VS, portrait, sprite et badge. À 55 s, comparer les shinies sur la même pose sans annoncer de total. Les quatre salles du Conseil 4 se dévoilent à partir de 86 s. Sulfura reste visible avant le logo à 107 s. Le passage du son rétro au mix HGSS sert la nostalgie de ce trailer.

Sur V13, les combats et rencontres utilisent des sauvegardes préparées. Pour le casino, le 777 et l’échange à 9 999 jetons viennent de deux sessions distinctes. Ne pas présenter ces prises comme un parcours continu.

**Tour Dresseurs V6, 72 s, horizontale.** Deux extraits d’action de 2 s avant « Eight floors. One clock. ». Laisser le tableau des records lisible, puis alterner les défis avec le repère d’étage. Montrer l’arrêt du chrono sur le toit, le prix puis le bonus. Le bandeau d’étage suit la zone réelle. Le jeu compte les étages terminés, ce qui diffère du numéro d’étage. Garder le temps natif de l’image courante. Si le chrono est trop petit, isoler sa région et l’agrandir sans lissage au-dessus du gameplay. Ne pas reprendre des coordonnées fixes pour une autre résolution. Les 6 dernières secondes utilisent la fin commune.

**Short Shiny, 14 s.** Ouvrir avec « Which shiny wins? ». Superposer verticalement les versions d’origine et du mod avec leurs libellés, poses synchronisées. Cinq comparaisons de 2 s, puis 4 s de Discord. Pour un autre sujet, une seule démonstration complète peut suffire.

## Construire une nouvelle vidéo

- Capturer la scène depuis son déclencheur jusqu’au résultat. Garder un peu de marge avant et après. Pour un détail important, recadrer le plan de jeu et conserver le HUD utile de la même image. Si une interface large ne tient pas en vertical, la présenter sur toute la largeur, avec texte dans les marges. Éviter le zoom sur une source déjà agrandie.
- Pour les extraits Eidos à 60 Hz, garder le pas de 1. Le Conseil 4 de V13 utilise une ancienne prise à 2560 × 1440, recadrée à 2112 × 1188 en (224, 88), avec une image sur deux. C’est une adaptation de cette prise. Doubler les images d’un clip à 30 i/s ne restaure pas le mouvement.
- Dans `src/Composition.tsx`, Shot exprime les durées et décalages en secondes. Dans `src/Shorts.tsx`, Video prend start et frames en images et offset en secondes. Une Sequence Remotion compte en images de la composition. Contrôler que la prise couvre au moins le décalage plus la durée multipliée par la vitesse.
- Pour un titre isolé, utiliser `ds_font.py` et Label. Conserver les indices tN et sN existants. Vérifier apostrophes, tirets, accents et casse. La miniature de référence associe « KANTO REMADE IN GEN 5 » au face-à-face de Chen et de la dresseuse à Bourg Palette. Tester à 320 × 180.
- Horizontal à 60 i/s, réserver 240 images à la fin muette suivie dans Git. Dans une Sequence, utiliser `<OffthreadVideo muted src={staticFile("Kanto5G-Outro.mp4")} />`. Le trailer V13 possède déjà sa propre fin animée. Éviter de la doubler.
- En vertical, utiliser un montage de base **sans** carte. Pour une nouvelle composition enregistrée sous un ID comme ShortSafari, fournir au script le mix local et son point d’entrée en secondes. Exemple après création de la composition :

```sh
node ../.agents/skills/kanto-promo/scripts/render.mjs ShortSafari ./out/safari-mix.wav 0
```

Le script remplace la piste de base par cet extrait continu, bruitages compris. Prévoir la durée du montage **plus 4 s** et vérifier le fondu de 0,7 s. Pour un MP4 déjà monté, voir [la commande sans composition](../../../../kanto-promo/README.md#ajouter-la-carte-à-un-mp4-vertical). Si le lien change, synchroniser t58, le QR, le test jsQR, les descriptions et la fin horizontale préencodée.

## Contrôle final

```sh
ffprobe -v error -show_entries stream=codec_name,width,height,avg_frame_rate,nb_frames,duration -of json "$video"
ffmpeg -v error -xerror -i "$video" -f null -
```

- Vérifier les pistes, la durée et les coupes, puis visionner à vitesse normale. Sur une course ou un éclair, avancer aussi image par image pour détecter les répétitions ou sauts. Vérifier les raccords audio, les pics et la fin. Une vidéo muette est attendue pour l’outro seule.
- Lire les textes en petit. Pour les Shorts, appendCard contrôle la cadence, le nombre d’images, la durée des pistes et la destination QR à trois instants, dont un à 360 px de large. Ce test ne confirme pas que l’invitation est active. Pour l’horizontal, examiner le QR et vérifier que « 2027 » n’apparaît nulle part.
- Après modification de code, exécuter `npm run lint`. Distinguer rendu local, brouillon et publication.
