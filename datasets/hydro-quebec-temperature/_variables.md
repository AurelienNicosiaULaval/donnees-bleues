### Variables

Le CSV contient 19 colonnes. Les champs vides correspondent à des valeurs manquantes.

| Variables | Définition et unité | Points à vérifier avant l’analyse |
|---|---|---|
| `heure_fin_utc` | Fin de l’intervalle horaire, en UTC | Clé temporelle unique dans la version vérifiée. |
| `date_locale`, `annee`, `mois`, `heure_locale` | Calendrier du début de l’heure, selon le fuseau `America/Toronto` | `heure_locale` va de 0 à 23. Les changements d’heure compliquent les comparaisons en heure locale. |
| `jour_semaine` | Jour de la semaine, de 1 pour lundi à 7 pour dimanche | Il décrit le début local de l’intervalle. |
| `est_ferie`, `ferie` | Indicateur logique et nom du jour férié retenu par le script | Dates calendaires, sans report des congés. |
| `demande_mw` | Demande moyenne pendant l’heure, en mégawatts | Les valeurs absentes ne doivent pas être remplacées par zéro. |
| `source_demande` | Origine de la mesure : `historique` ou `temps_reel` | Distinguer les deux sources avant de comparer les périodes. |
| `n_obs_15min` | Nombre de mesures utilisées pour une heure de la collecte récente | Quatre mesures correspondent à une heure complète; ce champ n’est pas renseigné pour l’historique. |
| `temp_ponderee` | Moyenne pondérée des températures disponibles, en °C | Les poids sont renormalisés parmi les stations présentes. |
| `n_stations` | Nombre de stations utilisées dans cette moyenne | De 1 à 6 lorsque la température pondérée est renseignée. |
| `temp_montreal`, `temp_quebec`, `temp_gatineau`, `temp_sherbrooke`, `temp_trois_rivieres`, `temp_saguenay` | Températures horaires des six stations, en °C | La disponibilité diffère selon la station et l’heure. |
