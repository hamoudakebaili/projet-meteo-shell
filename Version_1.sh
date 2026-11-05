#!/bin/bash

# Projet météo - Université de Toulouse
# Extraction, formatage et enregistrement des données météo

# Se placer dans le dossier du script (utile pour cron, qui part d'ailleurs)
cd "${0%/*}" 2>/dev/null

# --- KAN-57 : fichier où l'on note les erreurs, avec la date et l'heure ---
fichier_erreurs="meteo_error.log"

erreur() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERREUR ($ville) : $1" >> "$fichier_erreurs"
    echo "Erreur : $1"
    exit 1
}

# PARTIE 1

# --- KAN-46 : option -a pour archiver dans meteo_YYYYMMDD.txt ---
archive=0
while getopts "a" option; do
    case "$option" in
        a) archive=1 ;;
        *) echo "Utilisation : bash $0 [-a] [ville]"; exit 1 ;;
    esac
done
shift $((OPTIND - 1))

# --- KAN-41 : ville par défaut si aucun argument n'est donné ---
ville_par_defaut="Toulouse"
ville="${1:-$ville_par_defaut}"

# Adresse du service (on ne la change que pour les tests)
service="${WTTR_URL:-https://wttr.in}"

# Dans une adresse web, les espaces s'écrivent avec un +
ville_url=$(echo "$ville" | tr ' ' '+')

# Télécharger les données météo
# -f : échoue si le serveur répond une erreur, -m 15 : abandonne après 15 secondes
if ! curl -sf -m 15 "${service}/${ville_url}?T" -o meteo_brut.txt; then
    erreur "impossible de joindre wttr.in"
fi

echo "Les données météo de $ville ont été enregistrées."

# PARTIE 2

fichier="meteo_brut.txt"

# Vérifier que le fichier existe
if [ ! -f "$fichier" ]; then
    erreur "le fichier $fichier n'existe pas."
fi

# Extraire la température actuelle
temperature_actuelle=$(grep '°C' "$fichier" | head -1 | grep -oE '[+-]?[0-9]+' | head -1 | tr -d '+')

# Extraire la ligne des températures du lendemain
ligne_demain=$(grep '°C' "$fichier" | head -3 | tail -1)

# Extraire la température de demain à midi
temperature_demain=$(echo "$ligne_demain" | grep -oE '[+-]?[0-9]+(\([+-]?[0-9]+\))? °C' | head -2 | tail -1 | grep -oE '^[+-]?[0-9]+' | tr -d '+')

# Vérifier que les températures ont été trouvées
if [ -z "$temperature_actuelle" ] || [ -z "$temperature_demain" ]; then
    erreur "impossible d'extraire les températures."
fi

# --- KAN-49 : informations supplémentaires (vent, visibilité, humidité) ---
ligne_vent=$(grep 'km/h' "$fichier" | head -1)
vent=$(echo "$ligne_vent" | grep -oE '[0-9]+(-[0-9]+)? km/h' | head -1)

ligne_visibilite=$(grep -A 1 'km/h' "$fichier" | head -2 | tail -1)
visibilite=$(echo "$ligne_visibilite" | grep -oE '[0-9]+([.,][0-9]+)? km' | head -1)

if [ -z "$vent" ]; then
    erreur "vent manquant."
fi

if [ -z "$visibilite" ]; then
    erreur "visibilité manquante."
fi

# Humidité : absente du bulletin texte, on utilise le format court
humidite=$(curl -sf -m 15 "${service}/${ville_url}?format=%h")
if [ -z "$humidite" ]; then
    humidite="non disponible"
fi
# PARTIE 3

# Récupérer la date et l'heure actuelles
date_meteo=$(date +%Y-%m-%d)
heure_meteo=$(date +%H:%M)

# Regrouper les informations sur une seule ligne
ligne_meteo="$date_meteo - $heure_meteo - $ville : ${temperature_actuelle}°C - ${temperature_demain}°C - vent $vent - visibilité $visibilite - humidité $humidite"

# Ajouter le résultat dans meteo.txt
echo "$ligne_meteo" >> meteo.txt

# --- KAN-46 : créer le fichier du jour meteo_YYYYMMDD.txt ---
if [ "$archive" -eq 1 ]; then
    fichier_archive="meteo_$(date +%Y%m%d).txt"

    # Créer le fichier du jour s'il n'existe pas encore
    if [ ! -f "$fichier_archive" ]; then
        touch "$fichier_archive"
        echo "Nouveau fichier créé : $fichier_archive"
    fi

    # Ajouter le nouveau résultat à la fin du fichier du jour
    echo "$ligne_meteo" >> "$fichier_archive"
    echo "Les données ont aussi été archivées dans $fichier_archive."
fi
# Afficher le résultat
echo "$ligne_meteo"
echo "Les données ont été ajoutées dans meteo.txt."
