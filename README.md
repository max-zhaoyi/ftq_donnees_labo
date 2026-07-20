# FTQ — Données du laboratoire AI/BI (couche Gold)

Jeu de données **synthétique** pour le laboratoire marketing AI/BI du Fonds de solidarité FTQ.
Toutes les données sont fictives. Les colonnes contenant des renseignements personnels (RP)
des épargnants sont **masquées à la source** via Unity Catalog :

- `DateNaissance` → année seulement (jour/mois = `-01-01`)
- `CodePostal` → région de tri d'acheminement (RTA) seulement, ex. `H2S ***`
- `Employeur` → masqué (`***`)

Les fichiers proviennent de la **couche Gold** du pipeline médaillon (Bronze → Silver → Gold)
et représentent les tables consommées par l'application et par Genie.

## Fichiers (`data/`)

### Tables analytiques principales (vues matérialisées Gold)
| Fichier | Lignes | Description |
|---|---|---|
| `epargnant.csv` | 2 500 | Épargnants (RP masqués) |
| `transactions.csv` | 41 319 | Transactions FlexiFonds |
| `transaction_type.csv` | 10 | Référentiel des types de transaction |
| `transaction_origine.csv` | 8 | Référentiel des origines de transaction |
| `ga_page_views.csv` | 65 773 | Événements / pages vues Google Analytics |

### Vues métier (Gold)
| Fichier | Lignes | Description |
|---|---|---|
| `v_segments_produit.csv` | 5 | Segmentation par type de produit |
| `v_session_conversion.csv` | 5 409 | Conversion au niveau session |
| `v_valeur_transaction_quotidienne.csv` | 2 540 | Valeur moyenne des transactions par jour |

### Agrégats de service de l'application
| Fichier | Lignes | Description |
|---|---|---|
| `app_kpis.csv` | 1 | KPIs globaux |
| `app_attribution.csv` | 10 | Attribution par canal |
| `app_funnel.csv` | 3 | Entonnoir de conversion |
| `app_trend.csv` | 84 | Tendance mensuelle |
| `app_pages.csv` | 12 | Pages les plus vues |
| `app_seg_age.csv` | 4 | Segments par tranche d'âge |
| `app_seg_occupation.csv` | 16 | Segments par occupation |
| `app_seg_secteur.csv` | 12 | Segments par secteur d'activité |
| `app_epargnant_public.csv` | 2 500 | Vue épargnant généralisée (région, tranche d'âge) |

## Utilisation avec Genie (contexte / annotation)

Pour que Genie donne de bonnes réponses, annotez les tables après les avoir chargées :

1. **`annotate.sql`** — commentaires de tables/colonnes, contraintes PK/FK (jointures)
   et exemples de requêtes. Ajustez `USE CATALOG` / `USE SCHEMA` en haut du fichier,
   puis exécutez-le. Un bloc de chargement `read_files` (commenté) est fourni.
2. **`genie_instructions.txt`** — à coller dans le champ **« Instructions »** de
   l'espace Genie : langue, période des données, vocabulaire métier, jointures et
   tables à privilégier selon la question.
3. **`functions.sql`** — fonctions UC (outils déterministes) que Genie peut
   appeler pour les questions paramétrées (valeur moyenne à une date, visiteurs
   uniques depuis une date, entrées nettes par mois, performance par canal).
   Exécuter après `annotate.sql`, puis ajouter les fonctions comme outils dans
   l'espace Genie.

> Genie lit automatiquement les commentaires et les contraintes (couche Unity Catalog),
> mais **pas** le fichier d'instructions ni les exemples de requêtes — ceux-ci se
> collent manuellement dans l'espace Genie.

_Données générées pour démonstration. Aucune donnée réelle d'épargnant._
