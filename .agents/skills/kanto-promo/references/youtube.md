# Diffusion sur YouTube

Pour une demande de création, livrer les MP4 localement. Utiliser cette fiche si l’utilisateur demande aussi la diffusion ou sa préparation. Une diffusion précédente ne donne pas l’autorisation d’en lancer une nouvelle.

## Vérifications préalables

- Les scripts de `kanto-promo/` sont ceux de la campagne initiale. **Ne pas les relancer tels quels sur une nouvelle série.** `shorts-plan.py` écrase le CSV historique. `queue.mjs` fixe les six noms, le départ du 24 décembre 2026, 17 h 45 et l’exclusion de Run. `publish-shorts.mjs` pointe sur les fichiers sans carte. `replace-shorts.mjs` modifie les visibilités. `verify-discord.mjs` suppose exactement cinq programmations.
- Préparer dans un dossier distinct une ligne par MP4 final avec fichier, titre, description, date ISO avec décalage Europe/Paris et état. Reprendre le rythme de trois jours uniquement si pertinent. Utiliser les futures dates demandées. Vérifier les changements d’heure. Donner la priorité au lien du trailer, à l’invitation Discord et au crédit Project Holon. Garder les textes anglais courts.
- Pour cette chaîne, vérifier le nom **Nikev**, l’ID **UCaH2GrKj5Zk8gvjpV0vm3fQ** et la présence du trailer **_AeBc94_r1w**. En cas de divergence, arrêter avant tout import. Le Short public initial **YSlUhNcurwo** est à préserver.
- `studio.mjs` ouvre un profil Chrome dédié sur macOS. Le profil reste hors dépôt. Si Google exige une connexion, laisser l’utilisateur se connecter dans Chrome standard avec ce profil, fermer la fenêtre dédiée puis reprendre. Ne jamais copier de cookies ou de secrets. Si Studio demande une validation supplémentaire pour associer le trailer, signaler la limite et conserver le lien en description.

## Import autorisé

1. Lire l’état réel dans Studio, onglet Shorts. Rapprocher les éléments par ID, puis titre, fichier et date. Inspecter les brouillons avant toute reprise après interruption. Ne pas renvoyer un fichier dont l’état est incertain.
2. Adapter les fonctions de `queue.mjs` au nouveau manifeste, au fuseau et à la langue de Studio. Conserver le contrôle de chaîne et le journal écrit avant l’envoi. Sélectionner le MP4 final avec setInputFiles. Vérifier l’audience du contenu et les champs. Attendre la fin des vérifications. Signaler tout blocage.
3. Contrôler le titre, la date, l’heure et le fuseau avant de programmer. Enregistrer le nouvel ID et attendre la confirmation de Studio. Pour un remplacement autorisé, vérifier la nouvelle programmation avant de passer uniquement l’ancien ID encore programmé en privé. Conserver les versions déjà publiques sauf instruction explicite contraire.
4. Recharger la liste et contrôler séparément chaque ID, sa visibilité et son heure. Vérifier les doublons. Ne pas confondre confirmation de programmation et publication effective. Refermer la session dédiée et rendre compte des liens, dates et éventuels échecs.
