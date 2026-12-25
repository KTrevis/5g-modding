# Recettes de montage

Les chemins de cette fiche partent de `kanto-promo/`. Lancer les scripts Python depuis ce dossier. Le README contient les détails de capture et les dépendances des extracteurs.

## Trailer horizontal

`src/Root.tsx` enregistre Kanto5G, 1920 × 1080 à 60 i/s sur 113 s. Dans `src/Composition.tsx`, les paramètres de Shot sont en secondes. Les Sequence Remotion comptent des images. Vérifier que la source couvre au moins `offset + len × speed`. Recaler les Caption, Cue et effets sonores si une coupe change.

| Temps | Décision validée |
| --- | --- |
| 0–25 s | Bourg Palette, Chen, scène 3D du choix du starter et Blue. Garder le passage du son rétro au mix HGSS fourni. |
| 25–40 s | Course horizontale vers la droite, six zones, raccords francs. |
| 40–53 s | « Eight badges. One League. » puis les huit champions, chacun avec son bandeau VS, portrait de combat, sprite overworld et badge. Éviter le combat de Brock. |
| 53–65 s | Animation shiny originale et personnalisée synchronisée. Ne pas annoncer de total. |
| 65–86 s | Casino, jackpot et échange, Safari, Artikodin, Lavanville, Silph. Accroche générale pour le casino. |
| 86–107 s | Salles 756 à 759 dans l’ordre, Blue, îles Sevii, Sulfura visible au sommet. Conserver la fin mystérieuse sans Mewtwo ni carton sur les premiers rivaux. |
| 107–113 s | Logo du jeu avec Discord, QR et crédit Project Holon sur le même plan. Garder 2027 seul à la toute fin. |

`footage.py` privilégie les clips existants puis la sauvegarde. Pour refaire un plan, utiliser un nouveau nom ou archiver l’ancien avant d’actualiser le montage. `assets.py` régénère notamment les textes tN et sprites, `leaders.py` les éléments des champions. Ces traitements utilisent les données locales du jeu. Éviter de tout régénérer pour une simple coupe.

Pour tester les six dernières secondes dans un dossier neuf :

```sh
mkdir -p out/previews
d=$(mktemp -d out/previews/Trailer-XXXXXX)
npx remotion render Kanto5G "$d/closing.mp4" --frames=6420-6779 --concurrency=5 --crf=16 --jpeg-quality=95
```

## Short vertical inédit

1. Choisir une seule promesse. Ouvrir directement sur l’action ou une question brève. Montrer la réponse avant la carte. Viser 9 à 15 s de contenu à 30 i/s. Recomposer pour 1080 × 1920. Préserver les menus, les sprites et les marges occupées par YouTube.
2. Dans `src/Shorts.tsx`, reprendre les composants Video, Tag et Label. Pour garder les épisodes existants intacts, enregistrer une nouvelle Composition nommée par exemple `ShortSafari` dans Shorts. Définir sa propre durée. Video attend start et frames en images, offset en secondes. Le cadrage plein écran convient à la course. Pour une interface, préférer width={1080} avec texte au-dessus et dessous.
3. Réutiliser les libellés disponibles. Pour un ajout, étendre les titres sN de `shorts.py`. Ce script importe `assets.py` et réécrit aussi les WAV à partir du master V13. Ne le lancer que si les sources sont présentes. Conserver la casse exacte de `discord.gg/JbwcPaezHH`.
4. Préparer un mix local qui couvre toute la vidéo, carte comprise. Le script de rendu remplace la piste de base par cet extrait continu, avec une sortie de 0,7 s. Si des bruitages inédits sont nécessaires, les inclure dans ce mix. Pour un nouveau Short, fournir le fichier et le début en secondes. Exemple après création de ShortSafari avec un mix dédié commençant à zéro :

```sh
node ../.agents/skills/kanto-promo/scripts/render.mjs ShortSafari ./out/safari-mix.wav 0
```

5. Le script génère DiscordCard, puis appelle appendCard de `discord-shorts.mjs`. Quatre secondes fixes présentent Pokémon Kanto 5G, le logo Discord, « Join our Discord », le QR et le lien. Ne pas ajouter la carte deux fois. Les points d’entrée de la série historique sont dans cuts. Si le master change, réécouter le passage et fournir un point d’entrée adapté.
6. Si l’invitation change, mettre à jour le texte t58 dans `assets.py`, régénérer le QR avec `discord_qr.py` et contrôler le texte rendu, le test jsQR, les descriptions et les contrôles de publication. Vérifier les deux formats.

La commande historique `node discord-shorts.mjs` réécrit les cinq fichiers de campagne dans `out/discord/`. Préférer le script du skill pour les essais.
