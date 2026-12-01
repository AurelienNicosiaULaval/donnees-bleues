### Variables principales

| Variable | Type | Description | Exemple | Point de vigilance |
|---|---|---|---|---|
| `CD_ORGNS` | numérique | Code unique de l'organisme scolaire | `689007` | Identifie l'école ou l'organisme |
| `NOM_OFFCL_ORGNS` | caractère | Nom officiel de l'organisme | `École exemple` | Nom public, à utiliser avec retenue |
| `CD_IMM` | numérique | Code unique de l'immeuble | `689024` | Identifie le bâtiment |
| `NOM_IMM` | caractère | Nom de l'immeuble | `Immeuble exemple` | Peut différer du nom de l'école |
| `ORDRE_ENS` | caractère | Ordre d'enseignement affiché | `Préscolaire - Primaire` | Une ligne peut combiner plusieurs ordres |
| `PRESC` | numérique | Droit de donner la formation préscolaire | `1` | Indicateur 0/1 |
| `PRIM` | numérique | Droit de donner la formation primaire | `1` | Indicateur 0/1 |
| `SEC` | numérique | Droit de donner la formation secondaire | `0` | Indicateur 0/1 |
| `FORM_PRO` | numérique | Droit de donner la formation professionnelle | `0` | Indicateur 0/1 |
| `ADULTE` | numérique | Droit de donner la formation aux adultes | `0` | Indicateur 0/1 |
| `COORD_X_LL84_IMM` | numérique | Longitude WGS84 de l'immeuble | `-71.21` | Coordonnée du bâtiment, pas du domicile des élèves |
| `COORD_Y_LL84_IMM` | numérique | Latitude WGS84 de l'immeuble | `46.81` | Coordonnée du bâtiment |
| `TYPE_CS` | caractère | Type de réseau public | `Franco` | Francophone, anglophone ou statut particulier |
| `NOM_CS` | caractère | Centre de services scolaire ou commission scolaire | `Centre de services scolaire exemple` | Variable administrative |
| `NOM_REG_ADM` | caractère | Région administrative | `Capitale-Nationale` | Sert au regroupement territorial |
| `lien_ecole_immeuble_id` | caractère | Identifiant local créé par préparation | `689007-689024` | Recréé à partir de `CD_ORGNS` et `CD_IMM` |
| `longitude` | numérique | Nom pédagogique de `COORD_X_LL84_IMM` | `-71.21` | Variable dérivée |
| `latitude` | numérique | Nom pédagogique de `COORD_Y_LL84_IMM` | `46.81` | Variable dérivée |
