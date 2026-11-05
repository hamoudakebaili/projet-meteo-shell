# Projet météo

## 1. Objectif du projet

Créer un script Shell permettant de récupérer
et d'exploiter les données météo avec wttr.in.

Le script permettra d'extraire la température
actuelle et la prévision du lendemain.

## 2. Exécution du script

Le script est exécuté avec une ville passée
en argument.

Exemple d'utilisation :

bash Version_1.sh Toulouse

Si aucune ville n'est donnée, le script utilise la ville par défaut (Toulouse).
Pour la changer, modifier la variable `ville_par_defaut` en haut du script.

Une ville avec un espace se met entre guillemets :

bash Version_1.sh "New York"

## 3. Automatisation avec cron

`cron` est un outil Linux qui lance une commande toute seule à des heures régulières.

1. Ouvrir la liste des tâches : `crontab -e`
2. Ajouter une ligne, par exemple pour lancer le script toutes les heures :

   0 * * * * bash /chemin/complet/Version_1.sh Toulouse

3. Enregistrer et quitter, puis vérifier avec `crontab -l`.

Les 5 champs avant la commande sont, dans l'ordre : minute, heure, jour du mois, mois, jour de la semaine.

| Fréquence | Ligne cron |
|---|---|
| Toutes les 30 minutes | `*/30 * * * * bash /chemin/complet/Version_1.sh` |
| Toutes les heures | `0 * * * * bash /chemin/complet/Version_1.sh` |
| Tous les jours à 8 h | `0 8 * * * bash /chemin/complet/Version_1.sh` |

À savoir :
- Il faut écrire le **chemin complet** du script, car cron ne part pas du dossier du projet. Le script se place lui-même dans son dossier : `meteo.txt` est donc écrit à côté de lui.
- Sans ville dans la ligne cron, la ville par défaut est utilisée.
- Pour vérifier que ça tourne : `tail meteo.txt`.

## 4. Erreurs et journal

Si wttr.in est injoignable, ou si les températures ne sont pas trouvées,
rien n'est écrit dans `meteo.txt`. Le script ajoute une ligne avec la date et l'heure
dans `meteo_error.log` :

[2026-11-05 16:43:06] ERREUR (Paris) : impossible de joindre wttr.in

Avec cron, c'est ce fichier qu'il faut regarder si `meteo.txt` ne grossit plus.

## 5. Historique des versions

- Version 1 : récupération et extraction des données.
- Version 2 : ville par défaut et automatisation cron.
- Version 3 : sauvegarde de l'historique météo.
- Variante 3 : gestion des erreurs et journal `meteo_error.log`.
