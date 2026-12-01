### Variables principales

| Variable préparée | Rôle | Point de vigilance |
|---|---|---|
| `no_bqma` | Identifiant de station | Clé principale pour regrouper les observations |
| `hydronyme` | Nom du cours d'eau | 16 valeurs manquantes dans la table préparée |
| `type_station` | Type de station | Trois codes observés : RR, AU et RF |
| `type_suivi` | Durée ou forme du suivi | 12 mois, 8 mois, 6 mois ou autre |
| `annee` | Année de fin de suivi | Période couverte de 2000 à 2024 |
| `iqbp_med` | Indice médian IQBP | Score de 0 à 98 dans la table préparée |
| `ptot_med_mgl` | Phosphore total médian en mg/l | 12 valeurs manquantes, distribution très asymétrique |
| `ntot_med_mgl` | Azote total médian en mg/l | 237 valeurs manquantes |
| `nox_med_mgl` | Nitrites et nitrates médians en mg/l | Aucune valeur manquante dans la table préparée |
| `chla_med_ugl` | Chlorophylle a médiane en microgrammes/l | 86 valeurs manquantes |
| `cf_med_ufc` | Coliformes fécaux médians en UFC/100 ml | Variable très asymétrique |
| `latitude`, `longitude` | Coordonnées de station | Coordonnées complètes dans les 6 990 lignes préparées |
| `bv_n1m` | Bassin versant de niveau 1 | 887 valeurs non renseignées |
| `superf_tot_km2` | Superficie totale drainée | Disponible après jointure avec `ad_s.csv` |
| `pc_agricole` | Pourcentage agricole de l'aire de drainage | Variable de contexte, pas une preuve causale |
