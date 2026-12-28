---
name: kanto-changelog
description: Rédiger en français les nouveautés du lanceur Kanto à partir de la version publiée et du contenu réellement livré. Utiliser avant chaque publication du jeu avec ./deploy game ou Game, ou à la demande pour préparer les notes. Exclure les builds locaux, Metaxy et les réglages de rapports seuls.
---

# Notes de mise à jour Kanto

1. Lire `updates/changelog.json` et exécuter `./deploy changelog` à la racine. Cette lecture vérifie la signature du manifeste public. Utiliser le même `--url` que la publication si nécessaire. Le manifeste local peut provenir d'un simple build.
2. Comparer `mods_git` aux sources à livrer. Pour un SHA connu, utiliser `git log --no-merges --oneline "$base"..HEAD`, `git diff "$base" -- mods maps eidos assets updates` et `git status --short`. Vérifier les fichiers non suivis inclus dans le paquet. Si le SHA se termine par `-dirty`, le commit seul ne décrit pas la publication. Si la référence manque ou si le serveur est indisponible, recouper les dernières notes avec les changements vérifiables et signaler l'incertitude. Ne pas inventer d'historique.
3. Vérifier les mods activés et les plateformes réellement reconstruites. Un déploiement de contenu seul ne livre pas le code C du moteur. Le même texte est visible sur toutes les plateformes. Nommer la plateforme si nécessaire. Écarter les branches non intégrées et les changements purement internes.
4. Rédiger une à trois phrases courtes en français, 56 caractères maximum chacune. Donner priorité aux actions indispensables (nouvelle ROM, par exemple), puis aux nouveautés jouables et aux corrections concrètes. Éviter spoilers, jargon, identifiants Git et promesses. Employer l'apostrophe droite. Ne pas annoncer deux fois le même changement.
5. Pour ajouter une page, utiliser `python3 updates/changelog.py "Première phrase." "Deuxième phrase."` avec le texte réel. L'outil date la note et conserve cinq pages. Pour corriger un brouillon non publié, modifier la page existante. Conserver les pages publiques récentes si la branche est en retard. Sans changement visible, laisser le fichier intact.
6. Relire `python3 updates/changelog.py` et `git diff -- updates/changelog.json`. Vérifier les notes dans le récapitulatif du déploiement. Si la publication est autorisée et réussit, comparer ensuite `./deploy changelog` à la page préparée. Signaler toute différence sans republier automatiquement.

Une demande de rédaction seule ne vaut pas autorisation de publier.
