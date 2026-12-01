### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `source_year` | Année de la ressource utilisée | Ici 2025 |
| `date` | Date du résumé journalier | Jour HNE du début de l’intervalle horaire, dont `Date_Heure` marque la fin |
| `station_id` | Code de station extrait du libellé source | Utile pour regrouper sans dépendre du nom |
| `station_name` | Nom de station | Peut contenir des libellés longs |
| `contaminant_source` | Nom exact de la colonne source | Conserve la provenance technique |
| `contaminant` | Libellé lisible du contaminant | N'est pas une conversion d'unité |
| `unite` | Unité publiée pour le contaminant | Conserver cette unité dans les tableaux et graphiques |
| `n_heures_valides` | Nombre d'heures non manquantes dans la journée | Sert à filtrer les journées peu couvertes |
| `moyenne`, `mediane`, `p95`, `maximum` | Résumés des valeurs publiées | À interpréter par contaminant |
