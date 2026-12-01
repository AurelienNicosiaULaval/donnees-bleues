### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `station_id` | Identifiant numérique de la station | Clé de référence |
| `station_name` | Nom de la station | Variable descriptive |
| `region_code` | Code de région administrative | 16 régions sont représentées dans le CSV |
| `region_administrative` | Nom ajouté dans la préparation | Dérivé du code officiel |
| `municipalite` | Municipalité publiée | Une valeur manquante |
| `type_milieu` | Agricole, forêt ou urbain | Catégorie principale pour les résumés |
| `date_ouverture` | Date d'ouverture | Première date observée : 1975-01-01 |
| `date_fermeture` | Date de fermeture | Manquante pour 51 stations |
| `station_sans_date_fermeture` | Indicateur préparé | Règle de travail, pas preuve administrative indépendante |
| `latitude`, `longitude` | Coordonnées | Utiles pour une carte de points |
