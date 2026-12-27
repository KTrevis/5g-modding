---
name: kanto-promo
description: Concevoir, monter et contrôler les trailers, teasers, miniatures et Shorts de Pokémon Kanto 5G avec Eidos, Remotion et les fins Discord. Inclut la diffusion sur Nikev si elle est demandée. Pour une preuve de mission, suivre AGENTS.md.
---

# Pokémon Kanto 5G

Répondre en français. Écrire les textes à l’écran en anglais par défaut. Pour une demande de scénario, proposer les plans et attendre le feu vert. Pour un montage, livrer les fichiers locaux. Ouvrir [YouTube Studio](references/youtube.md) uniquement pour une demande de diffusion ou de préparation de campagne.

## Charte commune

- **Montrer le mod.** Ouvrir sur une action identifiable. Faire comprendre l’enjeu, montrer ce que fait le joueur puis le résultat. Vérifier la mécanique dans Kanto avant de la présenter comme une nouveauté. Distinguer les fonctions du moteur Eidos.
- **Capturer à 60 i/s.** Suivre AGENTS.md. Session masquée, écran unique, `./play-test --window --layout one` ou session contrôlée `./eidosctl start` avec les mêmes réglages. Garder chaque image, vérifier la cadence et les saccades sur une action rapide. Conserver la cadence native des anciens rushes si les originaux manquent.
- **Cadrer selon l’action.** Garder le héros de Black, le thème Plasma et la caméra du jeu. Laisser visibles le HUD utile, les deux adversaires et le résultat. Pour une course continue, changer de zone à la même phase de foulée. Vérifier obstacles et bords de carte sur tout le trajet.
- **Rythmer.** Partir de plans de 1,5 à 3 s pour l’action et 3 à 5 s pour un choix, un tableau ou une récompense. Couper les temps morts avant d’accélérer. Laisser finir le geste. Préférer une coupe franche entre actions liées.
- **Écrire peu et gros.** Une idée par écran, glyphes de Black nets, blanc sur bleu nuit, cyan pour les repères et or pour l’enjeu. Éviter les textes sur le HUD, sous les commandes à droite ou près du bord inférieur en vertical. Relire sur téléphone.
- **Mixer.** Employer les pistes locales autorisées. Éviter le doublage des sons de capture. Garder les bruitages qui confirment l’action. Prolonger le mix sous la fin et écouter le raccord puis le fondu.

| Format | Montage | Fin |
| --- | --- | --- |
| Horizontal 1920 × 1080, 60 i/s | Plusieurs temps forts, plans larges si l’interface compte | [Fin 16:9](../../../kanto-promo/public/Kanto5G-Outro.mp4) muette en plein cadre, 4 s avec logo, QR, Discord et crédit Project Holon |
| Short 1080 × 1920 | Un enjeu et sa réponse, souvent 9 à 15 s avant la fin. Viser 60 i/s sur les prises neuves. Série V13 à 30 i/s | DiscordCard fixe pendant 4 s avec logo, QR et lien. Crédit Project Holon en description |

**Ne jamais afficher « 2027 » ni une autre date de sortie**, dans aucune vidéo, miniature, titre ou description, trailer compris. Un ancien montage peut encore la contenir : la couper avant de le réutiliser.

## Produire

1. Lire [les exemples et les recettes](references/montage.md) pour le format choisi. Le [README](../../../kanto-promo/README.md) indique les prérequis, les commandes et la recherche des médias locaux, y compris dans les autres worktrees.
2. Pour un nouvel épisode, partir des prises disponibles. Garder le plan de coupe, le script ponctuel et le mix dans un dossier local sous `kanto-promo/out/previews/`. Mutualiser les composants et les outils qui servent à plusieurs montages. Conserver les masters et les originaux.
3. Depuis la racine, lancer uniquement le rendu voulu. Chaque appel crée un dossier neuf. Pour les Shorts, livrer le fichier qui finit par `-Discord.mp4`.

```sh
node .agents/skills/kanto-promo/scripts/render.mjs TrailerThumbnail
node .agents/skills/kanto-promo/scripts/render.mjs DiscordCard
node .agents/skills/kanto-promo/scripts/render.mjs ShortShiny
node .agents/skills/kanto-promo/scripts/render.mjs Kanto5G
```

4. Contrôler le fichier exporté selon la [liste de vérification](references/montage.md#contrôle-final). Lier le résultat avec durée, cadence et limites de vérification. Signaler les états préparés, accélérations et prises manquantes.
