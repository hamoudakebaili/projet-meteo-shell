
#!/bin/bash

# Projet météo - Université de Toulouse
# Extraction, formatage et enregistrement des données météo

# --- PARTIE 1 : Récupération des données météo ---

# Vérifier si une ville a été donnée
if [ $# -eq 0 ]; then
    echo "Utilisation : bash Extracteur_Météo.sh <ville>"
    exit 1
fi

# Récupérer le nom de la ville
ville="$1"

# Télécharger les données météo
curl -sS "https://wttr.in/${ville}?T" -o meteo_brut.txt

echo "Les données météo de $ville ont été enregistrées."

# --- PARTIE 2 : Extraction des températures ---

fichier="meteo_brut.txt"

# Vérifier que le fichier existe
if [ ! -f "$fichier" ]; then
    echo "Erreur : le fichier $fichier n'existe pas."
    exit 1
fi

# Extraire la température actuelle
temperature_actuelle=$(grep '°C' "$fichier" | head -1 | grep -oE '[+-]?[0-9]+' | head -1)

# Extraire la ligne des températures du lendemain
ligne_demain=$(grep '°C' "$fichier" | head -3 | tail -1)

# Extraire la température de demain à midi
temperature_demain=$(echo "$ligne_demain" | grep -oE '[+-]?[0-9]+(\([+-]?[0-9]+\))? °C' | head -2 | tail -1 | grep -oE '^[+-]?[0-9]+')

# Vérifier que les températures ont été trouvées
if [ -z "$temperature_actuelle" ] || [ -z "$temperature_demain" ]; then
    echo "Erreur : impossible d'extraire les températures."
    exit 1
fi

# --- PARTIE 3 : Formatage et enregistrement ---

# Récupérer la date et l'heure actuelles
date_meteo=$(date +%Y-%m-%d)
heure_meteo=$(date +%H:%M)

# Regrouper les informations sur une seule ligne
ligne_meteo="$date_meteo - $heure_meteo - $ville : ${temperature_actuelle}°C - ${temperature_demain}°C"

# Ajouter le résultat dans meteo.txt
echo "$ligne_meteo" >> meteo.txt

# Afficher le résultat
echo "$ligne_meteo"
echo "Les données ont été ajoutées dans meteo.txt."
