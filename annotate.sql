-- =====================================================================
-- FTQ — Annotation des tables Gold pour AI/BI Genie
-- =====================================================================
-- Objectif : donner à Genie le contexte nécessaire (sens des colonnes,
--            jointures, règles métier) pour des réponses fiables.
--
-- Utilisation :
--   1) Charger les CSV du dossier data/ dans des tables (voir bloc 0).
--   2) Ajuster le catalogue / schéma ci-dessous, puis exécuter tout.
--   3) Créer un espace Genie sur ces tables et coller genie_instructions.txt
--      dans « Instructions ».
--
-- Les contraintes PK/FK en Unity Catalog sont informatives (RELY) : elles
-- ne sont pas imposées, mais Genie et l'optimiseur les utilisent pour
-- comprendre les jointures.
-- =====================================================================

-- >>> AJUSTER ICI (catalogue + schéma par défaut) <<<
USE CATALOG trial;
USE SCHEMA ftq_lab;

-- =====================================================================
-- 0) CHARGEMENT DES CSV (exécuter une fois ; adapter le chemin du Volume)
--    Décommenter et remplacer <chemin_volume> par votre Volume UC.
-- =====================================================================
-- SET VAR vol = '/Volumes/trial/ftq_lab/donnees';
-- CREATE OR REPLACE TABLE epargnant                        AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/epargnant.csv',                        format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE transactions                     AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/transactions.csv',                     format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE transaction_type                 AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/transaction_type.csv',                 format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE transaction_origine              AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/transaction_origine.csv',              format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE ga_page_views                    AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/ga_page_views.csv',                    format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE v_segments_produit               AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/v_segments_produit.csv',               format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE v_session_conversion             AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/v_session_conversion.csv',             format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE v_valeur_transaction_quotidienne AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/v_valeur_transaction_quotidienne.csv', format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE app_kpis                         AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/app_kpis.csv',                         format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE app_attribution                  AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/app_attribution.csv',                  format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE app_funnel                       AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/app_funnel.csv',                       format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE app_trend                        AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/app_trend.csv',                        format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE app_pages                        AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/app_pages.csv',                        format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE app_seg_age                      AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/app_seg_age.csv',                      format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE app_seg_occupation               AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/app_seg_occupation.csv',               format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE app_seg_secteur                  AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/app_seg_secteur.csv',                  format => 'csv', header => true, inferSchema => true);
-- CREATE OR REPLACE TABLE app_epargnant_public             AS SELECT * FROM read_files('/Volumes/trial/ftq_lab/donnees/app_epargnant_public.csv',             format => 'csv', header => true, inferSchema => true);

-- =====================================================================
-- 1) COMMENTAIRES DE TABLES
-- =====================================================================
COMMENT ON TABLE epargnant                        IS 'Épargnants FTQ (clients). Une ligne = un épargnant. Renseignements personnels MASQUÉS : date de naissance à l''année, code postal à la RTA, employeur masqué.';
COMMENT ON TABLE transactions                     IS 'Transactions FlexiFonds. Une ligne = une transaction (cotisation, rachat, transfert). Montants en dollars canadiens (CAD).';
COMMENT ON TABLE transaction_type                 IS 'Référentiel des types de transaction (libellé, catégorie, groupe). Joindre via TransactionType_ID.';
COMMENT ON TABLE transaction_origine              IS 'Référentiel des origines/canaux de transaction. Joindre via TransactionOrigine_ID.';
COMMENT ON TABLE ga_page_views                    IS 'Événements Google Analytics — pages vues web. Une ligne = une page vue au sein d''une session. Grain le plus fin pour l''analyse du trafic et de l''attribution.';
COMMENT ON TABLE v_segments_produit               IS 'Vue métier : segmentation par type de produit (nb épargnants, cotisations, montants moyens).';
COMMENT ON TABLE v_session_conversion             IS 'Vue métier au grain session : chaque session GA avec indicateur de conversion (cotisation dans les 30 jours) et attributs de l''épargnant.';
COMMENT ON TABLE v_valeur_transaction_quotidienne IS 'Vue métier : valeur moyenne et totale des transactions par jour. Utiliser pour « valeur moyenne des transactions à une date donnée ».';
COMMENT ON TABLE app_kpis                         IS 'Agrégat de service : KPIs globaux (une seule ligne) affichés dans l''application.';
COMMENT ON TABLE app_attribution                  IS 'Agrégat de service : performance par canal/campagne (sessions, conversions, taux, cotisations).';
COMMENT ON TABLE app_funnel                       IS 'Agrégat de service : entonnoir de conversion (étapes ordonnées par la colonne o).';
COMMENT ON TABLE app_trend                        IS 'Agrégat de service : tendance mensuelle des entrées nettes et de la cotisation moyenne.';
COMMENT ON TABLE app_pages                        IS 'Agrégat de service : pages les plus vues et temps d''engagement moyen.';
COMMENT ON TABLE app_seg_age                      IS 'Agrégat de service : segments par tranche d''âge (sessions, conversions, taux).';
COMMENT ON TABLE app_seg_occupation               IS 'Agrégat de service : segments par occupation (sessions, conversions, taux).';
COMMENT ON TABLE app_seg_secteur                  IS 'Agrégat de service : segments par secteur d''activité (sessions, conversions, taux).';
COMMENT ON TABLE app_epargnant_public             IS 'Vue épargnant généralisée pour ciblage : attributs non identifiants (région, tranche d''âge) + statut de conversion et cotisations.';

-- =====================================================================
-- 2) COMMENTAIRES DE COLONNES (priorité aux colonnes codées / masquées)
-- =====================================================================
-- epargnant
COMMENT ON COLUMN epargnant.NEP                       IS 'Identifiant unique de l''épargnant (clé primaire).';
COMMENT ON COLUMN epargnant.DateNaissance             IS 'Date de naissance MASQUÉE à l''année (jour et mois = 01-01). Utiliser pour l''âge approximatif seulement.';
COMMENT ON COLUMN epargnant.Est_Decede               IS 'Indicateur : l''épargnant est décédé (true/false).';
COMMENT ON COLUMN epargnant.GenreNom                 IS 'Genre déclaré (Masculin, Féminin, Autre).';
COMMENT ON COLUMN epargnant.DateCreation_CRM         IS 'Date de création du dossier dans le CRM.';
COMMENT ON COLUMN epargnant.LangueNom                IS 'Langue de correspondance (Français, Anglais).';
COMMENT ON COLUMN epargnant.CodePostal               IS 'Code postal MASQUÉ : région de tri d''acheminement (RTA) seulement, ex. « H2S *** ». Ne pas tenter de dé-anonymiser.';
COMMENT ON COLUMN epargnant.Employeur                IS 'Employeur MASQUÉ (***). Non disponible pour l''analyse.';
COMMENT ON COLUMN epargnant.PersonnesACharge_Quantite IS 'Nombre de personnes à charge.';
COMMENT ON COLUMN epargnant.ProprietaireOuLocataire  IS 'Statut résidentiel : Propriétaire ou Locataire.';
COMMENT ON COLUMN epargnant.Occupation               IS 'Occupation / profession de l''épargnant.';
COMMENT ON COLUMN epargnant.SecteurActivite          IS 'Secteur d''activité économique de l''épargnant.';

-- transactions
COMMENT ON COLUMN transactions.TransactionEpargnant_ID IS 'Identifiant unique de la transaction (clé primaire).';
COMMENT ON COLUMN transactions.NEP                     IS 'Épargnant concerné (clé étrangère vers epargnant.NEP).';
COMMENT ON COLUMN transactions.TransactionType_ID      IS 'Type de transaction (clé étrangère vers transaction_type.TransactionType_ID).';
COMMENT ON COLUMN transactions.TransactionOrigine_ID   IS 'Origine/canal de la transaction (clé étrangère vers transaction_origine.TransactionOrigine_ID).';
COMMENT ON COLUMN transactions.DateEffective_Date      IS 'Date effective de la transaction. C''est la date à utiliser pour les analyses temporelles.';
COMMENT ON COLUMN transactions.DateReport_Date         IS 'Date de comptabilisation (report) de la transaction.';
COMMENT ON COLUMN transactions.Part_Quantite           IS 'Nombre de parts transigées.';
COMMENT ON COLUMN transactions.ValeurUnitaire_Montant  IS 'Valeur unitaire de la part (CAD).';
COMMENT ON COLUMN transactions.TransactionBrut_Montant IS 'Montant brut de la transaction (CAD), avant taxes.';
COMMENT ON COLUMN transactions.TransactionNet_Montant  IS 'Montant NET de la transaction (CAD), après taxes. Mesure principale pour la valeur des transactions.';
COMMENT ON COLUMN transactions.Est_RachatObligatoire   IS 'Indicateur : rachat obligatoire (true/false).';
COMMENT ON COLUMN transactions.CodeDeCotisation        IS 'Code de cotisation, ex. REER, HORS-REER.';
COMMENT ON COLUMN transactions.Attribution_revenu      IS 'Revenu attribué à la transaction (CAD).';

-- transaction_type / origine (référentiels)
COMMENT ON COLUMN transaction_type.TransactionType_Nom          IS 'Libellé lisible du type de transaction (ex. Cotisation, Rachat).';
COMMENT ON COLUMN transaction_type.TransactionTypeCategorie_Nom IS 'Catégorie du type de transaction.';
COMMENT ON COLUMN transaction_origine.TransactionOrigine_Code   IS 'Code de l''origine/canal de la transaction.';
COMMENT ON COLUMN transaction_origine.TransactionOrigineGroupe_Nom IS 'Groupe/canal marketing de l''origine (regroupement lisible).';

-- ga_page_views
COMMENT ON COLUMN ga_page_views.event_date               IS 'Date de l''événement (page vue).';
COMMENT ON COLUMN ga_page_views.user_pseudo_id           IS 'Identifiant pseudonyme du visiteur (cookie/appareil). Utiliser pour compter les visiteurs uniques.';
COMMENT ON COLUMN ga_page_views.user_id                  IS 'NEP de l''épargnant si connecté/identifié (peut être nul pour un visiteur anonyme).';
COMMENT ON COLUMN ga_page_views.ga_session_id            IS 'Identifiant de session GA. Utiliser pour compter les sessions.';
COMMENT ON COLUMN ga_page_views.page_location            IS 'URL de la page vue.';
COMMENT ON COLUMN ga_page_views.traffic_source_source    IS 'Source de trafic (ex. google, facebook, direct).';
COMMENT ON COLUMN ga_page_views.traffic_source_medium    IS 'Medium de trafic (ex. organic, cpc, email, referral).';
COMMENT ON COLUMN ga_page_views.traffic_source_campaign  IS 'Nom de la campagne marketing.';
COMMENT ON COLUMN ga_page_views.engagement_time_msec_for_page_view IS 'Temps d''engagement sur la page (millisecondes).';

-- vues métier fréquentes
COMMENT ON COLUMN v_session_conversion.converti         IS 'Indicateur de conversion : 1 si l''épargnant a cotisé dans les 30 jours suivant la session, sinon 0.';
COMMENT ON COLUMN v_session_conversion.cotisations_30j  IS 'Montant des cotisations dans les 30 jours suivant la session (CAD).';
COMMENT ON COLUMN v_session_conversion.age_approx       IS 'Âge approximatif (dérivé de l''année de naissance masquée).';
COMMENT ON COLUMN v_valeur_transaction_quotidienne.valeur_moyenne_transaction IS 'Valeur brute moyenne des transactions pour la journée (CAD).';
COMMENT ON COLUMN app_epargnant_public.est_converti     IS 'Indicateur : épargnant ayant au moins une cotisation.';
COMMENT ON COLUMN app_epargnant_public.region           IS 'Région dérivée de la RTA (non identifiante).';
COMMENT ON COLUMN app_epargnant_public.tranche_age      IS 'Tranche d''âge (ex. 25-34, 35-44).';

-- =====================================================================
-- 3) CONTRAINTES PK / FK (informatives — aident Genie à joindre)
-- =====================================================================
ALTER TABLE epargnant           ALTER COLUMN NEP SET NOT NULL;
ALTER TABLE transaction_type    ALTER COLUMN TransactionType_ID SET NOT NULL;
ALTER TABLE transaction_origine ALTER COLUMN TransactionOrigine_ID SET NOT NULL;
ALTER TABLE transactions        ALTER COLUMN TransactionEpargnant_ID SET NOT NULL;

ALTER TABLE epargnant           ADD CONSTRAINT pk_epargnant           PRIMARY KEY (NEP);
ALTER TABLE transaction_type    ADD CONSTRAINT pk_transaction_type    PRIMARY KEY (TransactionType_ID);
ALTER TABLE transaction_origine ADD CONSTRAINT pk_transaction_origine PRIMARY KEY (TransactionOrigine_ID);
ALTER TABLE transactions        ADD CONSTRAINT pk_transactions        PRIMARY KEY (TransactionEpargnant_ID);

ALTER TABLE transactions ADD CONSTRAINT fk_tx_epargnant FOREIGN KEY (NEP)                   REFERENCES epargnant(NEP);
ALTER TABLE transactions ADD CONSTRAINT fk_tx_type      FOREIGN KEY (TransactionType_ID)    REFERENCES transaction_type(TransactionType_ID);
ALTER TABLE transactions ADD CONSTRAINT fk_tx_origine   FOREIGN KEY (TransactionOrigine_ID) REFERENCES transaction_origine(TransactionOrigine_ID);

-- =====================================================================
-- 4) EXEMPLES DE REQUÊTES (à ajouter comme « Instructions / requêtes de
--    confiance » dans l'espace Genie — question -> SQL)
--    Copier chaque paire dans Genie ; ne pas s'attendre à ce que Genie
--    lise ce bloc automatiquement.
-- =====================================================================

-- Q : Quelle est la tendance mensuelle des entrées nettes ?
-- SELECT date_trunc('month', DateEffective_Date) AS mois,
--        sum(TransactionNet_Montant) AS entrees_nettes
-- FROM transactions GROUP BY 1 ORDER BY 1;

-- Q : Quels canaux convertissent le mieux ?
-- SELECT traffic_source_source AS source, traffic_source_medium AS medium,
--        count(distinct ga_session_id) AS sessions
-- FROM ga_page_views GROUP BY 1,2 ORDER BY sessions DESC;

-- Q : Valeur moyenne des transactions à une date donnée (ex. 8 février 2025) ?
-- SELECT valeur_moyenne_transaction
-- FROM v_valeur_transaction_quotidienne
-- WHERE date_transaction = DATE'2025-02-08';

-- Q : Segmentation par type de produit ?
-- SELECT produit, epargnants, nb_cotisations, cotisation_moyenne
-- FROM v_segments_produit ORDER BY montant_total DESC;

-- Q : Combien de visiteurs uniques depuis une date donnée ?
-- SELECT count(distinct user_pseudo_id) AS visiteurs_uniques,
--        count(distinct ga_session_id) AS sessions
-- FROM ga_page_views WHERE event_date >= DATE'2025-02-09';

-- Q : Taux de conversion par tranche d'âge ?
-- SELECT label AS tranche_age, sessions, conversions, taux
-- FROM app_seg_age ORDER BY taux DESC;
