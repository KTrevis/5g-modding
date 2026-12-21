# Plateau Indigo

Décors repris de `main` (`db959dea1`). La [visite des salles](../build-atlas/vague11/main/Ligue.mp4) montre cette version. Les captures des lots initiaux montrent les anciens décors.

[Route 23](route-23.md) · [Ligue](ligue.md) · [Extérieur](../maps/plans/plateau-indigo.json) · [Hall](../maps/plans/plateau-indigo-hall.json) · [Scénario](../mods/kanto/plateau.lua)

## Références et adaptation

- La référence locale pokered `1982c0c` donne les rôles dans `data/maps/objects/IndigoPlateauLobby.asm`. Le script `scripts/IndigoPlateauLobby.asm` efface la tentative à l’entrée. Les labels `_IndigoPlateauLobbyGymGuideText` et `_IndigoPlateauLobbyCooltrainerFText` de `text/IndigoPlateauLobby.asm` décrivent les conseils. Les répliques anglaises du mod sont originales.
- L’extérieur conserve les falaises et la façade de la vague 11. Le hall et la [salle de communication](../maps/plans/plateau-indigo-communication.json) reprennent les plans de main. L’escalier relie (3,16) en 755 à (4,9) en 762. Les bornes sont décoratives.
- Le [col](../build-atlas/vague11/col/Col-Indigo.mp4) se traverse à pied. La matrice 577 place le plateau en (0,0) et la Route 23 en (0,32). Les coordonnées du tableau sont locales à chaque zone.

## Passages

| Départ | Destination | Arrivée observée |
| --- | --- | --- |
| 750, bord nord (20,0) | 754, bord sud | (20,31) |
| 754, bord sud (20,31) | 750, bord nord | (20,0) |
| 754, porte 0 (16,11) | 755, sortie 0 (13–15,18) | (14,18) |
| 755, sortie 0 | 754, porte 0 | (16,12) |
| 755, porte 1 (6,3) | 756, sortie 0 | (8,13), puis marche jusqu’en (8,10) |

## Tentative et reprise

- L’infirmière en (16,11) soigne depuis le comptoir (16,12). Le vendeur en (2,9) propose Hyper Potion, Full Restore, Revive et Full Heal au comptoir (3,9). Les conseillers attendent en (9,12) et (8,6).
- En (6,5), l’inscription contrôle les badges 0 à 7 et la présence d’un Pokémon. Le joueur peut réessayer avec A devant le seuil. La confirmation débloque (6,4) et fixe `leagueStage = 1`. Quitter la file ou rentrer au hall annule la tentative. La salle 756 interdit le retour à pied.
- Après une défaite ou un match nul, les scripts 756 à 760 appellent `require("plateau").defeat()`. Cette fonction soigne l’équipe, remet `leagueStage` à zéro et ramène le joueur en (16,13), face à l’infirmière. Ce retour spécifique à la Ligue ne change pas le Centre de secours natif et ne retire pas d’argent. Le Panthéon reste propriétaire de `leagueChampion`.

## Vérifications

- [Test Lua du hall](../mods/kanto/tests/plateau.lua) avec chaque badge manquant, équipe vide, refus, soins, achat, remboursement, manque de fonds, retrait, nouvelle inscription et défaite. Les tests Lua parcel, route23, conseil, maitre et pantheon passent aussi. Les tests Python des routes 23 et Victoire passent.
- Kenon signale les deux cases derrière les comptoirs réservées au personnel. Eidos confirme les deux interactions depuis le côté public.
- Eidos sur copies jetables du profil Noir. Trajet aller-retour du col au hall, panneaux, dialogues latéraux avec retour à la pose, refus sans badge, soins de 5 à 107 PV, achat d’une Hyper Potion pour 1 200 sur 3 000. Avec huit badges, un Pokémon niveau 55 à 1 PV et le titre permanent déjà obtenu, défaite effective dans la première salle, retour au hall à 107 PV et nouvelle entrée dans la même partie. Le titre reste acquis.
- La reprise après fermeture du jeu et les autres défaites ne sont pas filmées par ce lot. Les deux MP4 muets de `build-atlas/vague11/plateau/` montrent l’écran supérieur à vitesse normale. L’intégrale réunit les prises finales. L’extrait omet la signalétique, les conseils, le trajet inverse et le refus.
