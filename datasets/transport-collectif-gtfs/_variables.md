### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `stop_id` | Clé d'arrêt dans `stops.txt` | Clé de jointure avec `stop_times.txt` |
| `stop_name` | Nom public de l'arrêt | Peut se répéter selon les directions |
| `latitude`, `longitude` | Coordonnées de l'arrêt | Utiles pour une carte, pas pour mesurer la demande |
| `wheelchair_boarding` | Code GTFS lié à l'embarquement en fauteuil roulant | Le code 0 signifie information non disponible |
| `route_id` | Clé de parcours dans `routes.txt` | Clé de jointure avec `trips.txt` |
| `route_short_name` | Numéro public du parcours | Plus lisible que `route_id` |
| `route_type` | Type de transport codé par GTFS | Le code 3 correspond au bus |
| `trip_id` | Clé de trajet planifié | Granularité fine, volumineuse |
| `service_id` | Clé de calendrier de service | À relier à `calendar_dates.txt` |
| `service_date` | Date de service préparée | Extraite du format `YYYYMMDD` |
