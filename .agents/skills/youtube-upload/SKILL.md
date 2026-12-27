---
name: youtube-upload
description: Envoyer, programmer ou lister les vidéos et Shorts YouTube de la chaîne Pokémon Kanto 5G avec l'outil Playwright du dépôt. À utiliser pour toute demande de publication, de programmation ou de calendrier YouTube.
---

# Envoyer sur YouTube

Répondre en français. Titres et descriptions en anglais.

**Envoyer uniquement sur demande explicite.** Une demande de montage ou un envoi précédent ne suffit pas. Sans précision, programmer. N'utiliser `public` que si l'utilisateur veut une publication immédiate. L'outil ne supprime aucune vidéo. La seule modification d'une vidéo existante est le changement de date avec `reschedule`, sur demande explicite.

## Commandes

Depuis `kanto-promo/` (`npm ci` une fois par checkout) :

```sh
node youtube.mjs list
node youtube.mjs upload out/previews/mon-short/youtube.json --dry-run
node youtube.mjs upload out/previews/mon-short/youtube.json
```

Toujours lancer `list` puis `--dry-run` avant l'envoi. YouTube classe lui-même en Short une vidéo verticale de 3 minutes au plus.

## Carte IA

Toute vidéo se termine par la carte « AI-Assisted », après la fin Discord. L'ajouter au montage final, puis mettre le fichier obtenu dans `file` :

```sh
node ai-card.mjs out/previews/mon-short/MonShort.mp4   # écrit MonShort-AI.mp4
```

L'outil choisit le format 16:9 ou 9:16, ajoute 4 s muettes et garde l'original. `upload` refuse un fichier sans cette carte, y compris avec `--dry-run`. Pour changer le texte, modifier `ai_card.py`, le relancer, puis repartir des montages sans carte.

## Manifeste

Un objet, ou un tableau pour une série. `file` est relatif au manifeste.

```json
{
  "file": "MonShort-AI.mp4",
  "title": "Titre anglais court",
  "description": "Accroche.\n\nPokémon Kanto 5G is a fan-made Kanto adventure built on the work of Project Holon. Target release: 2027.\nFull trailer: https://www.youtube.com/watch?v=_AeBc94_r1w\nDiscord: https://discord.gg/JbwcPaezHH\n\n#Pokemon #Kanto #Shorts",
  "date": "2027-01-14T17:45+01:00"
}
```

- `date` programme la publication. La remplacer par `"visibility": "private"`, `"unlisted"` ou `"public"` pour un envoi sans date.
- Sans date demandée, prendre une semaine après la dernière programmation de la même série dans `list`, à 17 h 45. Le décalage de Paris vaut +01:00 en hiver et +02:00 en été.
- La description doit contenir Project Holon et l'invitation Discord. L'audience déclarée est « non destinée aux enfants ».
- La miniature personnalisée n'est pas gérée : l'ajouter dans Studio.

## Déplacer une programmation

```sh
node youtube.mjs reschedule out/previews/dates.json --dry-run
node youtube.mjs reschedule out/previews/dates.json
```

Le fichier est un tableau de `{"id": "…", "date": "2027-01-14T17:45+01:00"}`, avec l'`id` affiché par `list`. Seules les vidéos « Programmée » sont acceptées. L'outil relit la date et l'heure après chaque changement. Mettre aussi à jour la date du manifeste et du journal d'envoi s'ils sont encore présents.

## Échecs et reprise

- Un journal `<vidéo>.youtube.json` est écrit avant l'envoi. S'il n'est pas `confirmed`, inspecter le brouillon dans Studio avant de supprimer le journal. Ne jamais renvoyer un fichier dont l'état est incertain.
- Après un échec, la fenêtre Chrome reste ouverte. La fermer après inspection.
- « Studio déjà utilisé » : un autre agent travaille. Attendre, ne pas tuer son processus.
- `list` ne lit que la première page de chaque onglet (30 lignes).

## Chaîne et session

- Chaîne **Nikev**, ID **UCaH2GrKj5Zk8gvjpV0vm3fQ**. Préserver le trailer **_AeBc94_r1w** et le premier Short **YSlUhNcurwo**.
- `studio.mjs` utilise un profil Chrome dédié sur ce Mac, `~/Library/Application Support/Kanto-Shorts-Login`, déjà connecté. Studio est en français, fuseau Europe/Paris.
- Si Google exige une connexion, demander à l'utilisateur de se connecter dans Chrome standard avec ce profil puis de fermer la fenêtre. Ne jamais copier de cookies ou de secrets.
