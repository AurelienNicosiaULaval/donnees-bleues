### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `id_msp` | Identifiant de l'observation | Identifiant de marqueur, pas identifiant d'événement |
| `rapport_code` | Code de rapport extrait du lien source | 36 valeurs manquantes |
| `rapport_url` | URL du rapport lorsque disponible | 36 valeurs manquantes |
| `date_obs`, `heure_obs` | Date et heure d'observation | `heure_obs` manque pour 59 lignes |
| `annee_obs` | Année extraite de `date_obs` | Utile pour les résumés |
| `type_obs` | Code `MAX` ou `ACT` | Variable clé pour l'interprétation |
| `long_wgs84`, `lat_wgs84` | Coordonnées WGS84 | Toutes les lignes préparées ont des coordonnées |
| `err_xy_cm` | Erreur horizontale en centimètres | Médiane de 2,2 cm |
| `alt_m_cgvd` | Altitude mesurée en mètres | Variable quantitative principale |
| `err_z_cm` | Erreur verticale en centimètres | Médiane de 2,5 cm |
| `producteur` | Provenance de l'information | Une seule valeur dans la version préparée |
