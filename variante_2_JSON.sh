
#!/bin/bash

# Projet météo - Université de Toulouse
# Variante 2 : Enregistrement des données au format JSON

# PARTIE 1 :

# Vérifier qu'une ville a été donnée
if [ $# -eq 0 ]; then
    echo "Utilisation : bash variante_2_JSON.sh <ville>"
    exit 1
fi

ville="$1"

# Remplacer les espaces par des +
ville_url=$(echo "$ville" | tr ' ' '+')

# Récupérer automatiquement la date et l'heure
date_meteo=$(date +%Y-%m-%d)
heure_meteo=$(date +%H:%M)

# Télécharger les données météo
curl -sf -m 15 "https://wttr.in/${ville_url}?T" -o meteo_brut.txt

fichier="meteo_brut.txt"

# Vérifier que le fichier existe
if [ ! -s "$fichier" ]; then
    echo "Erreur : impossible de récupérer les données météo."
    exit 1
fi

# PARTIE 2 : 

# Extraire la température actuelle
temperature=$(grep '°C' "$fichier" | head -1 | grep -oE '[+-]?[0-9]+' | head -1)

# Extraire la prévision météo actuelle
prevision=$(grep -oE 'Partly Cloudy|Sunny|Clear|Overcast|Rain|Cloudy|Snow' "$fichier" | head -1)

# Extraire la vitesse du vent
vent=$(grep 'km/h' "$fichier" | head -1 | grep -oE '[0-9]+ km/h' | head -1)

# Extraire la visibilité
ligne_visibilite=$(grep -A 1 'km/h' "$fichier" | head -2 | tail -1)
visibilite=$(echo "$ligne_visibilite" | grep -oE '[0-9]+ km' | head -1)

# Extraire l'humidité
humidite=$(curl -sf "https://wttr.in/${ville_url}?format=%h")

# PARTIE 3 : 

if [ -z "$temperature" ] || [ -z "$prevision" ] || [ -z "$vent" ] || [ -z "$visibilite" ] || [ -z "$humidite" ]; then
    echo "Erreur : certaines données météo sont manquantes."
    exit 1
fi

# PARTIE 4 :

echo "{" > meteo.json
echo "  \"date\": \"$date_meteo\"," >> meteo.json
echo "  \"heure\": \"$heure_meteo\"," >> meteo.json
echo "  \"ville\": \"$ville\"," >> meteo.json
echo "  \"temperature\": \"${temperature}°C\"," >> meteo.json
echo "  \"prevision\": \"$prevision\"," >> meteo.json
echo "  \"vent\": \"$vent\"," >> meteo.json
echo "  \"humidite\": \"$humidite\"," >> meteo.json
echo "  \"visibilite\": \"$visibilite\"" >> meteo.json
echo "}" >> meteo.json

# Afficher le résultat
echo "Les données météo de $ville ont été enregistrées dans meteo.json."
cat meteo.json
