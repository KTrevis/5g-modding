# Routes 3 et 4 · Mont Sélénite

## Approche

- Depuis [Argenta](argenta.md), la Route 3 mène à la partie ouest de la Route 4. Les huit dresseurs de `data/maps/objects/Route3.asm` ont leurs propres états dans `scripts/Route3.asm`. Aucun compteur global de victoires ne commande l'accès au mont.
- Dans `scripts/MtMoonPokecenter.asm`, le vendeur propose un Magikarp niveau 5 pour 500. Il ne débite l'argent et ne pose `EVENT_BOUGHT_MAGIKARP` qu'après le succès du don. Voir `text/MtMoonPokecenter.asm` → [`_MtMoonPokecenterMagikarpSalesmanIGotADealText`](cartes/MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext).
- **Contrôles** — Refuser, essayer avec 499 puis 500, tester une équipe pleine et revenir après achat. Le détour reste facultatif.

## Choix du fossile

1. Suivre les échelles de `data/maps/objects/MtMoon1F.asm`, `data/maps/objects/MtMoonB1F.asm` et `data/maps/objects/MtMoonB2F.asm`. Quatre membres de la Team Rocket sont au second sous-sol. Le combat pour les fossiles a son propre déclencheur.
2. Dans `scripts/MtMoonB2F.asm`, `MtMoonB2FDefaultScript` déclenche le combat en (13, 8). Voir `data/trainers/parties.asm` → `SuperNerdData`, deuxième équipe, Grimer, Voltorb et Koffing niveau 12. La victoire pose `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD`.
3. Le joueur confirme un seul fossile. Le refus ou le sac plein laisse le choix ouvert. Après le don, poser uniquement `EVENT_GOT_DOME_FOSSIL` ou `EVENT_GOT_HELIX_FOSSIL`. `MtMoonB2FSuperNerdTakesOtherFossilScript` retire l'autre exemplaire. Conserver le fossile choisi pour la résurrection à Cramois'Île.
4. Sortir sur la Route 4 Est vers [Azuria](azuria.md). `data/maps/objects/Route4.asm` situe la dresseuse et la CT de Whirlwind.

- **Anglais** — `text/MtMoonB2F.asm` → [`_MtMoonB2FSuperNerdTheyreBothMineText`](cartes/MtMoonB2F.md#mtmoonb2fsupernerdtheyrebothminetext), [`_MtMoonB2FDomeFossilYouWantText`](cartes/MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext), [`_MtMoonB2FHelixFossilYouWantText`](cartes/MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext), [`_MtMoonB2FYouHaveNoRoomText`](cartes/MtMoonB2F.md#mtmoonb2fyouhavenoroomtext).
- **5G** — Distinguer le [Centre](../maps/plans/route-4-centre.json) (453) de la [sortie est](../maps/plans/route-4-est.json) (454). Vérifier le déplacement du dresseur sur le [second sous-sol](../maps/plans/mont-selenite-ss2.json) pour les deux choix, puis recharger la carte et vérifier que les deux fossiles ont disparu.

## Adaptation du mod Kanto

- [Scènes](../mods/kanto/moon.lua) et [états persistants](../mods/kanto/moon_fields.lua). Les combats reprennent les espèces et niveaux de Rouge et Bleu. Les capacités et talents sont choisis pour Noir. Les dialogues anglais sont adaptés. Chaque dresseur a son propre indicateur de victoire. Chaque [fiche de combat](interactions-partagees.md#répliques-pendant-les-combats) contient l’équipe et la réplique de défaite du dresseur. Le test d’intégration enchaîne Calvin et Robin et vérifie les deux équipes et les deux gains.
- **Routes** — Les huit dresseurs de la Route 3 occupent la zone 451. La partie ouest de la Route 4 est en 452, son Centre en 453. Le vendeur au tablier bleu en (4, 16) ne prélève les 500 qu'après l'arrivée de Magicarpe dans l'équipe ou le PC. Le champ `boughtMagikarp` interdit un deuxième achat. Sur la partie est (454), la dresseuse se trouve en (104, 76) et la CT04 Cyclone en (94, 78).
- **Galeries** — Les sept dresseurs et les six objets du rez-de-chaussée (455) laissent les échelles libres. Le premier sous-sol (456) relie les galeries. Les quatre sbires du second sous-sol (457) utilisent les deux uniformes et portraits HGSS de la Team Rocket. Les objets au sol et les duels ont des états indépendants.
- **Fossiles** — Le chercheur attend en (21, 21). La case (22, 21), les deux cases devant les fossiles et une interaction directe peuvent déclencher le duel. Une victoire enregistre `beatMoonScientist`. Les pierres sombre et claire de Noir (sprites 143 et 144) occupent les deux cases du passage en (21, 19) et (22, 19). Le don réussi du Dôme ou du Nautile inscrit respectivement `"Dome"` ou `"Helix"` dans `moonFossil`. Le chercheur avance vers l'autre fossile, puis l'emporte. Ces deux objets disparaissent aussi au rechargement. Le laboratoire de Cramois'Île devra contrôler l'objet dans le sac avant sa restauration.
- **Références** — Voir `scripts/Route3.asm`, `scripts/Route4.asm`, `scripts/MtMoon1F.asm` et `scripts/MtMoonB2F.asm` pour les portées des dresseurs, puis les fichiers homonymes de `text/` pour les variantes `BattleText`, `EndBattleText` et `AfterBattleText`. Les placements partent des plans locaux et des fichiers `data/maps/<carte>/map.json` de Rouge Feu pour `Route3`, `Route4`, `Route4_PokemonCenter_1F`, `MtMoon_1F` et `MtMoon_B2F`.

## Vérifications

- Le [gestionnaire des dresseurs fixes](../mods/kanto/trainer.lua) utilise les portées locales et distingue le texte de défaite du dialogue suivant. La simulation vérifie aussi la rotation de Colton de côté et sa pose après la conversation.
- [Calvin et Robin dans la même partie](../build-atlas/vague-tech/dresseurs/kanto.mp4). Les deux dresseurs reçoivent les fiches temporaires 616 et 617. Leurs répliques « Just one wasn't enough. » et « You stayed awake! » apparaissent pendant le combat. Les deux victoires rapportent chacune 224 ₽. La capture sans accélération utilise une copie de la démo, Mewtwo niveau 90 et un placement de test avant chaque duel.
- La [capture antérieure de Calvin, Robin et Colton](../build-atlas/audit/calvin/route-3.mp4) montre le fonctionnement de secours avec les fiches partagées de Noir.
- La [simulation Lua](../mods/kanto/tests/moon.lua) vérifie les 21 victoires, les reprises après défaite, les objets, le refus d'achat, les soldes de 499 et 500, l'échec du don et le transfert au PC. Elle teste les deux choix de fossile avec refus, sac plein et rechargement.
- Dans Eidos, les essais par téléportation ont confirmé la présence des huit dresseurs de la Route 3 depuis le milieu du trajet, de la promeneuse, du vendeur et des deux acteurs de la Route 4 Est. Le Centre a validé l'achat. Le rez-de-chaussée a chargé ses treize acteurs. Au second sous-sol, le duel du chercheur est allé jusqu'à la victoire. Deux essais distincts ont démarré après cette victoire pour vérifier le choix du Dôme et celui du Nautile. Dans chaque cas, les deux fossiles disparaissent et le chercheur se place devant le fossile restant.
- Restent à vérifier en jeu la traversée continue depuis Argenta, chaque ligne de vue, les branches de refus ou d'inventaire plein et la restauration ultérieure du fossile.

## Fiches de référence 1G

[MtMoon1F](cartes/MtMoon1F.md) · [MtMoonB1F](cartes/MtMoonB1F.md) · [MtMoonB2F](cartes/MtMoonB2F.md) · [MtMoonPokecenter](cartes/MtMoonPokecenter.md) · [Route3](cartes/Route3.md) · [Route4](cartes/Route4.md)
