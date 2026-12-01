### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `bibliotheque` | Nom de la bibliothèque ou du centre régional | Identifiant lisible, pas une clé statistique parfaite |
| `region_administrative` | Région administrative publiée | Une ligne sans région, soit Bibliothèque et Archives nationales du Québec |
| `population_desservie` | Population associée au service | Dénominateur des ratios; une ligne sans population |
| `categorie_bibliotheque` | Type institutionnel publié | 11 valeurs manquantes |
| `modalites_abonnement` | Modalités d'abonnement publiées | 11 valeurs manquantes |
| `visites_total` | Nombre total de visites | Volume à rapporter à la population pour comparer |
| `prets_total` | Nombre total de prêts | Volume de service, sensible à la taille de la population |
| `usagers_inscrits_total` | Nombre d'usagers inscrits | Peut être transformé en proportion par habitant |
| `activites_total` | Nombre total d'activités | 4 valeurs manquantes |
| `depenses_fonctionnement_total` | Dépenses de fonctionnement déclarées | Comparaison prudente requise |
| `visites_par_habitant` | Ratio préparé | Calculé seulement si la population est disponible et positive |
| `prets_par_habitant` | Ratio préparé | Même règle de dénominateur |
| `depenses_par_habitant` | Ratio préparé | Dépend des dépenses déclarées et de la population desservie |

[Consulter le dictionnaire CSV publié par le producteur sur Données Québec](https://www.donneesquebec.ca/recherche/dataset/231a38a8-f28e-4bef-82ea-dc98a14c1b6f/resource/25bddc87-e71a-4668-bb37-55b30003dd55/download/dictionnaire-des-donnees.csv).
