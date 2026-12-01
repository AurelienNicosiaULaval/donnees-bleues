### Variables principales

| Variable | Type | Description | Exemple | Point de vigilance |
|---|---|---|---|---|
| `Code_Cs` | numérique | Code du centre de services scolaire ou de la commission scolaire | `711000` | Identifiant administratif |
| `Nom_Cs` | caractère | Nom du centre de services scolaire ou de la commission scolaire | `Centre de services scolaire exemple` | Ne pas utiliser pour comparer des personnes |
| `Code_Org` | numérique | Code de l'école ou de l'organisme | `711002` | Identifiant administratif |
| `Nom_Org` | caractère | Nom de l'école | `École primaire exemple` | Donnée publique, mais sensible en communication |
| `IMSE` | numérique | Indice de milieu socioéconomique | `10.4` | Absent quand `Diffusion == "NON"` |
| `Rang_Decile_IMSE` | numérique | Décile de l'IMSE | `9` | Rang relatif, pas mesure absolue |
| `SFR` | numérique | Indice du seuil de faible revenu | `1.33` | Absent quand `Diffusion == "NON"` |
| `Rang_Decile_SFR` | numérique | Décile du SFR | `2` | Rang relatif selon le SFR |
| `Nbre_Eleves` | numérique | Nombre total d'élèves | `250` | Effectif de l'école, pas dénominateur de familles |
| `Diffusion` | caractère | Indique si les indices sont diffusés | `OUI` | Définit l'échantillon analysable |
| `Annee_Scol` | caractère | Année scolaire | `2025-2026` | Une seule année dans ce CSV |
| `diffusion_indices` | logique | Variable locale indiquant si les indices sont diffusés | `TRUE` | Variable dérivée |
| `groupe_imse` | caractère | Regroupement pédagogique des déciles IMSE | `Déciles 8 à 10` | Variable dérivée |
