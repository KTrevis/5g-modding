---
name: youtube-upload
description: Générer les miniatures YouTube et envoyer, programmer ou lister les vidéos et Shorts YouTube de la chaîne Pokémon Kanto 5G avec l'outil Playwright du dépôt. À utiliser pour toute demande de miniature YouTube, de publication, de programmation ou de calendrier YouTube.
---

# Envoyer sur YouTube

Répondre en français. Titres et descriptions en anglais.

**Ne jamais envoyer une vidéo que l'utilisateur n'a pas validée.** Livrer d'abord le MP4 final local et sa miniature, avec le titre, la description et la date prévus, puis attendre son accord explicite sur ce fichier. Invoquer ce skill ou demander une vidéo « avec youtube-upload » ne vaut pas validation. Programmer compte comme envoyer. Toute modification du montage ou de la miniature demande une nouvelle validation. `list` et `--dry-run` restent permis avant.

**Programmer toutes les vidéos et tous les Shorts à minuit (00 h 00, Europe/Paris), sauf indication contraire de l’utilisateur.** Cette règle vaut aussi pour les changements de date. « Ce soir à minuit » désigne 00 h 00 le lendemain.

**Envoyer uniquement sur demande explicite.** Une demande de montage ou un envoi précédent ne suffit pas. Sans précision, programmer. N'utiliser `public` que si l'utilisateur veut une publication immédiate. L'outil ne supprime aucune vidéo. L’envoi inclut la miniature de chaque nouvelle vidéo. Pour les vidéos déjà en ligne, limiter les modifications à la reprise d’une miniature en attente ou, sur demande explicite, à `thumbnails` pour les Shorts programmés et à `reschedule`.

## Miniatures

Générer une miniature par vidéo avant l’envoi, y compris pour chaque épisode d’une série. Si l’utilisateur fournit une miniature, la vérifier et la conserver. Pour une demande de miniature seule, livrer le fichier local sans ouvrir Studio ni lancer les commandes YouTube.

1. Examiner plusieurs images du montage final. Choisir une action nette qui illustre le titre. Éviter les transitions et la carte Discord.
2. Pour une vidéo horizontale, composer une miniature 16:9 à partir du plan choisi. Reprendre le style de la miniature du trailer : panneau bleu nuit incliné à gauche, liseré or, « Pokémon KANTO », accroche courte dans un cartouche bleu, gros plan du jeu à droite. Suivre la [charte de Kanto](../kanto-promo/SKILL.md#charte-commune). Garder un sujet principal et, si utile, quelques mots en anglais. Réserver le rendu `TrailerThumbnail` au trailer pour lequel il a été conçu.
3. Pour un Short, composer une miniature verticale 9:16. Relever l’horodatage du plan choisi comme solution de secours.
4. Enregistrer `<nom-sans-extension>-thumbnail.png` à côté du MP4. Vérifier le cadrage et la lisibilité à taille réduite. Lier chaque PNG dans le compte rendu et préciser l’horodatage pour les Shorts.

Le script vérifie les PNG avant tout envoi (50 Mo maximum, grand côté de 640 pixels minimum). Après confirmation de chaque vidéo ou Short, il importe la miniature dans Studio et enregistre la modification. En publication immédiate, la miniature par défaut peut apparaître entre les deux étapes.

## Commandes

Depuis `kanto-promo/` (`npm ci` une fois par checkout) :

```sh
node youtube.mjs list
node youtube.mjs upload out/previews/mon-short/youtube.json --dry-run
node youtube.mjs upload out/previews/mon-short/youtube.json
```

Toujours lancer `list` puis `--dry-run`, attendre la validation de l'utilisateur, puis envoyer. YouTube classe lui-même en Short une vidéo verticale de 3 minutes au plus.

## Manifeste

Un objet, ou un tableau pour une série. Les chemins sont relatifs au manifeste. Par défaut, le script cherche `<nom-sans-extension>-thumbnail.png` à côté du MP4. Utiliser le champ facultatif `thumbnail` pour un autre PNG.

```json
{
  "file": "MonShort.mp4",
  "thumbnail": "MonShort-thumbnail.png",
  "title": "Titre anglais court",
  "description": "Accroche.\n\nPokémon Kanto 5G is a fan-made Kanto adventure built on the work of Project Holon.\nFull trailer: https://www.youtube.com/watch?v=_AeBc94_r1w\nDiscord: https://discord.gg/JbwcPaezHH\n\n#Pokemon #Kanto #Shorts",
  "date": "2027-01-14T00:00+01:00"
}
```

- `date` programme la publication. La remplacer par `"visibility": "private"`, `"unlisted"` ou `"public"` pour un envoi sans date.
- Sans date demandée, prendre une semaine après la dernière programmation de la même série dans `list`. Le décalage de Paris vaut +01:00 en hiver et +02:00 en été.
- La description doit contenir Project Holon et l'invitation Discord. L'audience déclarée est « non destinée aux enfants ».

## Ajouter les miniatures aux Shorts déjà programmés

Sur demande explicite, lancer `list`. Associer chaque montage au Short par son identifiant et son titre exact. Vérifier le statut « Programmée » dans Studio. Le manifeste est un tableau de `{"id":"…","title":"…","thumbnail":"image.png"}`. Utiliser un dossier neuf par lot.

```sh
node youtube.mjs thumbnails out/previews/scheduled/shorts.json --dry-run
node youtube.mjs thumbnails out/previews/scheduled/shorts.json
```

Vérifier dans Studio les miniatures enregistrées et les dates. Conserver les journaux `<id>.thumbnail.json` pour éviter de répéter les imports réussis.

## Déplacer une programmation

```sh
node youtube.mjs reschedule out/previews/dates.json --dry-run
node youtube.mjs reschedule out/previews/dates.json
```

Le fichier est un tableau de `{"id": "…", "date": "2027-01-14T00:00+01:00"}`, avec l'`id` affiché par `list`. Seules les vidéos « Programmée » sont acceptées. L'outil relit la date et l'heure après chaque changement. Mettre aussi à jour la date du manifeste et du journal d'envoi s'ils sont encore présents.

## Échecs et reprise

- Avec `thumbnail_pending`, la vidéo est déjà envoyée. Vérifier la miniature dans Studio. Si nécessaire, relancer le même manifeste après `list` et `--dry-run`. Le script reprend uniquement la miniature pour cette entrée. Conserver le journal. Si Studio ne propose pas l’import pour un Short, signaler le blocage et fournir l’horodatage.
- Un journal `<vidéo>.youtube.json` est écrit avant l'envoi. Pour les états `started` et `pending`, inspecter le brouillon dans Studio avant de supprimer le journal. Ne jamais renvoyer un fichier dont l'état est incertain.
- Après un échec, la fenêtre Chrome reste ouverte. La fermer après inspection.
- « Studio déjà utilisé » : un autre agent travaille. Attendre, ne pas tuer son processus.
- `list` ne lit que la première page de chaque onglet (30 lignes).

## Chaîne et session

- Chaîne **Nikev**, ID **UCaH2GrKj5Zk8gvjpV0vm3fQ**. Préserver le trailer **_AeBc94_r1w** et le premier Short **YSlUhNcurwo**.
- `studio.mjs` utilise un profil Chrome dédié sur ce Mac, `~/Library/Application Support/Kanto-Shorts-Login`, déjà connecté. Studio est en français, fuseau Europe/Paris.
- Si Google exige une connexion, demander à l'utilisateur de se connecter dans Chrome standard avec ce profil puis de fermer la fenêtre. Ne jamais copier de cookies ou de secrets.
