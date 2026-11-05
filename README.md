# Projet météo

## 1. Objectif du projet

Créer un script Shell permettant de récupérer
et d'exploiter les données météo avec wttr.in.

Le script extrait la température actuelle et la prévision du lendemain (à midi),
ainsi que le vent, la visibilité et l'humidité, puis les enregistre sur une seule ligne
dans un fichier texte.

## 2. Exécution du script

Le script est exécuté avec une ville passée
en argument.

Exemple d'utilisation :

bash Version_1.sh Toulouse

Si aucune ville n'est donnée, le script utilise la ville par défaut (Toulouse).
Pour la changer, modifier la variable `ville_par_defaut` en haut du script.

Une ville avec un espace se met entre guillemets :

bash Version_1.sh "New York"

Chaque exécution ajoute une ligne à `meteo.txt` :

2026-11-05 - 19:47 - Toulouse : 10°C - 14°C - vent 4 km/h - visibilité 10 km - humidité 81%

L'ordre des informations est : date - heure - ville : température actuelle - prévision du lendemain
à midi - vent - visibilité - humidité.

Remarque sur l'humidité : elle n'existe pas dans le bulletin texte de wttr.in.
Elle est récupérée avec le format court `?format=%h` du même service.

## 3. Historique par jour (option -a)

L'option `-a` archive aussi chaque résultat dans un fichier du jour,
`meteo_YYYYMMDD.txt` (par exemple `meteo_20261105.txt`).
Le fichier est créé à la première exécution de la journée, puis chaque exécution
ajoute sa ligne à la suite. `meteo.txt` continue d'être rempli comme avant.

bash Version_1.sh -a Toulouse

Sans ville, la ville par défaut est utilisée :

bash Version_1.sh -a

Attention : l'option `-a` doit être écrite **avant** la ville. Si elle est placée après,
elle est ignorée.

## 4. Automatisation avec cron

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
| Toutes les heures, avec l'historique par jour | `0 * * * * bash /chemin/complet/Version_1.sh -a Toulouse` |

À savoir :
- Il faut écrire le **chemin complet** du script, car cron ne part pas du dossier du projet. Le script se place lui-même dans son dossier : `meteo.txt` est donc écrit à côté de lui.
- Sans ville dans la ligne cron, la ville par défaut est utilisée.
- Pour vérifier que ça tourne : `tail meteo.txt`.

## 5. Erreurs et journal

Si wttr.in est injoignable, ou si les températures ne sont pas trouvées,
rien n'est écrit dans `meteo.txt`. Le script ajoute une ligne avec la date et l'heure
dans `meteo_error.log` :

[2026-11-05 16:43:06] ERREUR (Paris) : impossible de joindre wttr.in

Avec cron, c'est ce fichier qu'il faut regarder si `meteo.txt` ne grossit plus.

## 6. Sauvegarde au format JSON

Le script `variante_2_JSON.sh` enregistre la météo d'une ville dans `meteo.json`
au lieu d'un fichier texte :

bash variante_2_JSON.sh Paris

{
  "date": "2026-11-05",
  "heure": "19:30",
  "ville": "Paris",
  "temperature": "11°C",
  "prevision": "Partly Cloudy",
  "vent": "7 km/h",
  "humidite": "54%",
  "visibilite": "10 km"
}

Chaque exécution remplace le contenu de `meteo.json`.

## 7. Historique des versions

- Version 1 (v1.0) : récupération, extraction et formatage des données.
- Version 2 (v2.0) : ville par défaut et automatisation cron.
- Version 3 (v3.0) : historique par jour, option `-a`.
- Variante 1 : vent, visibilité et humidité dans la ligne de `meteo.txt`.
- Variante 2 : sauvegarde au format JSON (`variante_2_JSON.sh`).
- Variante 3 : gestion des erreurs et journal `meteo_error.log`.
