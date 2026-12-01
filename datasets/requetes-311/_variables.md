### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `id_unique` | Identifiant de demande | Non manquant dans l'échantillon préparé |
| `nature` | Requête, plainte ou commentaire | Les lignes `Information` sont exclues |
| `activite` | Type de demande | 618 activités distinctes dans l'échantillon |
| `arrondissement` | Arrondissement administratif | 33 valeurs distinctes, incluant des regroupements administratifs |
| `arrondissement_geo` | Arrondissement géographique | 32 valeurs distinctes non manquantes |
| `date_creation` | Date et heure de création | Sert aux agrégations temporelles |
| `annee_creation`, `mois_creation` | Variables temporelles préparées | Utiles pour les graphiques mensuels |
| `provenance_originale` | Canal de provenance | Téléphone, mobile, personne, internet, courriel et autres |
| `longitude`, `latitude` | Coordonnées publiées | 99,91 % des lignes préparées ont des coordonnées |
| `coordonnees_disponibles` | Indicateur préparé | À filtrer avant cartographie |
| `dernier_statut` | Statut le plus récent | Décrit le suivi administratif |
| `delai_statut_jours` | Délai entre création et dernier statut | Variable exploratoire, sensible aux processus internes |
