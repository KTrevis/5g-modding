# Déployer le relais K5 sur un VPS Linux

Utilise Docker Engine et Docker Compose 2.24.4 ou plus récent pour la directive
`!override`. Cargo télécharge les dépendances lors du premier build.

## Déploiement SSH sans TLS

Depuis la racine du dépôt sur ton Mac, exécute la commande suivante avec
Python 3.11 ou plus récent, pip et OpenSSH installés. Le menu `./deploy` permet aussi
de choisir le relais ou [les mises à jour du jeu](../updates/README.md).

```sh
./deploy relay
```

Saisis `utilisateur@serveur` ou un alias de ta configuration SSH. OpenSSH
gère directement l’authentification. Le compte distant doit pouvoir exécuter
`docker` sans sudo et disposer de `tar`. Autorise le port TCP 4141 dans le
pare-feu du VPS et chez ton hébergeur. Le script ne modifie aucun pare-feu.

Le script transfère les fichiers locaux nécessaires dans un dossier temporaire,
y compris les modifications non commitées. Il construit l’image et démarre
le projet Compose `metaxy` sur toutes les interfaces IPv4. Il remplace la
configuration d’un éventuel service du même nom dans ce projet et conserve
le volume `metaxy_worlds`. Il supprime le dossier temporaire, ferme la
connexion SSH et teste le protocole K5 depuis ton Mac. Si ce dernier test
échoue, le conteneur reste en service.

Pour mettre à jour le relais, relance la même commande. Pour consulter
les journaux sur le VPS, utilise `docker logs --tail 50 metaxy-metaxy-1`.

Exemple avec SSH sur le port 2222 et le relais sur le port 5141.
L’option `--host` indique l’adresse à tester si elle diffère de la cible SSH.

```sh
./deploy relay utilisateur@serveur -p 2222 --port 5141 --host jeu.example.org
```

Dans Eidos, indique l’adresse publique et le port du relais sans préfixe TLS.
Les codes et les sauvegardes circulent en clair.

## Installation manuelle sur le VPS

Pour les commandes suivantes, travaille depuis le dossier `metaxy/`.

### VPS sans TLS

Autorise le port TCP 4141 dans le pare-feu du VPS et chez ton hébergeur.
Aucun certificat, domaine ou fichier `.env` n’est nécessaire.

```sh
docker compose -f compose.plain.yaml up -d --build --wait
docker compose -f compose.plain.yaml logs --tail=50 metaxy
```

Vérifie que le journal indique `mode="plain"`. Dans Eidos, saisis l’adresse IP
publique du VPS sans préfixe et le port `4141`. Le serveur accepte uniquement
`k5-net/1`. Les échanges, les codes et les sauvegardes circulent en clair.

Cette variante reprend les réglages de `compose.yaml` et publie le relais sur
toutes les interfaces IPv4. Pour changer le port public, définis par exemple
`METAXY_LISTEN=0.0.0.0:5141` dans `.env`. Conserve `-f compose.plain.yaml`
pour chaque commande Compose, y compris les mises à jour et l’arrêt.

### Serveur public avec TLS

1. Fais pointer le nom DNS du relais vers le VPS. Réserve le port TCP 443.
   Si un autre service l’occupe, choisis par exemple 8443 dans `.env` et dans
   Eidos. Autorise ce port dans le pare-feu. Metaxy parle TCP, sans HTTP.
2. Obtiens un certificat Let's Encrypt pour ce nom. Les commandes suivantes
   supposent que Certbot gère déjà le certificat sur le VPS. Remplace le nom
   d’exemple et adapte le chemin si nécessaire. Pour un premier déploiement,
   copie le modèle de configuration.

```sh
cp .env.example .env
domain=jeu.example.org
sudo install -d -o root -g 10001 -m 0750 certs
sudo install -o root -g 10001 -m 0640 "/etc/letsencrypt/live/$domain/fullchain.pem" certs/fullchain.pem
sudo install -o root -g 10001 -m 0640 "/etc/letsencrypt/live/$domain/privkey.pem" certs/privkey.pem
docker compose config
docker compose up -d --build --wait
docker compose ps
docker compose logs --tail=50 metaxy
```

Vérifie que le journal indique `mode="tls"` et que seul le port choisi est
publié. Le conteneur lit les fichiers avec le groupe 10001. Les copies
évitent les liens symboliques de Certbot vers son dossier d’archives.
Après chaque renouvellement, répète les deux commandes de copie et exécute
`docker compose restart metaxy`. Automatise ces étapes avec un hook de
déploiement Certbot si les renouvellements sont automatiques.

Dans Eidos avec prise en charge TLS, utilise `tls://jeu.example.org` comme adresse
du relais et le port choisi. Utilise un client K5. Aucun mod n’est requis.
Le serveur refuse les versions classiques du protocole.

**Limite du client actuel** — Les requêtes de Cadeaux Mystère et de détection
du type de code utilisent encore le TCP en clair. Elles échouent sur le port
TLS. La connexion coopérative peut prendre le relais pour un code de partie.

### Test local ou réseau privé

Sans `.env`, `docker compose up -d --build --wait` écoute sur
`127.0.0.1:4141` en TCP clair. Pour un VPN, utilise un fichier `.env`
contenant uniquement `METAXY_LISTEN=10.0.0.1:4141`, avec l’adresse privée
du VPS. Dans Eidos, indique cette adresse sans préfixe TLS et le port 4141.
Évite d’exposer ce mode sur Internet. Les sessions peuvent transporter
des sauvegardes.

### Mise à jour et stockage

Après mise à jour des sources, relance `docker compose up -d --build --wait`.
Tout redémarrage coupe les sessions en mémoire et invalide leurs codes.
Les mondes persistants sont conservés dans le volume Docker `worlds` du
projet. Sauvegarde ce volume avant une migration. Garde le même nom de projet
Compose. Pour arrêter le service, utilise `docker compose down` sans `-v`.
L’option `-v` supprime les mondes.
