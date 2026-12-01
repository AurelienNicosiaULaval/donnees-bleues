### Variables principales

| Variable source | Rôle pédagogique | Remarque |
|---|---|---|
| `CREATION_DATE_TIME` | Date et heure de l'événement | Base pour les analyses par heure, jour, mois et saison |
| `DESCRIPTION_GROUPE` | Groupe d'intervention | Regroupe les types d'interventions en grandes catégories |
| `INCIDENT_TYPE_DESC` | Type d'incident | Niveau plus détaillé que `DESCRIPTION_GROUPE` |
| `CASERNE` | Caserne responsable du territoire | Variable opérationnelle et territoriale |
| `NOM_VILLE` | Ville où l'événement est survenu | Utile pour distinguer Montréal et les villes liées à l'agglomération |
| `NOM_ARROND` | Arrondissement | Base pour les comparaisons territoriales |
| `DIVISION` | Division du SIM | Découpage opérationnel |
| `LATITUDE` | Latitude approximative | Position obfusquée, à utiliser avec prudence |
| `LONGITUDE` | Longitude approximative | Position obfusquée, à utiliser avec prudence |
| `NOMBRE_UNITES` | Nombre de véhicules déployés | Variable quantitative discrète, utile pour un indicateur de mobilisation |
