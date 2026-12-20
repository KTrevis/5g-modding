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

## Fiches de référence 1G

[MtMoon1F](cartes/MtMoon1F.md) · [MtMoonB1F](cartes/MtMoonB1F.md) · [MtMoonB2F](cartes/MtMoonB2F.md) · [MtMoonPokecenter](cartes/MtMoonPokecenter.md) · [Route3](cartes/Route3.md) · [Route4](cartes/Route4.md)
