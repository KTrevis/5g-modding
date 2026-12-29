# Publier Kanto

Lancer `./deploy` à la racine du dépôt. Utiliser les flèches et Entrée pour
choisir le jeu, le [relais Metaxy](../metaxy/DEPLOIEMENT.md) ou une préparation
locale. Espace coche ou décoche un mod. Vérifier le récapitulatif avant
de confirmer. Les deux services utilisent le même VPS.

## Launcher release notes

Before publishing the game, use the [Kanto changelog skill](../.agents/skills/kanto-changelog/SKILL.md)
to compare the planned release with the live version. Write the notes in English.
Run `./deploy changelog` to verify the public manifest with the channel key and
show the release version, mod commit, selected mods and notes. This command is read-only.

To add a page manually, run `python3 updates/changelog.py` with one to three
quoted English sentences of up to 56 characters each. With no arguments the
command validates and prints the [history](changelog.json). Keep this file
in Git. An empty list clears the launcher notes on the next game update.
Manual deployments use the file directly. Reports-only updates preserve the live notes.

The launcher shows the latest page after sync and before play. Players can
browse up to five pages by mouse, touch or keyboard. The installed signed
manifest also supplies notes offline. The launcher hides the panel when
there are no notes. Windows, macOS, Linux and Android need a launcher build
with this feature. Later notes ship through `./deploy game`.

## Première publication

1. Sur le poste macOS ou Linux, installer Python 3.11 ou plus récent, pip et
   OpenSSH. Le premier lancement installe Rich, Questionary et cryptography dans
   le cache utilisateur. La compilation Windows utilise aussi Zig et Rust.
2. Sur le VPS Linux, prévoir Docker, Compose v2 avec `--wait`, tar, flock et
   sha256sum. Le compte SSH doit pouvoir utiliser Docker sans sudo.
3. Choisir **Game** ou **Metaxy**. Vérifier ou modifier la cible et le port SSH
   préremplis. Laisser le port vide pour utiliser la configuration OpenSSH.
   Dès la confirmation, le script enregistre les réglages communs dans
   `~/.config/kanto-deploy/vps.json`. Le relais écoute sur 4141 et les mises à
   jour sur 8080. Le script ne change pas le pare-feu. Vérifier les deux adresses
   dans le récapitulatif.
4. Choisir **Game** puis les mods à publier. Le script publie
   les fichiers Lua, bibliothèques, tables de données et maps à partir des sources
   locales, y compris les changements non commités. Aucun ZIP Windows requis.
5. Pour générer un premier client Windows, choisir **Local build** et activer
   Windows dans la liste des plateformes. Le CLI compile le moteur et les outils
   depuis le dépôt. Distribuer le ZIP produit par un canal de confiance.
   Fermer le jeu et extraire le nouveau ZIP dans le même dossier parent.
   Conserver `profile/`, `extract/` et `heartgold/`. Le lancement reste `eidos.exe`.
6. Sauvegarder la clé privée `~/.config/kanto-deploy/signing.key` hors ligne.
   Elle reste sur le poste de publication. Les clients et le serveur doivent
   garder la même clé de publication. Pour changer de poste, transférer la clé
   avant de relancer le script. Changer la clé publique ou l’URL intégrée
   nécessite de reconfigurer les clients.

Le serveur conserve les archives dans `~/.kanto-updates/public/`. Le projet
Compose s’appelle `kanto-updates`. Sur le VPS, exécuter
`cd ~/.kanto-updates && docker compose -p kanto-updates ps` pour voir son état.
Le projet `metaxy` et son volume de mondes sont indépendants.

## Préférences SSH

Le CLI enregistre la cible, le port et les mods dans `~/.config/kanto-deploy/vps.json`
avec accès réservé au propriétaire. Une compilation locale conserve la cible
du VPS. Annuler avant confirmation conserve les réglages précédents.

Sur macOS, en terminal interactif, le CLI utilise le trousseau pour les mots
de passe SSH classiques (service `Kanto Deploy SSH`). Si le mot de passe est
refusé, saisir le nouveau à la demande suivante. Les demandes de confirmation
et les codes temporaires restent manuels. Les clés SSH restent gérées par
OpenSSH. Le CLI respecte tout réglage existant de `SSH_ASKPASS` ou
`SSH_ASKPASS_REQUIRE`. Sous Linux, utiliser l’agent SSH habituel.

## Portée de Game

Les cinq plateformes lisent le même manifeste signé (format 3, API 7).
Le client Rust vérifie la signature avant de sélectionner ses paquets.
Windows utilise `engine`, `windows_ui`, `windows_bootstrap` et `windows_assets`.
macOS et Linux choisissent leur application dans `desktop`. Android utilise
`android`. Les mods et les maps sont communs.

### Compatibilité du moteur

Dans [engine.json](engine.json), `current` indique la génération du moteur
compilé. Incrémenter ce nombre pour une nouvelle capacité native. Augmenter
`minimum` seulement quand le contenu exige cette capacité. Les deux valeurs
commencent à 1. Le numéro de build mobile reste indépendant.

Le manifeste signé contient `min_engine`. Un client trop ancien garde son
contenu installé et inscrit le motif dans `tools/update.log`. Sur Mac, Linux et Android,
le client cherche d’abord une application à jour. Windows installe le moteur
et le contenu dans la même transaction. Si le moteur Windows conservé sur
le serveur est trop ancien, la publication exige de le reconstruire.
Distribuer les applications mobiles compatibles avant de relever le minimum.

### Windows upgrade from engine 5

Include Windows in the first engine 6 deployment. The publisher keeps two
independently signed releases in the same response. The outer release retains
the last two-ROM mods and maps and updates the Windows runtime, launcher and
bootstrap. Keep those package ZIPs available for players who skip releases.
The Windows process must exit before the new launcher can take over.

On restart, the new launcher checks the existing Black and HeartGold imports
and asks for Black 2 or White 2 if missing. Engine 6 reads the signed
`engine6` entry from the network and commits it after the required import.
The installed state always describes the outer release until that commit.
Content-only and reports-only publications retain the upgrade path.

### Ajouter un jeu Nintendo DS obligatoire

Kanto requires Black or White (EN, FR, DE, IT, ES), Japanese HeartGold or SoulSilver
(IPKJ/IPGJ), and Black 2 or White 2 (EN, FR, DE, IT, ES). [roms.json](roms.json) declares additional
mandatory cartridges. For unattended imports, set `KANTO_ROM_BLACK2` to the
Black 2 or White 2 .nds path. The stable `black2` descriptor covers both
games. The client checks the header and the required PWT data. It stores all
NitroFS files by ID in `roms/black2.nitro` with a SHA-256 trailer. A complete
legacy Black 2 cache remains valid. A profile with only the old PWT archive
needs one more import. The picker can then release the original ROM. HGSS checks the archives used by the
conversion recipes. Unrelated edits and removed trailing padding are accepted.

Distribuer le moteur 4 et son lanceur sur Windows, Android, macOS et Linux
avant de publier la première exigence. Sur Windows, laisser le lanceur se
remplacer à la fermeture puis relancer le jeu. Les anciens programmes de
démarrage ne savent pas demander une troisième ROM.

1. Lire une copie locale de référence avec le script ci-dessous. Le nom
   `demo` est un identifiant stable, en minuscules sans espaces. Le dernier
   argument indique au joueur le titre, la région et la version à choisir.

   ```sh
   python3 updates/roms.py --add /chemin/jeu.nds demo "Jeu de démonstration - Europe"
   ```

2. Vérifier la nouvelle entrée dans [roms.json](roms.json). Seuls le titre,
   l’identifiant, le code de jeu, la taille et les empreintes SHA-256 sont
   enregistrés. Pour changer la version acceptée, remplacer l’entrée avec
   le résultat de la commande sans `--add`.
3. Dans [recipes.json](generators/recipes.json), utiliser une entrée comme
   `rom/demo/42` pour lire le fichier NitroFS numéro 42. Le numéro désigne
   le fichier dans la FAT du jeu, pas un membre interne de NARC. La ROM
   est obligatoire même si aucun générateur ne la lit encore.
4. Publier avec `./deploy game`. Le serveur reçoit le manifeste signé et
   les programmes. Garder les ROM et les extractions hors du dépôt.

Other descriptors require a complete ROM of at most 512 MiB. Il conserve les
fichiers NitroFS par numéro dans `roms/<sha256>.nitro`. Il vérifie ce cache
au démarrage. Changer les fichiers utilisés par les programmes ne nécessite
pas un nouvel import. Une modification de la ROM exigée ou un cache corrompu
déclenche une nouvelle demande. En mode sans fenêtre, fournir un chemin
local avec `KANTO_ROM_DEMO` pour l’identifiant `demo`.

Le joueur doit fournir chaque ROM avant de pouvoir lancer le jeu. Annuler
ferme le lanceur. La dernière exigence signée reçue est conservée dans
`tools/required-release.json` pendant l’attente, y compris hors connexion.
Un client qui n’a jamais reçu la publication ne peut pas la connaître.
Pour retirer une exigence, supprimer aussi les recettes qui utilisent cet
identifiant et publier une nouvelle révision. Le cache local reste intact.

### Génération des ressources sur le client

Kanto requires engine 6 for signed portrait selectors and full sequel imports. Distribuer une première fois les applications
compatibles pour Windows, macOS, Linux et Android. Ensuite, `./deploy game`
compile les programmes de [generators](generators/) avec le SDK WASI d’Eidos.
L’archive `maps` signée contient les modules WebAssembly, les paramètres et les
illustrations originales GLB et PNG. Cette commande ne lance aucun convertisseur
HeartGold. Elle continue à publier les cartes Kenon et les autres fichiers
créés par les auteurs du mod.

Pour changer les emplacements vides de la pochette, modifier
[holes.c](generators/holes.c) pour la carte à un écran ou
[plate.c](generators/plate.c) pour la plaque DS. Publier avec `./deploy game`.
Le client régénère les silhouettes à partir du maillage ou des tuiles.
Il conserve les fichiers dont les entrées, le programme et la taille limite
sont inchangés. Les anciens fichiers de développement dans `mods/kanto`
restent utilisables avec le lanceur local.

- [recipes.json](generators/recipes.json) lists operations in dependency order.
  Inputs come from the package (`art/`), the IPKJ NitroFS
  cache (`raw/`), Black or White (`black/data/`), the HGSS library (`library/`),
  Black 2 or White 2 (`rom/black2/<file ID>`), Kanto (`base/`) or previous
  operations (`generated/`). All three imports retain the complete NitroFS
  data locally. New signed recipes can select other files without a new import.
  For [PWT portraits](generators/pwt.c), pass `u32/<member ID>` as a
  little-endian selector before `rom/black2/418`.
  Une opération peut produire une ressource de taille variable. Le champ
  facultatif `sha256` impose une empreinte de sortie. Il est obligatoire
  pour la table Lua du diplôme, générée par [diploma.c](generators/diploma.c)
  à partir de l’archive locale de Noir `a/2/0/1`.
- [groups.json](generators/groups.json) associe les neuf familles de
  conversion à leurs programmes. Pour modifier un membre existant à taille
  constante, sélectionner son programme et déclarer son chemin dans
  [outputs.json](generators/outputs.json) avec la valeur `null` ou son SHA-256.
  Le programme reçoit les archives locales concaténées puis le correctif
  embarqué, vide pour une copie. Les autres membres gardent leurs empreintes
  d’origine. Le client réutilise les groupes sans sortie demandée.
  Les trois tables Lua du casino sont toujours générées et vérifiées par
  empreinte dans `mods/kanto/generated/`. Les fichiers du même nom dans le
  dépôt assurent la compatibilité avec le lancement local et la transition
  entre deux versions du lanceur Windows.
- Chaque programme exporte `generate(input, size, output, capacity)` et
  renvoie le nombre d’octets produits. Chaque entrée commence par sa longueur
  sur 32 bits en petit-boutiste et se termine sur un multiple de quatre octets.
  Le moteur interdit les imports WASI, limite la mémoire linéaire à 64 Mio
  et impose un budget d’exécution. Une erreur annule la mise à jour avant
  le remplacement des fichiers.
- A program is a C file or a Rust library. The [champion](generators/champion/)
  folder builds the Champion's room with Kenon's own code
  ([champion.rs](../kenon/core/src/champion.rs)). Install its target with
  `rustup target add wasm32-unknown-unknown`. Its allocator starts after the
  output buffer because the client writes the inputs from `__heap_base`. After
  a change, run `./kenon-map sync`, then copy the hashes from `kenon-map.json`
  to `recipes.json`. The tests reject any difference between Kenon, the plan
  and the program.
- The [station generator](generators/station/) builds the hall, platform,
  shared texture bank and two furniture files. The collision masks come
  from the two Saffron plans at build time. The [shared model code](../kenon/core/src/station.rs)
  combines the closed train of field block 264 with the glass roof of
  boarding scene 0. The same generator builds Mt. Moon Square and its shop
  from HGSS blocks 393, 394 and 234, including the pond reflection, the animated
  shop door and the stairs. It copies Like Mail to the new Heart Mail slot 678.
  Both Rust generators use [the same ABI](generators/wasm.rs).
- Le cache se trouve dans `tools/generated` et son index dans
  `tools/generation.json`. Le jeu charge les correctifs explicites de modèles
  en dernier. Les sources ROM et les sauvegardes ne sont jamais des destinations.

Le socle d’import natif conserve ses deux recettes de référence. Les scripts
Python qui les fabriquent et le compilateur de cartes Kenon restent des outils
de développement. Une modification de ces scripts ne devient pas automatiquement
un programme WebAssembly. Pour changer le résultat à distance, implémenter la
transformation dans un programme de génération.

### Pokémon accompagnateurs

Le mod `followers` est coché par défaut pour une nouvelle sélection. Si le
lanceur a mémorisé une sélection, cocher `followers` dans **Mods**.
L'option Better Shinies de QoL personnalise les couleurs après redémarrage. Le paquet signé inclut les PNG déclarés
dans la table overworld, les crédits et les licences. Les sources de travail
et les aperçus locaux restent exclus.

Les versions avec `followers` exigent le moteur 2. Le client de génération 1
refuse les PNG dans un mod avant de vérifier la mise à jour de l’application.
Pour une migration, distribuer d’abord les clients de génération 2 avec
`followers` décoché, puis activer le mod. Les joueurs encore sur la génération
1 après cette activation devront installer le nouveau client manuellement.

### Classes de dresseurs ajoutées

Le mod `kanto` déclare ses dresseurs dans `trainer_classes.txt` et exige le
moteur 5 pour les emblèmes des classes Rocket. Un client plus ancien garde son contenu installé.

### Publier les applications à distance

Les builds Kanto Windows, macOS, Linux et Android intègrent systématiquement
la mise à jour signée, GlitchTip et le choix de confidentialité du joueur.
Le build vérifie le canal de mise à jour, la configuration GlitchTip et la
présence du code correspondant dans les binaires. Les réglages du manifeste
signé et le consentement du joueur restent prioritaires pour les envois.

Pour les clients Android de test, choisir une des commandes suivantes.

```sh
./deploy game --platform all --android-debug
./deploy game --platform android --android-debug
./deploy game --platform windows --platform macos --platform linux
```

Avec **Game**, `all` désigne Windows, macOS, Linux et Android. Un certificat
de distribution Android exige de retirer `--android-debug` et de configurer
le keystore. La commande locale `build` reste distincte de la publication.
Omettre une plateforme conserve sa dernière version sur le serveur.
`./deploy game` seul actualise le contenu. Les maps restent dans une seule archive.
`--windows-engine` reste un alias pour `--platform windows`.

Sur Mac, la publication cible l’architecture du binaire compilé (arm64 ou x86_64).
Linux cible l’AppImage x86_64. Le client vérifie le manifeste signé, la taille,
le SHA-256 et les chemins, puis la signature locale du bundle Mac ou l’en-tête de
l’AppImage. Installer l’application dans un dossier accessible en écriture.
Le système de fichiers doit accepter l’échange atomique de deux chemins.
Sur Linux, lancer l’AppImage directement. Un exécutable extrait ne se remplace pas.

Le jeu en cours garde son contenu. Relancer l’application pour utiliser la nouvelle
version. En cas d’échec, consulter `tools/desktop-update.log` et `tools/update.log`.
Le client conserve une seule version précédente par application dans
`.kanto-previous-<nom de l’application>`. Pour la restaurer, fermer le jeu
et remettre cette copie à son emplacement hors ligne. Corriger la publication
avant de se reconnecter. Ne pas stocker de fichiers dans ce dossier.

### Installation Windows

Ouvrir `eidos.exe`, seul fichier à la racine
du ZIP décompressé. Le lanceur met à jour puis démarre `tools/game.exe`.
SDL reste à côté du moteur dans `tools/`.

### Mise à jour du lanceur natif Windows

Les ZIP Windows ne contiennent ni Python ni Kenon. La DLL embarque les deux recettes de conversion
et les manifestes d’import. Elle restaure les fichiers nécessaires au programme
de démarrage dans `tools/` avant la synchronisation.

Lancer `./deploy game --windows-engine` pour publier les changements.
Le paquet `windows_ui` contient uniquement `launcher.dll`, sa copie de
`SDL3.dll`, `home.png`, `setup.png` et `buttons.png` dans `tools/ui/`.
Le ZIP initial reprend ces cinq fichiers du même paquet signé.
Vérifier les images avant publication, y compris les [écrans locaux](#écrans-du-lanceur).

Une fois les imports vérifiés, le client télécharge le paquet modifié dans
`tools/launcher-next.zip` pendant la mise à jour normale. Le changement
prend effet au lancement suivant, même hors ligne. Avant de charger la DLL,
`eidos.exe` vérifie la signature du manifeste installé, la liste des fichiers,
la taille et le SHA-256 du paquet. Il conserve les fichiers précédents dans
`tools/.trial` jusqu’au retour normal du lanceur. La synchronisation des mods
utilise un journal distinct dans `tools/.pending`.

Si le chargement échoue, le client restaure les cinq fichiers et réessaie
avec le lanceur précédent. Un échec d’initialisation ou un arrêt pendant le lancement
déclenche la restauration au démarrage suivant. Consulter `tools/launcher.log`
en cas d’échec. Une archive en attente corrompue est téléchargée à nouveau
à la prochaine révision publiée. Après un échec de chargement, publier un
paquet corrigé avec une empreinte différente pour éviter une boucle d’essais.
Le retour automatique du lanceur s’arrête quand `kanto_launch` rend la main
après sélection de **Play** ou fermeture normale. Il ne couvre pas le jeu
lancé ensuite. Conserver cette interface et sa signature C.

### Programme de démarrage Windows

Pour migrer un ancien client, fermer le jeu et remplacer une fois `eidos.exe`
à la racine par celui du nouveau ZIP. Conserver le répertoire `tools`, le
profil et les imports. Les nouveaux ZIP intègrent déjà cette capacité.

`./deploy game --platform windows` publie également le programme de démarrage,
les banques audio ajoutées par les mods et les réglages par défaut. Les
fichiers issus des ROM et les réglages personnels restent locaux.
Le programme garde le verrou de lancement pendant le remplacement. Une copie
du programme actuel attend sa fermeture, vérifie le manifeste signé et
`tools/bootstrap-next.zip`, puis remplace `eidos.exe`. En cas de problème,
consulter `tools/bootstrap.log`. Pour restaurer le programme précédent,
fermer le jeu et recopier `tools/bootstrap-previous.exe` à la racine sous
le nom `eidos.exe`.

### Maps

Avec le mod `kanto`, le manifeste contient un paquet `maps` d’environ 8 Mo. Il
regroupe nos fichiers de `mods/kanto/a` et les images du mod, y compris les
nouveaux fichiers non commités. Le client le télécharge en entier dès qu’un
fichier change et l’installe avec les scripts. Les clients construits avant la
prise en charge des maps ignorent ce paquet et reçoivent toujours les scripts.
Reconstruire et redistribuer les cinq clients une fois pour l’activer.

Les fichiers convertis depuis HeartGold (listes `heartgold.sha256` et
`packs.sha256`) restent chez le joueur. Les correctifs ci-dessous permettent
de modifier les ressources déjà importées. Les mods peuvent référencer les
ressources de la bibliothèque sans changer le client. Ajouter un format de
conversion ou changer le moteur demande encore une nouvelle version.
Une map retirée du paquet reste sur disque, sauf les anciennes copies connues qui masquaient le contenu de Noir. Un correctif retiré cesse de
s’appliquer.

### Modifier un modèle HeartGold déjà importé

1. Lancer `./game-assets prepare`. Garder les recettes, les plans de référence
   et `assets/heartgold/packs.sha256` de la version distribuée. Travailler
   sur une copie locale du modèle, hors du cache partagé.
2. Compiler une variante dans un dossier neuf avec Kenon. Pour modifier un
   modèle seul, copier la ressource retouchée au même chemin dans une copie
   privée de l’arborescence des ressources. Par exemple, depuis la racine :

```sh
essai=$(mktemp -d)
mkdir -p "$essai/worktree/assets/models" "$essai/worktree/kenon/core/src/bin/kenon-map"
cp -R assets/models/hgss "$essai/worktree/assets/models/"
cp -R kenon/core/src/bin/kenon-map/hgss "$essai/worktree/kenon/core/src/bin/kenon-map/"
# Retoucher la copie dans "$essai/worktree/assets/models/hgss/".
DATA="$PWD/extract/black/raw" KENON_ROM_ASSETS="$essai/worktree" ./kenon-map compile maps/plans "$essai/sortie"
python3 updates/model_patches.py "$essai/sortie/mod"
```

3. Vérifier les fichiers `.delta` produits dans `assets/heartgold/map-patches/`.
   La commande remplace le jeu complet de correctifs. Elle compare chaque
   membre compilé avec l’import de référence et vérifie le résultat BSDiff.
   Elle couvre les blocs de terrain, les bâtiments, leurs textures et les sprites compilés. Pour
   annuler une modification, rétablir la source et régénérer les différences.
   Si plusieurs modèles partagent un membre, leur correctif est commun.
   Ne pas lancer `./kenon-map sync` sur la variante, car il changerait la base.
4. Versionner uniquement les correctifs et les sources propres au projet.
   Publier avec **Game**. Un seul ZIP `maps` contient les différences et les
   maps. Toute modification d’un correctif entraîne le téléchargement du ZIP
   complet. Un client Windows neuf reçoit aussi les différences dans son ZIP.

Le client vérifie les empreintes des membres importés, des correctifs et des
résultats avant de valider la mise à jour. Une base incompatible empêche
l’installation de la nouvelle version. Le client conserve la précédente et
écrit l’erreur dans `tools/update.log`. Au lancement, il reconstruit les
membres actifs dans `tools/hgss-models/` et monte ce répertoire après
Kanto et sa bibliothèque HGSS. Eidos sélectionne ainsi le membre modifié. Le modèle d’origine et la
bibliothèque brute restent intacts. Une installation complète fonctionne
aussi sans cache brut. Une variante propre à une ville demande un membre ou
un emplacement distinct dans les plans Kenon.

### Modifier les ressources de la bibliothèque

Pour exporter une référence locale dans un répertoire temporaire, exécuter
les commandes suivantes à la racine du dépôt.

```sh
./game-assets prepare
python_hg=$(python3 -c 'from assets.heartgold.cache import python; print(python())')
work=$(mktemp -d)
"$python_hg" updates/hgss_library.py "$work/hgss.zip" "$work/HGSS"
mkdir -p "$work/edits/hgss/overworld"
cp "$work/HGSS/hgss/overworld/165.png" "$work/edits/hgss/overworld/"
# Retoucher la copie. Conserver son format et ses dimensions.
python3 updates/model_patches.py --assets "$work/edits"
```

Le dossier des retouches contient seulement les fichiers à modifier, avec
leurs chemins relatifs. La commande remplace tous les correctifs de
`assets/heartgold/asset-patches/`. Retirer un fichier des retouches et
relancer la commande pour annuler son correctif. Les correctifs des packs
Kenon restent indépendants. Vérifier les changements avant de publier **Game**.

Les chemins acceptés couvrent les images `hgss/overworld/`, les membres
`hgss/battle/` et `hgss/vs/`, les conteneurs `hgss/3d/` et les portraits
Kanto importés dans `a/0/7/2/` et `a/1/8/0/`. Un modèle incorporé à une map
exige aussi la recompilation de son pack. Publier les réglages audio avec
`mods/kanto/wb_sound_data.sdat/hgss.txt`. Seuls les réglages et les différences
rejoignent le ZIP unique des maps. Ne jamais ajouter la bibliothèque au dépôt.

## Construire les clients

Choisir **Local build** puis sélectionner les plateformes avec Espace.
Vérifier que l’URL est accessible depuis les appareils avant de compiler.
Une adresse de boucle locale pointe vers l’appareil lui-même.
Le fichier `~/.config/kanto-deploy/channel.json` contient l’URL et la clé publique.

Pour les cinq cibles sur un Mac Apple Silicon, installer Rust avec Cargo,
Xcode, CMake, Ninja, SDL3, le JDK et les SDK et NDK Android. Linux demande Docker
et les outils du module (CMake et Ninja). La compilation
appelle `./game-assets prepare` pour préparer les ressources locales.
Le premier build télécharge les outils et dépendances de compilation. Prévoir plusieurs Go libres.

```sh
rustup target add x86_64-pc-windows-gnu aarch64-linux-android aarch64-apple-ios
./deploy build --platform all
```

Répéter `--platform` pour un sous-ensemble. Les cinq cibles
partagent une compilation du module WebAssembly. Le dossier de build par
défaut est `~/.config/kanto-deploy/build`. Les autres worktrees disposent de sous-dossiers distincts.

- Windows x64 produit `~/Downloads/Kanto-Windows-x64.zip` avec `./deploy build --platform windows`.
- macOS produit `eidos/Eidos.app` dans le dossier de build avec SDL3 intégrée.
  La signature locale permet les tests. Pour distribuer l’application hors de ce Mac,
  prévoir la signature Developer ID et la notarisation.
- Linux x86_64 produit `linux/Kanto-Linux-x86_64.AppImage` dans le dossier de build
  avec `./deploy build --platform linux`. Le moteur est compilé dans un conteneur
  Ubuntu 22.04. Il faut glibc 2.35 ou plus récent pour jouer. Rendre le fichier
  exécutable avec `chmod +x`, puis l’ouvrir. SDL3 et les outils téléchargés
  restent dans le volume Docker `eidos-linux-cache`.
- Android ARM64 produit un APK signé dans
  `eidos/android/app/build/outputs/apk/debug/` ou `release/` selon la clé.
- iOS ARM64 produit `ios/eidos.app` dans le dossier de build. Signer pour installer.

### Android ARM64

Installer une fois le client qui sait traiter les mises à jour signées
(build 301 ou ultérieur). `./deploy build --platform android` utilise le
keystore configuré ou la clé locale de débogage pour les tests. Une publication
avec cette dernière demande explicitement `--android-debug`. Les APK de test
ne conviennent pas à la distribution publique.

Le numéro progresse automatiquement à partir de 302. Le dernier numéro et
les empreintes des certificats de test et de distribution sont conservés dans
`android-build.json` sous `KANTO_DEPLOY_HOME` pour tous les worktrees de cette
machine. Sur un autre poste, utiliser `--mobile-build N` avec un numéro supérieur
à ceux déjà distribués. Conserver la même clé de signature. Un build local
n’envoie rien au VPS.

Au lancement, le client vérifie le manifeste, le certificat annoncé et le
numéro de version avant le téléchargement. Il vérifie ensuite la taille et
le SHA-256 de l’archive, le nom du paquet, le numéro et le certificat de
l’APK. Seul cet APK privé est accessible en lecture par l’installateur.
Android demande la confirmation du joueur et peut lui proposer d’autoriser
cette source. Si le joueur annule, le client garde le jeu installé et
réutilise l’archive vérifiée à la prochaine synchronisation. Consulter
`tools/android-update.log` en cas d’échec. La publication refuse un changement
de certificat ou un numéro inférieur ou égal au numéro publié.

Pour une distribution signée, configurer `EIDOS_KEYSTORE`,
`EIDOS_KEYSTORE_PASSWORD`, `EIDOS_KEY_ALIAS` et, si nécessaire,
`EIDOS_KEY_PASSWORD`. Le CLI vérifie l’APK avec les outils du SDK Android.
Il ne publie rien sur les stores.

### iOS

Le build local `./deploy build --platform ios --mobile-build 301` renseigne
`CFBundleVersion`. Signer l’application avec le profil de distribution
approprié et utiliser le canal habituel de la plateforme.

### Écrans du lanceur

The launcher uses the three-column [setup artwork](../assets/heartgold/README.md)
from `~/.config/kanto-deploy/ui/setup-pairs.png` and the existing private
`home.png`. Old two-column setup images are ignored. Builds without private
artwork use the built-in text theme. Le déploiement avec `--windows-engine`
les envoie aux joueurs Windows. Les autres plateformes conservent le thème
du build.

### Première installation sur macOS, Linux, Android et iOS

Open Eidos and select two uncompressed `.nds` files in either order.
Use Black or White in English, French, German, Italian or Spanish,
plus Japanese HeartGold (IPKJ).
On mobile, select local files in the system picker. Cancelling the second
import preserves the first. After both imports and the update check, select
**Play**. The launcher dims and displays **Loading...** during startup.
The first launch works offline with the signed mods bundled in the app.

Chaque appareil importe ses propres ressources. Sur Mac, le dossier Kanto
se trouve dans le répertoire de préférences SDL d’Eidos, sous Linux dans
`~/.local/share/eidos/eidos/Kanto`. Pour le déplacer, définir `EIDOS_KANTO_DIR`.
Sur iOS, le dossier Kanto se trouve dans les
Documents de l’application. Sur Android, Eidos utilise `Documents/eidos/Kanto`
si le stockage partagé est accessible, sinon son dossier privé.

### Mods officiels et personnels

Dans le dossier Kanto du joueur, le lanceur installe les mods officiels dans
`.mods/`. Le dossier `mods/` accueille les ajouts personnels. Par exemple,
décompresser un mod de confiance dans `mods/mon-mod/` avec son fichier
`eidos_mod.json`, puis relancer le jeu. Sur Android avec accès partagé,
le chemin est `Documents/eidos/Kanto/mods/mon-mod/`. Les mods locaux peuvent
exécuter du code. Ils ne sont pas signés par le serveur.

Au démarrage, le lanceur ajoute les dossiers personnels par ordre de nom
en respectant les dépendances. Les dossiers cachés et les liens symboliques
sont ignorés. Pour désactiver un mod, déplacer son dossier hors de `mods/`.
En cas de conflit de dossier ou d'identifiant, la version officielle reste
prioritaire. Consulter `tools/personal-mods.log` pour les doublons, les
dépendances manquantes et les limites du lanceur.

La première migration déplace les fichiers suivis par l'ancien manifeste
signé, y compris les modifications faites directement dans un mod officiel.
Elle conserve les fichiers personnels supplémentaires et ne remplace pas
un fichier déjà installé dans `.mods/`. Les mises à jour suivantes ne
suppriment que les fichiers gérés dans `.mods/` et les caches du lanceur.
Le profil et ses sauvegardes restent séparés. Le dépôt et les archives
signées gardent leurs chemins `mods/` pour les anciens clients. Cette
séparation nécessite une mise à jour du lanceur.

### Bibliothèque HeartGold des cinq clients Kanto

Au premier import de HeartGold japonais IPKJ, le client vérifie la ROM et
extrait les 511 fichiers NitroFS dans `heartgold/ipkj-v1/` à la racine de Kanto.
Prévoir environ 122 Mio en plus des sorties converties. Ce dossier indépendant
des mods et de l’import de Noir reste sur l’appareil. Il ne contient pas le
fichier `.nds`. Conserver ce dossier lors du remplacement du client Windows.

L’index `files.json` énumère les fichiers par identifiant NitroFS avec leur
chemin, taille et SHA-256. Dans les 308 NARC et les deux SDAT, l’identifiant
d’un membre est sa position dans `members`. Chaque paire donne le début en
octets depuis le début du fichier et la longueur. Les 56 700 membres NARC
et 4 199 entrées SDAT restent dans leurs archives. L’index livré avec le
client sert de référence pour vérifier les fichiers locaux.

Le premier lancement après extraction construit `heartgold/ipkj-v1/HGSS/`.
La recette `hgss.zip` est intégrée aux clients. Elle contient les plages des
archives à copier, les index et les différences à appliquer localement.
Les 9 611 fichiers représentent environ 57 Mio avant arrondi par le système
de fichiers. Prévoir aussi la place pour une copie temporaire lors d’une
reconstruction. Le client vérifie les empreintes à la génération. Une recette
modifiée ou un fichier manquant ou de taille incorrecte déclenche la
reconstruction depuis le cache. Supprimer le marqueur `HGSS/.complete`
pour forcer la reconstruction.

Eidos charge Kanto, puis HGSS, les ressources générées et les correctifs actifs. Consulter les guides
des [sprites et portraits](../assets/heartgold/sprite_library.md),
[modèles, textures et animations](../assets/heartgold/nitro3d.md) et
[sons](../assets/heartgold/audio_library.md). Les identifiants sont propres
à chaque archive. L’index graphique est dans `HGSS/hgss/sprites.json`.

Les deux manifestes de Kanto restent vérifiés séparément. Si une sortie
manque ou change, le client la reconstruit avec les recettes installées
et les sources locales vérifiées. Les cinq plateformes appliquent le même
correctif embarqué. Le moteur 3 peut ensuite générer des variantes avec les programmes signés.
L’indexation d’une ressource ne lui attribue pas automatiquement un ID de jeu.

Le lanceur vérifie l’index et les empreintes des fichiers sources HGSS.
Si la bibliothèque est absente, incomplète ou corrompue, il redemande la ROM
HeartGold, même si les sorties de conversion existent encore.

### Fabrication de l’importateur natif

Sur le poste de compilation, `./game-assets prepare` doit avoir accès aux
données de Noir et au cache japonais IPKJ. Le build vérifie les empreintes des
fichiers du cache avant de produire un correctif BSDiff local. L’application
lit la table des fichiers de la ROM HeartGold vérifiée, extrait la bibliothèque
puis applique le correctif aux archives NitroFS locales concernées. Les fichiers SDAT inchangés sont référencés
par position et longueur. Les deux manifestes servent à vérifier les sorties.
Eidos extracts Black or White with its C installer.

Le fichier de build `onboarding.zip` contient ce correctif, les images du
lanceur, les ressources du mod et une version signée des scripts. Il est lié
au client natif. Aucun transfert de dossier depuis un PC ni installation de
Python sur l’appareil n’est nécessaire. Les ROM et le cache restent locaux.
Pour modifier le socle d’import initial, reconstruire les applications.
Pour modifier le Lua ou nos maps, choisir **Game**.

### Vérifier la bibliothèque hors ligne

Depuis la racine, avec le cache local et les dépendances HeartGold,
tester le convertisseur portable et le module natif. Le test portable utilise
le binaire local de Kenon. Le test Rust utilise un paquet local temporaire.

```sh
./game-assets prepare
cargo build --locked --release --manifest-path kenon/Cargo.toml --target-dir kenon/target -p kenon-core --bin kenon-map
python_hg=$(python3 -c 'from assets.heartgold.cache import python; print(python())')
"$python_hg" updates/test_heartgold_library.py
work=$(mktemp -d)
"$python_hg" updates/rom_patch.py "$work/recipe.zip"
"$python_hg" updates/hgss_library.py "$work/hgss.zip"
python3 -m zipfile -c "$work/onboarding.zip" "$work/recipe.zip" "$work/hgss.zip"
KANTO_BUNDLE="$work/onboarding.zip" cargo test --locked --manifest-path updates/core/Cargo.toml --features onboarding
```

To simulate a client update, copy the public manifest, its archives and
`channel.json` into one folder. Run this test with a Python that has
`cryptography`.

```sh
KANTO_PUBLISHED="$published" KANTO_BUNDLE="$work/onboarding.zip" cargo test --locked --manifest-path updates/core/Cargo.toml --features onboarding published_client -- --ignored
```

### Vérifier le client Mac ou Linux

Run the test from the repository root with all three local cartridges.

```sh
python3 updates/test_onboarding.py /chemin/Eidos.app /chemin/Black.nds /chemin/HeartGold.nds /path/to/Black2.nds
```

Le test utilise un profil temporaire et fournit les chemins au lieu d’ouvrir les
sélecteurs système. Pour Linux, le lancer sous Linux avec le chemin de l’AppImage.
Il vérifie la signature de l’application Mac, les deux imports
et les empreintes des fichiers. Il redémarre ensuite le jeu sans les ROM.

## Publications suivantes

Relancer **Game** sans recréer le ZIP client. Le script compare les empreintes
avec celles du serveur. Il envoie les nouvelles archives par SSH, vérifie les
fichiers sur place et remplace le manifeste en dernier. Les anciennes archives
restent disponibles pour les téléchargements en cours. Leur nettoyage est manuel.

- Pour une quête, une bibliothèque Lua ou une map, modifier les sources locales.
- Pour ajouter un mod, créer `mods/<id>/eidos_mod.json` avec un point d’entrée
  Lua, `library: "lua"` ou `code: "mod.wasm"`. Compiler le module WebAssembly
  avant de le sélectionner.
- **Mods** liste tous les manifestes. Les mods de [mods.txt](mods.txt) sont
  cochés au premier lancement. Le CLI mémorise ensuite la sélection exacte
  pour **Game** et **Local build**, même si la connexion échoue. Valider avec Entrée après avoir sélectionné au
  moins un mod et toutes ses dépendances. La sélection remplace la précédente.
- Pour une nouvelle fonction native, publier les cibles de bureau concernées
  avec `./deploy game --platform …`. Redistribuer séparément l’application iOS.
- Le contenu commun comprend les maps, les scripts Lua hors tests et types, les manifestes
  des mods et les tables texte à la racine et sous `eidos/tables`. Vérifier les fichiers
  texte avant publication. Le script exclut les ROM, les archives extraites,
  les banques de sons et les sauvegardes. Le thème du lanceur Windows voyage
  dans son propre paquet signé.
- Sous Windows, publier aussi `--platform windows` pour actualiser le programme
  de démarrage, les banques audio et les réglages par défaut.
  Le lanceur, les extracteurs et les recettes suivent la DLL.

Le client vérifie la signature Ed25519 du manifeste puis la taille et le SHA-256
des archives modifiées avant d’installer la version. La révision dépend de
l’horloge du poste de publication. Chaque build local et chaque publication reçoivent automatiquement
un identifiant basé sur la date et l’heure UTC de cette révision. Pour
revenir à une version précédente, republier ses sources et son build avec une
nouvelle révision. Les sauvegardes ne sont pas migrées automatiquement.

Si le serveur est indisponible ou si une vérification échoue, le client conserve
la version locale. Consulter `tools/update.log`. En cas d’interruption pendant
la copie, le prochain lancement restaure les fichiers sauvegardés avant de
réessayer. Les modifications locales des fichiers gérés peuvent être écrasées.

## Commandes directes

Ces commandes s’exécutent sans confirmation. Sans `--mod`, le script reprend
la sélection mémorisée. Avec `--mod`, il repart des mods de base et ajoute
chaque mod indiqué. Les 19 mods de base figurent dans [mods.txt](mods.txt).
La cible SSH peut être un alias. Le script utilise le nom d’hôte résolu par
OpenSSH. Si le VPS a une autre adresse publique, préciser `--host` une fois.
Le client utilise l’hôte de son URL de mise à jour pour Metaxy. À chaque
lancement, il synchronise uniquement `relay` et `relay_port` dans la section
`[network]` de `profile/settings.ini`.

```sh
./deploy relay joueur@vps
./deploy game \
  --client ~/Downloads/Kanto-Windows-x64.zip
./deploy game --mod navdex
```

Utiliser `-p` pour changer le port SSH et `--port` pour changer celui du
service sélectionné. Après un changement de port du relais, republier le jeu
pour diffuser ce port dans le manifeste signé. Pour HTTPS, utiliser
`./deploy game --local-only --url https://jeu.example.org`
derrière un proxy. Le même nom doit aussi joindre directement Metaxy sur son
port TCP. Une nouvelle cible SSH explicite remplace le VPS mémorisé.
Une préparation locale réutilise le VPS configuré ou, à défaut, la boucle locale.

## Essai local isolé

```sh
export KANTO_DEPLOY_HOME="$(mktemp -d)"
./deploy build \
  --client /tmp/Kanto-test.zip --url http://127.0.0.1:8080
export KANTO_PUBLIC="$KANTO_DEPLOY_HOME/public"
docker compose -p kanto-local -f updates/compose.yaml up -d --wait
curl -fsS http://127.0.0.1:8080/health
./deploy build --mod navdex
PYTHONPATH="$(echo "$KANTO_DEPLOY_HOME"/cache/python-*-2)" python3 updates/test_release.py
docker compose -p kanto-local -f updates/compose.yaml down
```

L’adresse de boucle locale suppose que le client tourne sur la machine du
serveur. Pour tester depuis un autre PC, indiquer l’adresse accessible depuis
ce PC et régler `KANTO_LISTEN` sur l’interface voulue avant de démarrer Compose.

## Kanto playtest reports

Every Kanto client built with `./deploy` requires the public project DSN.
Put one unquoted `KANTO_GLITCHTIP_DSN=https://PUBLIC_KEY@glitchtip.nikev.fr/1`
line in `~/.config/kanto-deploy/glitchtip.env` (or under `KANTO_DEPLOY_HOME`).
An explicit environment variable takes priority. A missing or invalid value
stops native builds, including the Windows bootstrap. Content-only publication
does not need a DSN. The build never reads dashboard credentials.

For Kanto, use the dashboard at `https://glitchtip.nikev.fr/` and the build
DSN `https://PUBLIC_KEY@glitchtip.nikev.fr/1`. Set
`GLITCHTIP_DOMAIN=https://glitchtip.nikev.fr` and leave `BASE_PATH` unset.
Caddy redirects old dashboard links and proxies legacy envelope POSTs at
`https://mc.nikev.fr/glitch-tip/api/1/envelope/` directly to the same project.
Expose the project envelope endpoint to testers over HTTPS, suppress proxy
access logs and forwarded client IPs, and enable IP scrubbing at both
organization and project level.
Do not use the SSH tunnel's loopback URL in a distributed client.

### Change automatic reports remotely

Rebuild and redistribute clients once, including mobile apps and the Windows
bootstrap. Edit [reports.json](reports.json) and run `./deploy reports`.
This signs a new revision of the live manifest without publishing local game
content or restarting the server. Each `./deploy game` publication also
includes these settings. Clients use the latest installed settings offline.
Older manifests use the original full report. A change takes effect after
the next successful sync, including for previously queued records.

- `enabled` controls collection and upload. When disabled, pending records
  remain local until reporting resumes.
- `lua` and `freeze` include Lua errors and freezes. Set both to false for
  native faults and traps only. The sender discards excluded events.
- `location` includes the map, coordinates and current quest. History can
  also identify maps, so set `history` to 0 to omit that information.
- `context` includes game state, source revisions and history.
- `history` keeps the last 0 to 50 events in both copies of the history.

The settings filter outgoing data. They cannot change consent, redirect
uploads, execute code or collect new fields. New native capture logic and
DSN changes require a new client build.

### Player controls and data

- Choose **Allow** or **Decline** on first launch. In single-screen mode,
  open **Settings → Privacy → Automatic error reports** to change your
  choice. The `report-privacy` mod adds this control.
  Turning reports off deletes pending events. An HTTP request already in
  flight cannot be recalled.
- Report other bugs on Discord. The game has no feedback form and sends
  no screenshots or comments. The uploader discards old manual reports.
- Local crash files in `profile/crashes` can contain sensitive text. Keep
  them private. Only structured records in `profile/reports` enter the
  queue. Automatic records exclude stderr, raw Lua errors, variable values,
  user identity, ROMs and saves. They contain the signed release version and
  revision, native build ID, platform, error type, relative instruction
  addresses or Lua basenames and lines, and the last known map and position.
  The quest field identifies the first active registered quest. Scene ID and
  script basename with definition line are separate. A dash means unknown.
  Map -1 means no field sample yet. Field readiness distinguishes transitions
  from the last known position. Reports also include battle state, turn,
  last observed script opcode and offset, and the first 128 registry phases
  (0 other, 1 active, 2 rewarded). These fields are snapshots, not a replay.
- The rolling history contains at most 50 events with relative frame numbers.
  These include map changes, warps, NPC IDs, menus, encounters, moves, turns,
  story flag IDs, scene boundaries, dialogue actions and badge IDs. The queue
  never stores dialogue content, responses, script operands or typed input
  in this history. The sender validates each field. GlitchTip retains a copy
  under `extra.history` even if it drops the breadcrumbs interface.
- Sentry events use the playtest environment. Lua grouping uses source
  locations. Native grouping uses relative PCs and can change between
  builds. Freezes group by map.
- The collector keeps at most 16 completed events including one reserved
  fault slot. Each has up to 4 KiB of structured data.
  It drops the oldest entries first. The uploader runs in a worker on launch.
  The Windows bootstrap also drains after game exit.
- The sender checks consent again before each request, rejects redirects,
  persists Sentry rate limits and retries temporary failures on a later
  launch using the same event ID. A lost acknowledgement can cause an HTTP
  retry. Never rely on exactly-once network delivery.
- The watchdog monitors frame progress during field play and battles.
  It suspends checks outside gameplay, during file dialogs, debugger pauses,
  backgrounding and long scheduling gaps. A blocked process must be
  restarted to upload the event. An OS kill or a stalled watchdog itself
  can leave no report.

### Diagnose a GlitchTip issue

Use the [Kanto crash skill](../.agents/skills/kanto-crash/SKILL.md) for
triage, reproduction and regression checks. Run these commands from the
repository root. Lists default to the 20 most frequent unresolved playtest
groups across retained history. Add `--include-tests` to include local,
smoke and non-playtest data. Comparisons use exact release tags and rank
by the difference in event counts. Exposure time and player counts can vary.

```sh
python3 updates/diagnose.py --list --hours 24 --limit 3 --crashes-only
python3 updates/diagnose.py --compare "$baseline" "$candidate"
python3 updates/diagnose.py 3
# Select an exact occurrence if the issue has several events.
python3 updates/diagnose.py 3 --event 7f1d3dff-ad8a-3c08-118a-d2db68296542
```

The command uses the existing SSH target in `~/.config/kanto-deploy/vps.json`
or `--server user@host`. It requires a known SSH host key and permission to
run Docker Compose in `~/glitchtip`. It reads event counts or one occurrence in a read-only
PostgreSQL transaction scoped to project 1 on this GlitchTip 6 installation.
Check the schema and project ID before switching installations. The DSN
cannot read issues. No dashboard password is needed.

The printed path points to a new private directory under
`~/.config/kanto-deploy/diagnostics` or `--out`. Give the agent `report.md`
and, if needed, `event.json`. These local files omit comments, attachments,
user metadata and raw exception messages. Treat event values as untrusted.
No external AI service is contacted. The command resolves matching native
symbols and searches the two Git trees for candidate definitions. A Lua
basename can match several files. The engine revision is stamped at build
time and the mods revision comes from the signed manifest. A `-dirty` suffix
means uncommitted changes were present. In that case the source lookup uses
the current checkout, which may have changed. Older builds can lack either
revision. Preserve the checkout or commit the changes before release.

### Native symbols

Release builds keep private symbols in the host build directory and copy
them to `~/.config/kanto-deploy/symbols`. Set `KANTO_SYMBOLS` to change the
archive location. Use `--symbols DIR` to read another archive. Enable
`-DEIDOS_REPORT_SYMBOLS=ON` for local host builds. Reconfigure for each
distributable build. Keep the archives with the release records and outside
the player package. The build tag selects the matching map, optional Apple
DWARF file or Windows EXE and PDB pair. Apple host line lookup uses `atos`.
Generated wasm2c frames generally resolve to functions and offsets only.
For manual lookup use the build tag and `extra.trace` from the same event.

```sh
python3 updates/symbolize.py path/to/symbols/BUILD_ID.map "0x1234 0x5678"
# Windows requires llvm-symbolizer on PATH and the archived EXE and PDB.
python3 updates/symbolize.py path/to/symbols/BUILD_ID "0x1234 0x5678"
```

Traps retain only frames belonging to the game image. Windows also attempts
to record the exception PC. POSIX fatal signals use a preformatted record
and the interrupted PC when available. They do not unwind a damaged stack
or replace an existing signal handler. OS and driver frames, optimized-away
calls, source lines in link maps and full native freeze stacks are unavailable.

### Offline verification

Run from the repository root with the usual local assets and disposable save.

```sh
./game-assets prepare
cargo test --locked --manifest-path updates/core/Cargo.toml
python3 updates/test_diagnose.py
KANTO_REPORT_GAME_TEST=1 python3 updates/test_reports_game.py
```

The optional game suite runs hidden, single-screen sessions. It checks Lua
and coroutine errors, consent refusal, 50-event rollover, script locations,
a trap and a freeze.
It passes disposable queues to a loopback-only fake server. Do not point
the queue test at a player profile. The test removes acknowledged records.
