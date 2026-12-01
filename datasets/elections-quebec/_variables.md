| Variables | Définition | Point à vérifier |
|---|---|---|
| `election_id`, `district_id` | Identifiants du scrutin et de la circonscription contextualisée par carte électorale | Les noms seuls ne suffisent pas pour joindre deux éditions. |
| `candidate_id`, `candidate_code`, `first_name`, `last_name` | Identifiant contextualisé, code, prénom et nom publiés | Une candidature ne constitue pas un identifiant de personne valable entre scrutins. |
| `party_id`, `party_code`, `party_abbreviation` | Identifiant contextualisé, code et abréviation du groupe politique | Les codes ne sont pas présumés permanents entre élections. |
| `votes` | Votes valides attribués à la candidature | Les bulletins rejetés sont documentés dans `turnout`. |
| `vote_share_source_pct`, `vote_share_pct` | Pourcentage publié et pourcentage calculé à partir des votes valides de la circonscription | Le premier peut être arrondi; le second est une valeur dérivée. |
| `lead_votes_source`, `rank_descriptive` | Avance publiée et rang calculé selon le nombre de votes | Le rang est descriptif et ne remplace pas une déclaration officielle d’élection. |
| `elected_source` | Indicateur nominatif d’élection lorsqu’il est publié | Absent de la version de référence, ce champ reste `NA`, même dans la capture finale. |
| `source_id`, `snapshot_id`, `observed_at`, `retrieved_at` | Source, capture et horodatages de consultation et de récupération en UTC | Sélectionner la dernière capture de chaque source avant d’additionner les votes. |
| `source_updated_at`, `data_status` | Mise à jour annoncée par le producteur et statut de la donnée | La dernière capture de référence porte `final`; la première peut différer selon la circonscription. |
