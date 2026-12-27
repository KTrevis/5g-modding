# Publier Kanto

Lancer `./deploy` à la racine du dépôt. Utiliser les flèches et Entrée pour
choisir le jeu, le [relais Metaxy](../metaxy/DEPLOIEMENT.md) ou une préparation
locale. Espace coche ou décoche un mod. Vérifier le récapitulatif avant
de confirmer. Les deux services utilisent le même VPS.

## Première publication

1. Sur le poste macOS ou Linux, installer Python 3.11 ou plus récent, pip et
   OpenSSH. Le premier lancement installe Rich, Questionary et cryptography dans
   le cache utilisateur. La fabrication du client ajoute Zig et les modules
   Windows pour le Python 3.12 embarqué.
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
   Conserver `profile/` et `extract/`. Le lancement reste `eidos.exe`.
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

Chaque publication contient un manifeste signé pour les mods communs à toutes
les plateformes (format 2, API 7). Si le serveur propose aussi le moteur Windows,
le manifeste commun est dans `shared`. L’enveloppe extérieure reste compatible
avec les clients Windows au format 1. Les clients macOS, Linux, Android et iOS
lisent uniquement le manifeste commun. Les cinq clients utilisent le même
code Rust dans `updates/core` pour vérifier, télécharger et installer les mods.
Windows exécute ce code avant de lancer le jeu. Les quatre autres plateformes
l’exécutent dans Eidos avant la découverte des mods.

Sans `--windows-engine`, le serveur conserve le dernier moteur Windows publié. Pour
actualiser le moteur et les scripts de lancement Windows en même temps que
le contenu commun, ajouter `--windows-engine`. Ouvrir `eidos.exe`, seul fichier à la racine
du ZIP décompressé. Le lanceur met à jour puis démarre `tools/game.exe`.
SDL reste à côté du moteur dans `tools/`. Les chemins internes du paquet
signé restent compatibles avec les anciens lanceurs. Pour adopter la nouvelle
organisation, extraire le nouveau ZIP dans un dossier vide puis y transférer
`profile/` et `extract/` ainsi que les ressources HeartGold déjà importées.

### Maps

Avec le mod `kanto`, le manifeste contient un paquet `maps` d’environ 8 Mo. Il
regroupe nos fichiers de `mods/kanto/a` et les images du mod, y compris les
nouveaux fichiers non commités. Le client le télécharge en entier dès qu’un
fichier change et l’installe avec les scripts. Les clients construits avant la
prise en charge des maps ignorent ce paquet et reçoivent toujours les scripts.
Reconstruire et redistribuer les cinq clients une fois pour l’activer.

Les fichiers convertis depuis HeartGold (listes `heartgold.sha256` et
`packs.sha256`) ne sont jamais publiés. Le client garde ceux de son propre
import. Si une map ou un script dépend d’une conversion modifiée ou ajoutée,
redistribuer les clients. Un fichier retiré du paquet reste chez le joueur.

## Construire les clients

Choisir **Local build** puis sélectionner les plateformes avec Espace.
Vérifier que l’URL est accessible depuis les appareils avant de compiler.
Une adresse de boucle locale pointe vers l’appareil lui-même.
Le fichier `~/.config/kanto-deploy/channel.json` contient l’URL et la clé publique.

Pour les cinq cibles sur un Mac Apple Silicon, installer Rust avec Cargo,
Xcode, CMake, Ninja, SDL3, le JDK et les SDK et NDK Android. Linux demande Docker
et les outils du module (CMake et Ninja). La compilation
appelle `./game-assets prepare` pour préparer les ressources locales.
Le premier build télécharge les outils de compilation, Python embarqué et
les dépendances Windows. Prévoir plusieurs Go libres.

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
- Android ARM64 produit un APK de débogage dans
  `eidos/android/app/build/outputs/apk/debug/` du dépôt.
- iOS ARM64 produit `ios/eidos.app` dans le dossier de build. Signer pour installer.

### Écrans du lanceur

Le build utilise le thème de [ui](ui/) si aucune capture privée n’est installée.
Pour personnaliser les écrans, générer `setup.png` et `home.png`
dans `~/.config/kanto-deploy/ui/` avec le [générateur local](../scenario/heartgold/README.md).
Les captures restent hors du dépôt.

### Première installation sur macOS, Linux, Android et iOS

Ouvrir Eidos et sélectionner deux fichiers `.nds` décompressés, dans l’ordre
souhaité. Utiliser Noir en anglais (USA/Europe - IRBO) et HeartGold en japonais
(Japan - IPKJ). Sur téléphone, choisir des fichiers locaux dans le sélecteur
du système. Un import réussi persiste même si le second est annulé. Quand
les deux imports sont terminés, attendre la vérification des mises à jour
puis sélectionner **Play**. Le premier lancement fonctionne hors ligne avec
les mods signés intégrés à l’application.

Chaque appareil importe ses propres ressources. Sur Mac, le dossier Kanto
se trouve dans le répertoire de préférences SDL d’Eidos, sous Linux dans
`~/.local/share/eidos/eidos/Kanto`. Pour le déplacer, définir `EIDOS_KANTO_DIR`.
Sur iOS, le dossier Kanto se trouve dans les
Documents de l’application. Sur Android, Eidos utilise `Documents/eidos/Kanto`
si le stockage partagé est accessible, sinon son dossier privé.

### Fabrication de l’importateur natif

Sur le poste de compilation, `./game-assets prepare` doit avoir accès aux
données de Noir et au cache japonais IPKJ. Le build vérifie les empreintes des
fichiers du cache avant de produire un correctif BSDiff local. L’application
lit la table des fichiers de la ROM HeartGold vérifiée et applique le correctif
aux archives NitroFS concernées. Les fichiers SDAT inchangés sont référencés
par position et longueur. Les deux manifestes servent à vérifier les sorties.
Le jeu utilise l’extracteur C d’Eidos pour Noir.

Le fichier de build `onboarding.zip` contient ce correctif, les images du
lanceur, les ressources du mod et une version signée des scripts. Il est lié
au client natif. Aucun transfert de dossier depuis un PC ni installation de
Python sur l’appareil n’est nécessaire. Les ROM et le cache restent locaux.
Pour modifier les recettes d’import ou les sons, reconstruire les applications.
Pour modifier le Lua ou nos maps, choisir **Game**.

### Vérifier le client Mac ou Linux

Depuis la racine du dépôt, exécuter le test avec les chemins des deux ROM locales.

```sh
python3 updates/test_onboarding.py /chemin/Eidos.app /chemin/Black.nds /chemin/HeartGold.nds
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
  avant de le sélectionner. Les clients antérieurs à la prise en charge de
  `mod.wasm` doivent être reconstruits avant de publier ce type de mod.
- **Mods** liste tous les manifestes. Les mods de [mods.txt](mods.txt) sont
  cochés au premier lancement. Le CLI mémorise ensuite la sélection exacte
  pour **Game** et **Local build**, même si la connexion échoue. Valider avec Entrée après avoir sélectionné au
  moins un mod et toutes ses dépendances. La sélection remplace la précédente.
- Pour une nouvelle fonction native, reconstruire et redistribuer les
  applications concernées. Pour publier le moteur Windows et SDL avec les
  mods, utiliser `./deploy game --windows-engine`.
- Le contenu commun comprend les maps, les scripts Lua hors tests et types, les manifestes
  des mods et les tables texte à la racine et sous `eidos/tables`. Vérifier les fichiers
  texte avant publication. Le script exclut les ROM, les archives extraites,
  les banques de sons, les sauvegardes et les illustrations du lanceur.
- La mise à jour ne couvre pas le petit exécutable de démarrage, le Python
  embarqué, les extracteurs, les recettes de conversion ou les ressources
  binaires des mods hors maps et `mod.wasm`. Un changement de ces éléments demande un nouveau ZIP.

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
./deploy game --mod masuda-ditto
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
./deploy build --mod masuda-ditto
PYTHONPATH="$(echo "$KANTO_DEPLOY_HOME"/cache/python-*-2)" python3 updates/test_release.py
docker compose -p kanto-local -f updates/compose.yaml down
```

L’adresse de boucle locale suppose que le client tourne sur la machine du
serveur. Pour tester depuis un autre PC, indiquer l’adresse accessible depuis
ce PC et régler `KANTO_LISTEN` sur l’interface voulue avant de démarrer Compose.
