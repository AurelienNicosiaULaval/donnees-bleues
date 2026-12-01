### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `no_doc` | Numéro du document délivré | Un document peut regrouper plusieurs sites |
| `site_id` | Identifiant du site dans le fichier | Clé technique |
| `nombre_sites_document` | Nombre de sites liés au document | Utile pour repérer les documents multi-sites |
| `nom_intervenant` | Destinataire de l'autorisation | Les noms peuvent demander une normalisation |
| `volume_autorise_l_j` | Volume maximal autorisé en litres par jour | Ce n'est pas un volume réellement prélevé |
| `volume_autorise_m3_j` | Conversion en mètres cubes par jour | Plus lisible pour les graphiques |
| `precision_volume` | Condition ou précision relative au volume | Très souvent manquante |
| `provenance_eau` | Souterraine, surface ou activités de dénoyage | Variable principale d'agrégation |
| `longitude`, `latitude` | Coordonnées des sites | Toutes les lignes préparées ont des coordonnées |

Les [métadonnées du MELCCFP (2025)](https://www.donneesquebec.ca/recherche/dataset/d9564fe0-6d50-4f89-b12e-47a461e1f68e/resource/24b357f1-fd58-44a7-8cd3-7098645ae907/download/md_prelevementseauautorises.pdf) décrivent des conditions communes à plusieurs sites. L’absence de texte dans `precision_volume` ne prouve pas l’absence de condition. Cette activité ne calcule pas de total autorisé.
