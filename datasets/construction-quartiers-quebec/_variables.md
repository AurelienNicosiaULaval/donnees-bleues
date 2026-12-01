### Variables principales

| Variable | Fichier | Description | Origine |
|---|---|---|---|
| `numero_permis` | permis | Numéro du permis | Variable officielle, nom nettoyé |
| `date_delivrance` | permis | Date de délivrance du permis | Variable officielle, convertie en date ISO |
| `domaine` | permis | Domaine de l'intervention du permis | Variable officielle |
| `type_permis` | permis | Type de permis émis | Variable officielle |
| `longitude`, `latitude` | permis | Coordonnées du permis | Variables officielles |
| `type_batiment` | bâtiments | Type de bâtiment publié | Variable officielle |
| `geometrie` | bâtiments, quartiers | Géométrie WKT | Variable officielle |
| `id_quartier`, `nom_quartier` | agrégé | Identifiant et nom du quartier | Variables officielles du fichier quartiers |
| `nombre_permis` | agrégé | Nombre de permis appariés au quartier | Compte dérivé par jointure spatiale |
| `nombre_batiments` | agrégé | Nombre de bâtiments appariés au quartier | Compte dérivé par jointure spatiale |
| `superficie_empreintes_batiments_m2` | agrégé | Somme des superficies des empreintes de bâtiments | Calcul dérivé des géométries officielles |
| `part_superficie_batie` | agrégé | Part de la superficie du quartier occupée par les empreintes | Ratio dérivé |

Le dictionnaire complet est écrit dans `data/processed/construction-quartiers-quebec/dictionnaire_variables.csv` par le script de préparation.
