### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `annee_edition` | Année du profil financier | Vaut 2024 dans la ressource préparée |
| `annee_donnee` | Année de la donnée source | Vaut 2025 dans la ressource préparée |
| `code_geographique` | Code géographique officiel | À conserver comme texte |
| `municipalite` | Nom de l'organisme municipal | Peut changer dans le temps |
| `region_administrative` | Région administrative | Utile pour les agrégations |
| `mrc` | MRC ou territoire équivalent | Manquant pour certains organismes |
| `population` | Population décrétée | Deux lignes n'ont pas de population publiée |
| `classe_population` | Classe de population | Variable principale pour une activité d'introduction |
| `FIALX01959` | RFU selon le dictionnaire officiel | Numérateur financier |
| `FIALX02005` | Part résidentielle de l'évaluation imposable uniformisée | Ratio publié |
| `FIALX02006` | Part industrielle et commerciale de l'évaluation imposable uniformisée | Ratio publié |
| `FIALX02007` | Part agricole de l'évaluation imposable uniformisée | Ratio publié |
| `FIALX02010` | Évaluation moyenne uniformisée par logement | Ratio publié |
| `FIALX02097` | Indice de RFU par unité d'évaluation imposable et compensable | Indice, pas un classement causal |

Les codes qui débutent par `FIALX` sont définis dans le [dictionnaire officiel des postes du ministère](https://mamh.gouv.qc.ca/fichiersdonneesouvertes/PF-2024-2025-DescriptionPoste.csv). La trousse comprend également le fichier `dictionnaire_postes_profil_financier_2025.csv`.
