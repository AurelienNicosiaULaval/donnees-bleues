### Variables principales

| Variable | Type | Description | Exemple | Point de vigilance |
|---|---|---|---|---|
| `indicateur` | caractère | Feuille d'origine du XLSX | `Taux de chômage` | Huit indicateurs distincts |
| `date` | date | Premier jour du mois de référence | `2026-10-01` | Sert à ordonner les séries |
| `periode_source` | caractère | Libellé source de la période | `Octobre 20263` | Peut inclure un appel de note |
| `annee` | entier | Année extraite du libellé source | `2026` | Variable dérivée |
| `mois` | entier | Mois extrait du libellé source | `10` | Variable dérivée |
| `mois_nom` | caractère | Mois en français | `Octobre` | Utile pour l'affichage |
| `appel_note_periode` | caractère | Appel de note accolé à la période, si présent | `3` | Signale une note méthodologique |
| `territoire` | caractère | Québec ou région administrative | `Montréal` | `Côte-Nord et Nord-du-Québec` est combiné |
| `unite` | caractère | Unité de mesure | `k`, `%` | `k` signifie milliers de personnes |
| `valeur_brute` | caractère | Valeur telle que lue dans le XLSX | `3,2*` | Conserve les marques de qualité |
| `indicateur_qualite` | caractère | Code de qualité extrait de la valeur | `*`, `F` | `F` devient une valeur numérique manquante |
| `valeur` | numérique | Valeur analysable en R | `3.2` | À interpréter avec `unite` |
