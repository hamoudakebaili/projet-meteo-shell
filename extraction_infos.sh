#!/bin/bash

# Fichier contenant les donnees meteo
fichier="${1:-meteo_brut.txt}"

# Vérifier que le fichier existe
if [ ! -f "$fichier" ]; then
    echo "Erreur : le fichier $fichier n'existe pas."
    exit 1
fi

# Récuperer la ligne contenant le vent
ligne_vent=$(grep 'km/h' "$fichier" | head -1)

# Garder uniquement le nombre avant km/h
vent=$(echo "$ligne_vent" | grep -oE '[0-9]+ km/h' | head -1)

# Récuperer la ligne de visibilite
ligne_visibilite=$(grep -A 1 'km/h' "$fichier" | head -2 | tail -1)

# Enlever les espaces inutiles
visibilite=$(echo "$ligne_visibilite" | grep -oE '[0-9]+ km' | head -1)

# Récuperer la ville indiquee par l'utilisateur
ville="${2:-Toulouse}"

# Récuperer l'humidite de cette ville
humidite=$(curl -s "https://wttr.in/${ville}?format=%h")

# Vérifier si l'humidite est vide
if [ -z "$humidite" ]; then
    echo "Erreur : humidite non recuperee."
    exit 1
fi

# Vérifier le vent
if [ -z "$vent" ]; then
    echo "Erreur : vent manquant."
    exit 1
fi

# Vérifier la visibilite
if [ -z "$visibilite" ]; then
    echo "Erreur : visibilite manquante."
    exit 1
fi

# Vérifier l'humidite
if [ -z "$humidite" ]; then
    echo "Erreur : humidite manquante."
    exit 1
fi
echo "Vitesse du vent : $vent"
echo "Visibilite : $visibilite"
echo "Humidite : $humidite"

