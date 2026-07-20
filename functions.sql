-- =====================================================================
-- FTQ — Fonctions UC (outils déterministes pour Genie)
-- =====================================================================
-- Ces fonctions SQL enregistrées dans Unity Catalog deviennent des OUTILS
-- que Genie peut appeler directement pour les questions paramétrées
-- (ex. « à une date donnée »), au lieu de composer du SQL à la volée.
-- Cela améliore nettement la fiabilité des réponses paramétrées.
--
-- Prérequis : avoir exécuté annotate.sql (tables + vues chargées).
-- Ajuster le catalogue / schéma ci-dessous, puis exécuter tout le fichier.
--
-- Dans l'espace Genie : ajouter ces fonctions comme « Instructions / outils »
-- (fonctions SQL) pour que Genie les utilise.
-- =====================================================================

-- >>> AJUSTER ICI <<<
USE CATALOG trial;
USE SCHEMA ftq_lab;

-- ---------------------------------------------------------------------
-- 1) Valeur moyenne des transactions à une DATE donnée (scalaire, CAD)
--    Ex. Genie : « Quelle est la valeur moyenne des transactions le 8 février 2025 ? »
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION valeur_moyenne_transaction(p_date DATE)
RETURNS DECIMAL(18,2)
COMMENT 'Valeur brute moyenne des transactions pour une date donnée (CAD). Ex: valeur_moyenne_transaction(DATE''2025-02-08'').'
RETURN SELECT max(valeur_moyenne_transaction)
       FROM v_valeur_transaction_quotidienne
       WHERE date_transaction = p_date;

-- ---------------------------------------------------------------------
-- 2) Visiteurs uniques + sessions DEPUIS une date (table)
--    Ex. Genie : « Combien de visiteurs uniques depuis le 9 février 2025 ? »
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION visiteurs_uniques_depuis(p_date DATE)
RETURNS TABLE(visiteurs_uniques BIGINT, sessions BIGINT, premiere_visite DATE, derniere_visite DATE)
COMMENT 'Nombre de visiteurs uniques et de sessions depuis une date donnée (incluse) jusqu''à la fin des données.'
RETURN SELECT count(distinct user_pseudo_id), count(distinct ga_session_id),
              min(event_date), max(event_date)
       FROM ga_page_views
       WHERE event_date >= p_date;

-- ---------------------------------------------------------------------
-- 3) Entrées nettes par mois (table), filtre optionnel par année
--    Ex. Genie : « Montre la tendance mensuelle des entrées nettes en 2025 »
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION entrees_nettes_par_mois(p_annee INT DEFAULT NULL)
RETURNS TABLE(mois DATE, entrees_nettes DECIMAL(18,2), nb_transactions BIGINT)
COMMENT 'Entrées nettes mensuelles (somme de TransactionNet_Montant). Filtre optionnel par année (NULL = toutes).'
RETURN SELECT date_trunc('month', DateEffective_Date)::date AS mois,
              sum(TransactionNet_Montant), count(*)
       FROM transactions
       WHERE p_annee IS NULL OR year(DateEffective_Date) = p_annee
       GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------
-- 4) Performance par canal (table), seuil optionnel de sessions
--    Ex. Genie : « Quels canaux ont au moins 100 sessions et leur taux ? »
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION performance_canal(p_min_sessions INT DEFAULT 0)
RETURNS TABLE(source STRING, medium STRING, sessions BIGINT, conversions BIGINT, taux_pct DOUBLE)
COMMENT 'Performance par canal (source/medium): sessions, conversions et taux (%). Filtre optionnel sur un minimum de sessions.'
RETURN SELECT source, medium, sessions, conversions,
              round(100.0*conversions/nullif(sessions,0),2)
       FROM app_attribution
       WHERE sessions >= p_min_sessions
       ORDER BY sessions DESC;

-- =====================================================================
-- Tests de validation (décommenter pour vérifier) :
-- SELECT valeur_moyenne_transaction(DATE'2025-02-08');          -- ex. 2706.18
-- SELECT * FROM visiteurs_uniques_depuis(DATE'2025-02-09');     -- ex. 5272 visiteurs
-- SELECT * FROM entrees_nettes_par_mois(2025);
-- SELECT * FROM performance_canal(50);
-- =====================================================================
