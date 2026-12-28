# Audio HeartGold pour les mods

Le client lit les deux SDAT de la ROM IPKJ locale après l’import. La bibliothèque
`heartgold/ipkj-v1/HGSS/wb_sound_data.sdat/` conserve les 4 199 fichiers
référencés dans les tables FAT. Plusieurs séquences peuvent partager un fichier.
Les 2 201 séquences, 1 078 banques et 1 078 archives d’échantillons correspondent
aux entrées INFO non vides. Ces nombres incluent les effets, les silences, les
alias et les entrées de test. L’import ne vérifie pas le rendu sonore de chaque
séquence. Le client ajoute environ 16 Mo de données audio au disque.

Utiliser le numéro INFO d’origine. Le numéro attribué après fusion dépend
de l’ordre des mods. La bibliothèque se charge après Kanto et conserve donc
les anciens numéros de Kanto. Les mods chargés ensuite doivent utiliser des noms.

| Ressource | Archive principale | Archive PBR |
| --- | --- | --- |
| Séquence | `HGSS:SEQ_<id>` | `HGSS:PBR_SEQ_<id>` |
| Banque | `HGSS:BANK_<id>` | `HGSS:PBR_BANK_<id>` |
| Échantillons | `HGSS:WAVE_<id>` | `HGSS:PBR_WAVE_<id>` |

Depuis un callback Lua sur le terrain, passer le nom à `Mod.Game.PlaySound`
pour un effet ou à `Mod.Game.ChangeMusic` pour la musique de terrain. Les deux
méthodes acceptent toujours les entiers. Elles renvoient faux pour une séquence
absente ou un lecteur incompatible. Le fichier local `sdat.txt` donne le lecteur
de chaque entrée. Les lecteurs IPKJ 1 et 7 utilisent le lecteur 0 de Noir.
Les lecteurs 3 à 6 utilisent les lecteurs 1 à 4. Le lecteur 2 utilise le lecteur
5 pour les jingles. Les entrées spéciales du lecteur 0 utilisent le lecteur 1.
Le nom d’une banque ou d’une archive d’échantillons fonctionne aussi dans les
références `bank=` et `wavarc=` du `sdat.txt` des autres mods.

## Réglages distribués avec les maps

Modifier `mods/kanto/wb_sound_data.sdat/hgss.txt`. Exemple sur le silence de terrain :

```text
seq SEQ_1001 = - bank=BANK_702 volume=24 cpr=30 ppr=64 player=0
```

La commande remplace tous les réglages de cette entrée HGSS. Le tiret conserve
le fichier local. Utiliser une banque de la même bibliothèque, sans le préfixe
`HGSS:`. Les champs facultatifs prennent les valeurs par défaut de la déclaration
SDAT (volume 127, cpr 64, ppr 64, player 0). Donner explicitement chaque valeur
pour éviter un changement involontaire. Les trois premiers champs acceptent
0 à 127. Le lecteur accepte 0 à 5. Retirer la ligne pour revenir aux valeurs
de l’import. Le dernier fichier de configuration chargé après HGSS prévaut.
Une erreur de syntaxe ou une référence absente annule le fichier entier et
laisse les paramètres de l’import actifs.

Les réglages concernent uniquement les entrées `HGSS:`. Les séquences que
Kanto déclare lui-même restent indépendantes. Les fichiers SSEQ, SBNK et SWAR
restent locaux. Le canal de mise à jour transmet uniquement la configuration.

## Vérification

Depuis la racine, lancer `./game-assets prepare` puis
`python3 scenario/heartgold/test_audio_library.py`. Les tests Eidos
`test_vfs_sdat` et `lua_objects` couvrent les réglages et les noms Lua.
