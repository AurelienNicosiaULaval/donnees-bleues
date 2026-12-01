### Variables principales

| Variable | Type | Description | Exemple | Point de vigilance |
|---|---|---|---|---|
| `Nom_exploitant` | caractère | Nom légal ou administratif de l'exploitant | `EXPLOITANT EXEMPLE` | Donnée publique, mais nominative |
| `Raison_sociale` | caractère | Nom commercial de l'établissement | `NOM COMMERCIAL` | Peut être absent ou différer du nom légal |
| `Description_infraction` | caractère | Description textuelle de l'infraction | `LES LIEUX ... DOIVENT ETRE PROPRES` | Texte long, souvent en majuscules et sans accents |
| `Adresse_lieu_infraction` | caractère | Adresse associée au lieu d'infraction | `123 RUE EXEMPLE MONTREAL` | À utiliser avec prudence dans les cartes et exemples publics |
| `Type_etablissement` | caractère | Catégorie administrative de l'établissement | `RESTAURANT` | Catégories à nettoyer avant comparaison |
| `Date_infraction` | date | Date de l'infraction | `2021-11-09` | Ne pas confondre avec la date de jugement |
| `Date_jugement` | date | Date du jugement | `2023-03-13` | Peut être longtemps après l'infraction |
| `Date_publication` | date | Date de publication dans le registre | `2023-03-13` | Sert souvent d'axe temporel public |
| `Amende` | caractère | Montant d'amende tel qu'affiché | `5 000 $` | À convertir avant analyse numérique |
| `SOC_NOM_ARTCL_INFRC` | caractère | Nature ou regroupement de l'infraction | `INSALUBRITE` | Des valeurs peuvent être manquantes |
| `amende_num` | numérique | Montant d'amende après préparation locale | `5000` | Variable dérivée, non présente dans la version brute |
| `ville_montreal` | logique | Détection simple de Montréal dans l'adresse | `TRUE` | Détection approximative par chaîne de caractères |
| `delai_infraction_jugement_jours` | entier | Délai entre infraction et jugement | `489` | Mesure administrative, pas un délai sanitaire |
| `delai_jugement_publication_jours` | entier | Délai entre jugement et publication | `0` | Peut varier selon les dossiers |
