#!/bin/bash

# Projet météo - Université de Toulouse
# Membre 1 : récupération des données météo

# Vérifier si une ville a été donnée
if [ $# -eq 0 ]; then
    echo "Utilisation : bash meteo.sh <ville>"
    exit 1
fi

# Récupérer le nom de la ville
ville="$1"

# Télécharger les données météo
curl -sS "https://wttr.in/${ville}?T" -o meteo_brut.txt

# Afficher un message
echo "Les données météo de $ville ont été enregistrées."