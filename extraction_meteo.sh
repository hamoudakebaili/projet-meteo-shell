#!/bin/bash

# Fichier contenant les donnees recuperees 
fichier="${1:-meteo_brut.txt}"

# Vérifier que le fichier existe
if [ ! -f "$fichier" ]; then
    echo "Erreur : le fichier $fichier n'existe pas."
    exit 1
fi

# Extraire la temperature actuelle
temperature_actuelle=$(grep '°C' "$fichier" | head -1 | grep -oE '[+-]?[0-9]+' | head -1)

# Extraire la ligne des temperatures du lendemain
ligne_demain=$(grep '°C' "$fichier" | head -3 | tail -1)

# Extraire la temperature de demain a midi (2e temperature)
temperature_demain=$(echo "$ligne_demain" | grep -oE '[+-]?[0-9]+(\([+-]?[0-9]+\))? *°C' | head -2 | tail -1 | grep -oE '^[+-]?[0-9]+')

# Vérifier que les temperatures ont ete trouvees
if [ -z "$temperature_actuelle" ] || [ -z "$temperature_demain" ]; then
    echo "Erreur : impossible d'extraire les temperatures."
    exit 1
fi
echo "Temperature actuelle : ${temperature_actuelle}°C"
echo "Temperature demain a midi : ${temperature_demain}°C"