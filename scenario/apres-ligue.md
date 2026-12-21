# Après la Ligue et objectifs facultatifs

[Caverne Azurée](caverne-azuree.md) · [Mewtwo](mewtwo.md) · [Diplôme du Pokédex](diplome.md)

## Caverne Azurée

La [fin de la Ligue](ligue.md) masque le garde d'[Azuria](azuria.md). L'ouverture dépend de cet événement. Le diplôme du Pokédex et les quêtes des îles de la version 3G ne sont pas requis.

- **Accès** — rejoindre l'entrée par Surf. Suivre les passages de `data/maps/objects/CeruleanCave1F.asm`, `data/maps/objects/CeruleanCave2F.asm` et `data/maps/objects/CeruleanCaveB1F.asm`. Ne pas confondre ce lieu avec la [Grotte de la Route 10](grotte.md).
- **Rencontre** — au sous-sol, Mewtwo est fixe, niveau 70, en (27, 13) sur le plan 1G. Dans `scripts/CeruleanCaveB1F.asm`, `CeruleanCaveB1FMewtwoText` lance l'interaction associée à `MewtwoTrainerHeader` et `EVENT_BEAT_MEWTWO`. Anglais dans `text/CeruleanCaveB1F.asm` → [`_MewtwoBattleText`](cartes/CeruleanCaveB1F.md#mewtwobattletext).
- **Contrôles 5G** — vérifier la présence du garde avant la Ligue puis son absence après reprise. Tester séparément capture, K.O., fuite et défaite. Contrôler la présence de la rencontre après sortie et rechargement pour chaque résultat.

## Diplôme indépendant de la Ligue

Dans `scripts/CeladonMansion3F.asm`, `CeladonMansion3FGameDesignerText` compte les bits du Pokédex des espèces obtenues. Il compare le total à `NUM_POKEMON - 1`, soit 150. Le seuil permet de terminer sans Mew. Le code ne filtre pas une espèce particulière et ne teste aucun badge.

| Situation | Résultat à vérifier |
| --- | --- |
| 150 vues et 149 obtenues | Texte ordinaire du concepteur |
| 150 obtenues | Félicitations puis `DisplayDiploma` dans `engine/events/diploma.asm` |
| Nouvelle interaction après le diplôme | Le total est recalculé et le diplôme reste consultable |

Anglais dans `text/CeladonMansion3F.asm` → [`_CeladonMansion3FGameDesignerText`](cartes/CeladonMansion3F.md#celadonmansion3fgamedesignertext) et [`_CeladonMansion3FGameDesignerCompletedDexText`](cartes/CeladonMansion3F.md#celadonmansion3fgamedesignercompleteddextext). L'évaluation du professeur utilise séparément `DisplayDexRating` dans `engine/events/pokedex_rating.asm`.

En 5G, tester une sauvegarde au Pokédex national étendu. Compter uniquement les espèces du catalogue Kanto pour éviter qu'une capture extérieure débloque le diplôme. Vérifier aussi les échanges et les versions exclusives avant de conclure que le seuil est atteignable en solo.

## Fiches de référence 1G

[CeruleanCave1F](cartes/CeruleanCave1F.md) · [CeruleanCave2F](cartes/CeruleanCave2F.md) · [CeruleanCaveB1F](cartes/CeruleanCaveB1F.md)
