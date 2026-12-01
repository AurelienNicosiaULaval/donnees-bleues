### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `arrondissement` | Arrondissement publié | 13 arrondissements dans le fichier consolidé |
| `emplacement` | Type d'emplacement | Libellés hétérogènes à nettoyer selon la question |
| `essence_fr` | Nom français de l'essence | 795 valeurs distinctes non manquantes |
| `essence_latin` | Nom latin | Utile pour regrouper ou valider les noms |
| `dhp` | Diamètre à hauteur de poitrine | Médiane observée : 19 |
| `date_releve_plausible` | Date de relevé après contrôle minimal | 39 dates de relevé non plausibles selon la règle de préparation |
| `date_plantation_plausible` | Date de plantation après contrôle minimal | 40,2 % des dates de plantation sont manquantes |
| `longitude`, `latitude` | Coordonnées publiées | 2 lignes sans coordonnées |
| `coordonnees_disponibles` | Indicateur préparé | Ne garantit pas que la localisation est exacte |
