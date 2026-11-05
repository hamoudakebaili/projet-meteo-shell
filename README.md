# Projet météo

## 1. Objectif

Un script Shell qui récupère la météo d'une ville sur wttr.in et l'écrit sur une ligne dans `meteo.txt`.
Il garde la température actuelle, la prévision de demain à midi, le vent, la visibilité et l'humidité.

## 2. Lancer le script

bash Extracteur_Meteo.sh Toulouse

Sans ville, il prend Toulouse. Pour changer la ville par défaut, on modifie `ville_par_defaut` au début du script.
Si le nom de la ville a un espace, on met des guillemets :

bash Extracteur_Meteo.sh "New York"

Chaque lancement ajoute une ligne dans `meteo.txt`, par exemple :

2026-11-05 - 19:47 - Toulouse : 10°C - 14°C - vent 4 km/h - visibilité 10 km - humidité 81%

L'ordre est : date, heure, ville, température actuelle, prévision de demain à midi, vent, visibilité, humidité.

L'humidité n'est pas dans le bulletin texte de wttr.in. On la récupère avec le format court `?format=%h`.

## 3. Historique par jour (option -a)

Avec `-a`, le résultat est aussi ajouté dans un fichier du jour, `meteo_YYYYMMDD.txt` (par exemple `meteo_20261105.txt`).
Le fichier est créé au premier lancement de la journée, puis les lignes s'ajoutent à la suite.

bash Extracteur_Meteo.sh -a Toulouse

L'option doit être écrite avant la ville, sinon elle est ignorée.

## 4. Automatiser avec cron

cron lance une commande tout seul à des heures régulières (sous Linux).

1. On ouvre la liste des tâches : `crontab -e`
2. On ajoute une ligne, par exemple pour lancer le script toutes les heures :

   0 * * * * bash /chemin/complet/Extracteur_Meteo.sh Toulouse

3. On enregistre, puis on vérifie avec `crontab -l`.

Les 5 champs avant la commande sont : minute, heure, jour du mois, mois, jour de la semaine.
Quelques exemples :

- toutes les 30 minutes : `*/30 * * * *`
- toutes les heures : `0 * * * *`
- tous les jours à 8 h : `0 8 * * *`

Il faut mettre le chemin complet du script, parce que cron ne part pas du dossier du projet.
Le script se place lui-même dans son dossier, donc `meteo.txt` s'écrit à côté.
Pour voir si ça tourne : `tail meteo.txt`.

## 5. Erreurs

Si wttr.in ne répond pas, ou si les températures ne sont pas trouvées, rien n'est écrit dans `meteo.txt`.
Le script écrit une ligne avec la date et l'heure dans `meteo_error.log` :

[2026-11-05 16:43:06] ERREUR (Paris) : impossible de joindre wttr.in

Avec cron, c'est ce fichier qu'il faut regarder si `meteo.txt` ne grossit plus.

## 6. Sauvegarde en JSON

Le script `variante_2_JSON.sh` écrit la météo dans `meteo.json` :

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

À chaque lancement, `meteo.json` est remplacé.

On peut aussi avoir le JSON avec le script principal grâce à l'option `-j`, seule ou avec `-a` :

bash Extracteur_Meteo.sh -j Paris
bash Extracteur_Meteo.sh -a -j Paris

## 7. Versions

- Version 1 (v1.0) : récupération, extraction et formatage
- Version 2 (v2.0) : ville par défaut et cron
- Version 3 (v3.0) : historique par jour avec `-a`
- Variante 1 : vent, visibilité et humidité
- Variante 2 : sauvegarde en JSON
- Variante 3 : gestion des erreurs et `meteo_error.log`
