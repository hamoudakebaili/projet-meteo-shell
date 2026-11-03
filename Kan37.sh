#!/bin/bash

# Informations météo test(variable à modifier)
date_meteo="2026-11-02"
heure_meteo="14:30"
ville="$1"
temperature_actuelle="16"
temperature_demain="14"

# Regrouper les informations sur une ligne
resultat_meteo="$date_meteo - $heure_meteo - $ville : ${temperature_actuelle}°C - ${temperature_demain}°C"

# Enregistrer le résultat dans meteo.txt
echo "$resultat_meteo" >> meteo.txt