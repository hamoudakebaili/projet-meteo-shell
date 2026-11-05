#!/bin/bash

# KAN-49 : informations meteo supplementaires (vent, visibilite, humidite)
# Utilisation : bash extraction_infos.sh meteo_brut.txt Toulouse

fichier="${1:-meteo_brut.txt}"
ville="${2:-Toulouse}"

# Verifier que le fichier existe
if [ ! -f "$fichier" ]; then
    echo "Erreur : le fichier $fichier n'existe pas."
    exit 1
fi

# Vent : premiere ligne avec km/h = conditions actuelles
ligne_vent=$(grep 'km/h' "$fichier" | head -1)
vent=$(echo "$ligne_vent" | grep -oE '[0-9]+(-[0-9]+)? km/h' | head -1)

# Visibilite : la ligne juste en dessous du vent
ligne_visibilite=$(grep -A 1 'km/h' "$fichier" | head -2 | tail -1)
visibilite=$(echo "$ligne_visibilite" | grep -oE '[0-9]+([.,][0-9]+)? km' | head -1)

# Verifier le vent et la visibilite
if [ -z "$vent" ]; then
    echo "Erreur : vent manquant."
    exit 1
fi

if [ -z "$visibilite" ]; then
    echo "Erreur : visibilite manquante."
    exit 1
fi

# Humidite : le bulletin texte de wttr.in ne la contient pas.
# Seul le format court ?format=%h la donne (a faire valider par les profs).
ville_url=$(echo "$ville" | tr ' ' '+')
humidite=$(curl -sf -m 15 "https://wttr.in/${ville_url}?format=%h")

if [ -z "$humidite" ]; then
    humidite="non disponible"
fi

# Afficher les resultats
echo "Vitesse du vent : $vent"
echo "Visibilite : $visibilite"
echo "Humidite : $humidite"
