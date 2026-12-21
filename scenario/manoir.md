# Manoir de Cramois’Île

[Progression](progression.md) · [Île et arène](cramois-ile.md) · [Scénario Lua](../mods/kanto/mansion.lua)

## Parcours

Les coordonnées sont locales à chaque étage. Les plans sont originaux. Les escaliers latéraux utilisent les transitions natives.

| Plan | Trajet vers la clé |
| --- | --- |
| [735 · Rez-de-chaussée](../maps/plans/manoir-735.json) | Entrer par 726, porte 3. Appuyer sur la statue en (11,20). Traverser en (13,18). Monter vers la droite en (17,8). |
| [736 · Premier étage](../maps/plans/manoir-736.json) | Éteindre les statues en (12,12) pour passer en (15,14), ou garder les yeux allumés et passer en (15,23). Monter en (23,8). |
| [737 · Deuxième étage](../maps/plans/manoir-737.json) | Allumer les yeux en (9,16) si nécessaire. Traverser en (11,18). Sur la ligne 23, sauter par la grande brèche (x 9 à 12) pour atterrir en 735 (23,19). La petite (x 19 à 20) ramène en 736 (21,24). |
| [738 · Sous-sol](../maps/plans/manoir-738.json) | Depuis le couloir est du RDC, descendre vers la gauche en (23,8). Éteindre en (10,15), passer en (12,17), rallumer en (15,20), traverser en (18,22). Prendre la clé en (23,21). |

- Les neuf statues commandent les six grilles. Les statues supplémentaires permettent de revenir après un changement de circuit.
- Remonter par (7,8). Dans le couloir du RDC, tirer le verrou depuis (21,24). Sortir au sud avec ou sans clé. Le retour sur l’île efface uniquement `mansionSwitch` et `mansionLatch` pour ce scénario.
- La clé utilise `items.secretKey` (661), copie de la Basement Key (476). Le sac plein laisse la capsule en place. Une clé déjà présente ne donne pas de doublon. Le ramassage enregistre `gotSecretKey`. L’arène vérifie le sac.
- Les neuf autres capsules donnent Corde Sortie, Carbone, Calcium, Potion Max, Fer, Super Bonbon, Guérison, CT14 Blizzard et CT22 Lance-Soleil. Les CT sont natives de Noir. Fouiller les plantes du RDC (6,24), du deuxième étage (6,14) et du sous-sol (6,12) pour une Pierre Lune, un Rappel Max et un second Super Bonbon.
- Les six dresseurs voient deux cases vers le sud. Une défaite autorise une nouvelle tentative. Les groupes reprennent les espèces et niveaux de Rouge et Bleu. Les attaques, les noms et les dialogues anglais sont adaptés. Noir fournit les couples sprite/classe 73/52 et 61/57. Le voyou représente le cambrioleur.
- Les quatre journaux facultatifs se lisent sur les bureaux du premier étage (12,9) et (8,23), du deuxième (12,10) et du sous-sol (14,25). Les textes anglais sont originaux.

## Références locales

- Révisions de [progression](progression.md). Aucun plan externe importé.
- Dans pokered, `scripts/PokemonMansion{1F,2F,3F,B1F}.asm`, dont `PokemonMansion3FDefaultScript`, et `data/maps/objects/PokemonMansion*.asm` décrivent les chutes et les objets. Voir aussi `data/events/hidden_events.asm` et `data/trainers/parties.asm` (ScientistData 4, 12, 13 et BurglarData 7 à 9).
- Journaux dans `text/PokemonMansion2F.asm` aux labels `_PokemonMansion2FDiary1Text` et `_PokemonMansion2FDiary2Text`, puis `text/PokemonMansion3F.asm` et `text/PokemonMansionB1F.asm` aux labels `_PokemonMansion3FDiaryText` et `_PokemonMansionB1FDiaryText`. Les confirmations de chute et le verrou intérieur sont propres au mod.

## Contrôles

- `lua mods/kanto/tests/mansion.lua` simule les bascules, le refus de chute, les deux destinations, le verrou, la sauvegarde, le sac plein, les récompenses uniques, les défaites, les victoires et la rotation de côté.
- Eidos, vague 9, dossier `build-atlas/vague9/manoir/`. Les captures partent de positions préparées avec un partenaire de niveau 95 et des états de circuit choisis. Les six duels commencent de côté. Les trajets par escalier sont filmés dans les deux sens.
- Le montage court conserve un duel. L’intégrale réunit les scènes individuelles. Les deux vidéos sont muettes et à vitesse normale. Les variantes d’échec et le rechargement sont testés en Lua.
