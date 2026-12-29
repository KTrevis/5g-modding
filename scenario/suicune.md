# Suicune and the north wind

Connect Celio's network on the Sevii Islands to start the pursuit. Approach Eusine on the pier and speak to him on Route 14. At the cape, either character can start the final scene.

1. Suicune waits in view at the western bend of the Vermilion pier. It leaps off the west side and bounds across the water. Eusine points to the grassy bank on Route 14.
2. On Route 14, only Eusine is visible from the path. When the player talks to him, the camera pans to the tall grass by the fence. Suicune rises from the grass, cries, jumps over the fence and runs across the sea. Eusine directs the player across Nugget Bridge and east past Bill's cottage.
3. At Cerulean Cape on Route 25, Suicune stands still. Speak to it to challenge it at level 65. Declining, fleeing or knocking it out leaves the encounter available. After capture, only Eusine remains.

The save field `suicuneStage` advances from absent to 1 (Route 14), 2 (cape), 3 (challenge) and 4 (caught). The first two stops retain Eusine's directions until the next sighting.

Older saves keep the starter-dependent slots for Raikou and Entei. An uncaught Suicune leaves the roaming map and starts the pursuit in Vermilion. The fixed encounter reuses its saved IVs when available. It starts healthy with a newly generated personality and nature. A recorded capture skips the pursuit and prevents a duplicate.
