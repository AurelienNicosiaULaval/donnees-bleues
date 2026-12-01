### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `categorie` | Catégorie d'acte criminel | Catégorie administrative publiée |
| `date` | Date de l'acte enregistré | Utile seulement après agrégation |
| `annee`, `mois` | Variables temporelles préparées | 2026 est une année partielle dans le fichier |
| `quart` | Jour, soir ou nuit | Catégorie temporelle grossière |
| `pdq` | Poste de quartier | Découpage opérationnel, pas classement social |
| `longitude`, `latitude` | Coordonnées publiées | 58 974 lignes n'ont pas de coordonnées |
| `localisation_disponible` | Indicateur préparé | Ne pas interpréter comme qualité d'enquête |
