# Route 1

- **Interaction facultative** — `scripts/Route1.asm` → `Route1Youngster1Text`. Le PNJ propose une Potion. Cette interaction ne conditionne pas le [colis](jadielle.md#boutique).
- **Anglais** — `text/Route1.asm` → [`_Route1Youngster1MartSampleText`](cartes/Route1.md#route1youngster1martsampletext), [`_Route1Youngster1GotPotionText`](cartes/Route1.md#route1youngster1gotpotiontext), [`_Route1Youngster1AlsoGotPokeballsText`](cartes/Route1.md#route1youngster1alsogotpokeballstext).
- **Cas limite 1G** — La routine utilise `CheckAndSetEvent EVENT_GOT_POTION_SAMPLE` avant `GiveItem`. Vérifier le comportement du sac plein avant de choisir celui du mod.
- **À contrôler en 5G** — Repérer le PNJ à partir de `data/maps/objects/Route1.asm` et `data/maps/Route1/map.json`. Tester le premier contact, le refus faute de place et la seconde interaction après sauvegarde.

## Fiches de référence 1G

[Route1](cartes/Route1.md)

## Promenades dans Kanto

- Dans `data/maps/objects/Route1.asm`, le vendeur marche verticalement et le garçon près des rebords marche horizontalement. [Le script de la route](../mods/kanto/viridian.lua) limite leurs déplacements à une case de part et d’autre de leur point de départ.
- La [capture du vendeur](../build-atlas/vague-tech/terrain/route.mp4) montre sa marche, le dialogue de côté, le don de la Potion et la reprise de son trajet. La simulation [viridian.lua](../mods/kanto/tests/viridian.lua) contrôle le sac plein et le don unique.
