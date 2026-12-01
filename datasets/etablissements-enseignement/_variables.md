### Variables principales

| Variable préparée | Utilisation | Point de vigilance |
|---|---|---|
| `nom` | Nom principal harmonisé | Peut provenir du nom de l'organisme ou de l'immeuble |
| `nom_organisme` | Nom de l'organisme | Disponible selon la ressource |
| `nom_immeuble` | Nom de l'immeuble | Disponible surtout pour les ressources liées aux immeubles |
| `municipalite` | Regroupement municipal | Les noms doivent être traités comme des libellés sources |
| `mrc` | Regroupement territorial | Variable incomplète selon les ressources |
| `region_administrative` | Comparaison régionale | 7 847 lignes préparées n'ont pas de région administrative |
| `ordre_enseignement` | Ordre ou combinaison d'ordres | Variable absente pour certaines unités |
| `longitude`, `latitude` | Cartographie ponctuelle | Toutes les lignes préparées ont des coordonnées |
| `has_coordinates` | Indicateur de coordonnées complètes | Vaut vrai pour les 14 067 lignes préparées |
| `has_region` | Indicateur de région non manquante | À utiliser avant une analyse régionale |
