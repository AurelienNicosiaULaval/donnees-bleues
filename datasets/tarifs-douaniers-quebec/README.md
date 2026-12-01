# Tarifs douaniers, prix et commerce au Québec

Édition 20261005T200817Z préparée le 5 octobre 2026.

Cette édition réunit trois objets : des listes de surtaxes canadiennes, des prix moyens de détail au Québec et des flux mensuels de commerce international. Ils gardent des unités et des clés distinctes. Une variation commune ne constitue pas une preuve causale.

## Reproduire les graphiques

Extraire la trousse complète, ouvrir Donnees-bleues.Rproj et installer les bibliothèques à l'aide du script fourni. Exécuter datasets/tarifs-douaniers-quebec/activite-lire-tarifs.R depuis la racine du projet. Le script travaille hors ligne, conserve les codes comme texte et produit quatre graphiques ainsi que deux tableaux de contrôle dans outputs/tarifs-douaniers-quebec/.

Dans le dépôt du site, Rscript scripts/prepare_datasets.R tarifs-douaniers-quebec vérifie les empreintes de la version figée et prépare les fichiers de travail. Le script preparation.R ne prétend pas reconstituer une ancienne page Internet à partir de son état actuel.

## Acquisition et versionnement

collecte-initiale.R documente la collecte initiale des contre-tarifs et des prix. collecte-commerce.R télécharge le tableau complet 12-10-0175-01 et retient le Québec à partir de janvier 2017. Les adresses consultées, heures disponibles et SHA-256 sont dans captures_sources.csv. Les pages intégrales ne sont pas redistribuées. La capture initiale contenait un échec TLS pour la Gazette; une acquisition ultérieure réussie a fourni l'annexe analysée. L'ancien échec ne devient pas une réussite rétroactive.

Les tables extraites et publiées sont des éditions immuables. Une nouvelle collecte doit créer un nouveau dossier daté. Les dates d'annonce, de publication d'un texte, d'effet d'une mesure et de consultation restent distinctes.

## Couverture

Le fichier couverture.csv distingue les données intégrées des sources seulement inventoriées. Les tarifs ordinaires, tous les régimes étrangers, les exemptions et les remises ne sont pas intégrés exhaustivement. Les quatre articles de presse constituent une sélection éditoriale et non un corpus représentatif. Aucune veille automatique n'est configurée.

Les catégories et groupes de partenaires du commerce peuvent se recouvrir. Sélectionner un total ou ses composantes avant de sommer. Exportations nationales et exportations totales ne sont pas interchangeables. Les agrégats de l'ISQ cités dans l'analyse ne sont pas distribués comme une table de données dans cette édition.

## Réutilisation

Consulter DATA_LICENSE.md et DICTIONNAIRE.md. Les scores pédagogiques sont une appréciation éditoriale; aucun usage en classe n'est documenté.

## Tables de l’édition du 5 octobre 2026

| Ensemble | Contenu de l'édition du 5 octobre 2026 | Unité |
|---|---|---|
| Contre-tarifs | 2774 observations dans trois panneaux historiques; 648 lignes dans le panneau du 8 septembre 2026 | Code canadien à huit chiffres et panneau |
| Décret DORS/2026-186 | 335 codes des annexes 1 à 3, avec leurs taux rapprochés de la liste | Code et annexe |
| Prix au Québec | 12650 observations, 110 produits, janvier 2017 à juillet 2026 | Produit, conditionnement et mois |
| Commerce au Québec | 86710 observations, 13 catégories et 29 partenaires, janvier 2017 à juillet 2026 | Mois, catégorie SCPAN, partenaire et sens du commerce |
| Documentation | Sources, captures, contrôles, actualité et chronologie | Grain propre à chaque table |

Les fichiers de prix et de commerce proviennent des tableaux [18-10-0245-01](https://doi.org/10.25318/1810024501-fra) et [12-10-0175-01](https://doi.org/10.25318/1210017501-fra) de Statistique Canada (2026). La liste de contre-mesures provient du [ministère des Finances](https://www.canada.ca/fr/ministere-finances/programmes/politiques-finances-echanges-internationaux/reponse-canada-droits-douane-americains/liste-complete-produits-americains-assujettis-contre-mesures-tarifaires.html); les annexes sont extraites de la [Gazette du Canada, DORS/2026-186](https://gazette.gc.ca/rp-pr/p2/2026/2026-09-23/html/sor-dors186-fra.html).

## Fichiers et reproductibilité

| Fichier | Lignes | Colonnes |
|---|---:|---:|
| [observations_contre_tarifs.csv](downloads/20261005T200817Z/observations_contre_tarifs.csv) | 2774 | 19 |
| [contre_tarifs_20260908.csv](downloads/20261005T200817Z/contre_tarifs_20260908.csv) | 648 | 19 |
| [prix_moyens_quebec.csv](downloads/20261005T200817Z/prix_moyens_quebec.csv) | 12650 | 18 |
| [annexes_2026.csv](downloads/20261005T200817Z/annexes_2026.csv) | 335 | 9 |
| [commerce_quebec.csv](downloads/20261005T200817Z/commerce_quebec.csv) | 86710 | 22 |
| [actualite.csv](downloads/20261005T200817Z/actualite.csv) | 4 | 12 |
| [evenements.csv](downloads/20261005T200817Z/evenements.csv) | 6 | 9 |
| [sources.csv](downloads/20261005T200817Z/sources.csv) | 32 | 10 |
| [couverture.csv](downloads/20261005T200817Z/couverture.csv) | 7 | 3 |
| [captures_sources.csv](downloads/20261005T200817Z/captures_sources.csv) | 10 | 8 |
| [controles_qualite.csv](downloads/20261005T200817Z/controles_qualite.csv) | 6 | 3 |

La [base SQLite](downloads/20261005T200817Z/tarifs_quebec.sqlite) contient les onze tables. Le [dictionnaire](downloads/20261005T200817Z/DICTIONNAIRE.md), la [notice de réutilisation](downloads/20261005T200817Z/DATA_LICENSE.md) et les [empreintes](downloads/20261005T200817Z/empreintes.csv) accompagnent cette édition figée. La trousse de classe contient les CSV et un script qui refait quatre graphiques hors ligne.

Le script de préparation contrôle les empreintes, les nombres de lignes, les colonnes et le rapprochement du décret avec la liste. Les scripts de collecte permettent de nouvelles acquisitions; une page actuelle ne suffit pas à reconstruire ses anciens états. Aucune veille automatique n'est activée.

## Lire les graphiques dans le temps

L'[activité](https://donneesbleues.ca/datasets/tarifs-douaniers-quebec/activite-lire-tarifs.html) construit une trajectoire en escalier de la surtaxe sur le code 7206.10.00, des indices de prix pour trois produits et des courbes mensuelles de commerce. Le [billet d'analyse](https://donneesbleues.ca/resources/billet-tarifs-douaniers-2026.html) confronte ces données à une sélection de nouvelles récentes.

La surtaxe indiquée n'est pas la facture douanière effective : les exemptions, remises, traitements préférentiels et règles de cumul ne sont pas intégralement résolus. Les annexes du nouveau décret donnent 335 codes; les 313 autres lignes du panneau récapitulatif correspondent à l'ensemble acier/aluminium. Le panneau n'est donc pas une seule annexe juridique.

## Limites de comparaison

Une ligne absente dans un panneau ne signifie pas un taux nul. Les panneaux de périodes différentes ne doivent pas être additionnés. Une interdiction d'importation est un autre type de mesure et n'est pas convertie en taux fictif.

Les prix moyens ne constituent pas un indice à panier constant. Statistique Canada signale notamment un élargissement de la couverture en janvier 2024. Les libellés ne renseignent pas l'origine douanière des marchandises; aucune correspondance avec les codes SH n'est imputée. Les dernières observations de juillet 2026 précèdent les contre-mesures de septembre.

Le commerce est en milliers de dollars courants, sur base douanière et sans désaisonnalisation. Le tableau distingue les importations des exportations nationales, qui ne comprennent pas ici les réexportations. Les pays et groupes peuvent se recouvrir; le total ne doit pas être additionné à ses composantes. Les importations sont révisables, et leur attribution provinciale ne prouve pas une consommation finale dans cette province. Voir les [concepts du commerce international, Statistique Canada](https://www150.statcan.gc.ca/n1/pub/71-607-x/2021004/concepts-fra.htm).

Le fichier `couverture.csv` conserve les travaux restant à réaliser : tarifs ordinaires, régimes étrangers complets, flux détaillés par code SH et résolution des exceptions. Cette édition documente les faits disponibles sans estimer l'effet causal des tarifs sur les ménages ou les entreprises.
