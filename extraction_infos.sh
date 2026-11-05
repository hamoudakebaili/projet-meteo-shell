#!/bin/bash

# KAN-49 : informations meteo supplementaires
# Utilisation : bash extraction_infos_sans_format.sh meteo_brut.txt Toulouse

fichier="${1:-meteo_brut.txt}"
ville="${2:-Toulouse}"

# Verifier que le fichier existe
if [ ! -f "$fichier" ]; then
    echo "Erreur : le fichier $fichier n'existe pas."
    exit 1
fi

# Extraire le vent du bulletin classique
ligne_vent=$(grep 'km/h' "$fichier" | head -1)
vent=$(echo "$ligne_vent" | grep -oE '[0-9]+(-[0-9]+)? km/h' | head -1)

# Extraire la visibilite du bulletin classique
ligne_visibilite=$(grep -A 1 'km/h' "$fichier" | head -2 | tail -1)
visibilite=$(echo "$ligne_visibilite" | grep -oE '[0-9]+([.,][0-9]+)? km' | head -1)

# Recuperer un bulletin detaille en texte pour l'humidite
ville_url=$(echo "$ville" | tr ' ' '+')
curl -s "https://v2.wttr.in/${ville_url}?T" -o meteo_detail.txt

# Chercher la ligne indiquant l'humidite
ligne_humidite=$(grep -i 'humidity' meteo_detail.txt | head -1)
humidite=$(echo "$ligne_humidite" | grep -oE '[0-9]+%' | head -1)

# Verifier les informations
if [ -z "$vent" ]; then
    echo "Erreur : vent manquant."
    exit 1
fi

if [ -z "$visibilite" ]; then
    echo "Erreur : visibilite manquante."
    exit 1
fi

if [ -z "$humidite" ]; then
    echo "Erreur : humidite manquante. Verifier le bulletin detaille."
    exit 1
fi

# Afficher les resultats
echo "Vitesse du vent : $vent"
echo "Visibilite : $visibilite"
echo "Humidite : $humidite"
