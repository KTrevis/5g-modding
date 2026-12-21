# Route 11, Cave Taupiqueur et traversée de la Grotte

Le mod reprend ce parcours en trois étapes. Voir [le détour depuis Carmin](detour.md), [les Routes 9 et 10](routes-9-10.md) et [les deux niveaux de la Grotte](traversee-grotte.md).

## Détour pour Flash

- À l’est de [Carmin](carmin.md), la Route 11 rejoint la Route 12. À l’étage du poste, `scripts/Route11Gate2F.asm` vérifie 30 espèces possédées pour le Cherch’Objet. Les jumelles changent de texte selon `EVENT_BEAT_ROUTE12_SNORLAX`. Anglais dans `text/Route11Gate2F.asm` → [`_Route11Gate2FOaksAideItemfinderDescriptionText`](cartes/Route11Gate2F.md#route11gate2foaksaideitemfinderdescriptiontext).
- Depuis la Route 11, la Cave Taupiqueur débouche sur la partie isolée de la Route 2. Voir `scripts/DiglettsCaveRoute11.asm`, `data/maps/objects/DiglettsCave.asm` et `scripts/DiglettsCaveRoute2.asm`. La traversée ne comporte aucun duel scénarisé.
- Utiliser Coupe pour rejoindre l’assistant. Dans `scripts/Route2Gate.asm`, `Route2GateOaksAideText` demande 10 espèces possédées. Seul le résultat `OAKS_AIDE_GOT_ITEM` pose `EVENT_GOT_HM05`. Anglais dans `text/Route2Gate.asm` → [`_Route2GateOaksAideFlashExplanationText`](cartes/Route2Gate.md#route2gateoaksaideflashexplanationtext).
- Les deux assistants comptent les espèces déjà obtenues, y compris celles absentes de l’équipe. Les récompenses sont indépendantes.

## Routes 9 et 10

1. À l’est d’Azuria, franchir l’arbre avec Coupe et traverser la Route 9 vers la partie nord de la Route 10. Les combats locaux relèvent de `scripts/Route9.asm` et `scripts/Route10.asm`.
2. Depuis le Centre, entrer dans la Grotte. `scripts/RockTunnel1F.asm` et `scripts/RockTunnelB1F.asm` gèrent les dresseurs. Flash éclaire le parcours. La traversée reste possible dans le noir.
3. La sortie sud rejoint [Lavanville](lavanville.md). Les autorisations de terrain se trouvent dans `engine/menus/start_sub_menus.asm` — badge d’Azuria pour Coupe, d’Argenta pour Flash, de Parmanie pour Surf.

## Centrale facultative

- Revenir sur la Route 10 nord avec Surf et suivre la rivière. Aucun événement de la Centrale ne conditionne la Tour.
- Dans `data/maps/objects/PowerPlant.asm`, huit fausses capsules déclenchent six Voltorb de niveau 40 et deux Electrode de niveau 43. Les cinq vrais objets suivent une autre interaction.
- Dans `scripts/PowerPlant.asm`, `ZapdosTrainerHeader` identifie la rencontre fixe de niveau 50 par `EVENT_BEAT_ZAPDOS`. Anglais dans `text/PowerPlant.asm` → [`_PowerPlantZapdosBattleText`](cartes/PowerPlant.md#powerplantzapdosbattletext).

### Adaptation de la Centrale dans Eidos

- Le [script de la zone 511](../mods/kanto/plant.lua) utilise le plan existant. Les positions et les cinq récompenses sont propres au mod. Les vraies capsules donnent une Guérison, une Pierre Foudre, un Super Bonbon, un Élixir et une Corde Sortie. Si le sac refuse l’objet, la capsule reste sur place.
- Les huit autres capsules lancent un combat sauvage. Électhor attend dans la salle nord-ouest. Le joueur peut refuser de s’approcher. Un K.O. adverse ou une capture retire la rencontre. Une fuite, une défaite ou une égalité permettent un nouvel essai. Les [tests de sauvegarde](../mods/kanto/tests/plant.lua) vérifient ces choix.
- Les essais Eidos commencent à l’intérieur avec une équipe de test. Les deux sorties ramènent sur la Route 10. L’arrivée par Surf reste à vérifier quand la capacité sera accessible.

**Contrôles 5G** — Vérifier les seuils 9/10 et 29/30, un sac plein et le retour après sauvegarde. Tester les deux sens de la [galerie](../maps/plans/cave-taupiqueur-galerie.json), les échelles du [RDC](../maps/plans/grotte.json) et du [sous-sol](../maps/plans/grotte-ss1.json). À la [Centrale](../maps/plans/centrale.json), vérifier les deux sorties et distinguer capture, K.O., fuite et défaite avant de décider quand masquer la rencontre.

## Fiches de référence 1G

[DiglettsCave](cartes/DiglettsCave.md) · [DiglettsCaveRoute2](cartes/DiglettsCaveRoute2.md) · [DiglettsCaveRoute11](cartes/DiglettsCaveRoute11.md) · [PowerPlant](cartes/PowerPlant.md) · [RockTunnel1F](cartes/RockTunnel1F.md) · [RockTunnelB1F](cartes/RockTunnelB1F.md) · [RockTunnelPokecenter](cartes/RockTunnelPokecenter.md) · [Route9](cartes/Route9.md) · [Route10](cartes/Route10.md) · [Route11](cartes/Route11.md) · [Route11Gate1F](cartes/Route11Gate1F.md) · [Route11Gate2F](cartes/Route11Gate2F.md)
