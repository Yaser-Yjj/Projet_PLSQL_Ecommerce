-- ============================================================================
-- PROJET E-COMMERCE ORACLE - VUES
-- Création des vues simples, complexes et matérialisées
-- ============================================================================

-- ============================================================================
-- 1. VUE SIMPLE : v_produits_details
-- Description: Jointure de deux tables (PRODUITS + CATEGORIES)
-- Objectif: Afficher les détails des produits avec leur catégorie
-- ============================================================================
CREATE OR REPLACE VIEW v_produits_details AS
SELECT 
  p.id_produit,
  p.nom_produit,
  p.description,
  p.prix_unitaire,
  p.stock_actuel,
  p.stock_minimum,
  p.marque,
  p.reference_fournisseur,
  p.date_ajout,
  p.date_modification,
  p.actif,
  c.id_categorie,
  c.nom_categorie,
  c.description AS description_categorie
FROM PRODUITS p
INNER JOIN CATEGORIES c ON p.id_categorie = c.id_categorie
WHERE p.actif = 1
ORDER BY c.nom_categorie, p.nom_produit;

COMMENT ON TABLE v_produits_details IS 'Vue simple : détails des produits avec leur catégorie';
COMMENT ON COLUMN v_produits_details.id_produit IS 'Identifiant du produit';
COMMENT ON COLUMN v_produits_details.nom_categorie IS 'Nom de la catégorie associée';

-- ============================================================================
-- 2. VUE COMPLEXE : v_statistiques_clients
-- Description: Agrégation avec GROUP BY pour des statistiques clients
-- Objectif: Afficher le nombre de commandes et montant total par client
-- ============================================================================
CREATE OR REPLACE VIEW v_statistiques_clients AS
SELECT 
  c.id_client,
  c.nom,
  c.prenom,
  c.email,
  c.date_inscription,
  COUNT(com.id_commande) AS nombre_commandes,
  SUM(com.montant_total) AS montant_total_achats,
  AVG(com.montant_total) AS montant_moyen_commande,
  MAX(com.date_commande) AS date_derniere_commande,
  MIN(com.date_commande) AS date_premiere_commande,
  ROUND(AVG(com.montant_total), 2) AS panier_moyen
FROM CLIENTS c
LEFT JOIN COMMANDES com ON c.id_client = com.id_client
WHERE c.actif = 1
GROUP BY 
  c.id_client,
  c.nom,
  c.prenom,
  c.email,
  c.date_inscription
ORDER BY montant_total_achats DESC NULLS LAST;

COMMENT ON TABLE v_statistiques_clients IS 'Vue complexe : statistiques agrégées des clients avec GROUP BY';
COMMENT ON COLUMN v_statistiques_clients.nombre_commandes IS 'Nombre total de commandes passées';
COMMENT ON COLUMN v_statistiques_clients.montant_total_achats IS 'Montant cumulé de tous les achats';
COMMENT ON COLUMN v_statistiques_clients.panier_moyen IS 'Montant moyen par commande';

-- ============================================================================
-- 3. VUE MATÉRIALISÉE : mv_stats_ventes_mensuelles
-- Description: Stockage des statistiques mensuelles des ventes
-- Objectif: Améliorer les performances pour les rapports mensuels
-- Rafraîchissement: ON DEMAND (manuel avec DBMS_MVIEW.REFRESH)
-- ============================================================================
CREATE MATERIALIZED VIEW mv_stats_ventes_mensuelles
  BUILD IMMEDIATE
  REFRESH COMPLETE ON DEMAND
  ENABLE QUERY REWRITE
AS
SELECT 
  TRUNC(com.date_commande, 'MM') AS mois,
  EXTRACT(YEAR FROM com.date_commande) AS annee,
  EXTRACT(MONTH FROM com.date_commande) AS mois_num,
  COUNT(DISTINCT com.id_commande) AS nombre_commandes,
  COUNT(DISTINCT com.id_client) AS nombre_clients,
  SUM(com.montant_total) AS montant_total_ventes,
  SUM(com.montant_tva) AS montant_total_tva,
  SUM(com.frais_livraison) AS montant_total_livraison,
  AVG(com.montant_total) AS montant_moyen_commande,
  MIN(com.montant_total) AS montant_min_commande,
  MAX(com.montant_total) AS montant_max_commande,
  SUM(lc.quantite) AS nombre_articles_vendus,
  COUNT(DISTINCT lc.id_produit) AS nombre_produits_distincts,
  COUNT(DISTINCT s.id_statut) AS nombre_statuts_differents
FROM COMMANDES com
LEFT JOIN LIGNES_COMMANDE lc ON com.id_commande = lc.id_commande
LEFT JOIN STATUTS s ON com.id_statut = s.id_statut
GROUP BY 
  TRUNC(com.date_commande, 'MM'),
  EXTRACT(YEAR FROM com.date_commande),
  EXTRACT(MONTH FROM com.date_commande)
ORDER BY annee DESC, mois_num DESC;

COMMENT ON MATERIALIZED VIEW mv_stats_ventes_mensuelles 
  IS 'Vue matérialisée : statistiques de ventes agrégées par mois (REFRESH ON DEMAND)';
COMMENT ON COLUMN mv_stats_ventes_mensuelles.mois 
  IS 'Date du premier jour du mois';
COMMENT ON COLUMN mv_stats_ventes_mensuelles.montant_total_ventes 
  IS 'Montant HT des ventes du mois';
COMMENT ON COLUMN mv_stats_ventes_mensuelles.nombre_articles_vendus 
  IS 'Quantité totale d''articles vendus dans le mois';

-- ============================================================================
-- CRÉATION D'UN INDEX BITMAP SUR LA VUE MATÉRIALISÉE (OPTIONNEL)
-- Pour améliorer les requêtes sur les colonnes statiques
-- ============================================================================
CREATE BITMAP INDEX idx_mv_stats_annee
  ON mv_stats_ventes_mensuelles(annee);

CREATE BITMAP INDEX idx_mv_stats_mois_num
  ON mv_stats_ventes_mensuelles(mois_num);

-- ============================================================================
-- NOTES D'UTILISATION DES VUES
-- ============================================================================
PROMPT ========================================
PROMPT Toutes les vues ont été créées avec succès
PROMPT ========================================
PROMPT Vues créées:
PROMPT
PROMPT 1. v_produits_details (VUE SIMPLE)
PROMPT    - Jointure PRODUITS + CATEGORIES
PROMPT    - Affiche les détails produits avec catégories
PROMPT
PROMPT 2. v_statistiques_clients (VUE COMPLEXE)
PROMPT    - Agrégation avec GROUP BY
PROMPT    - Statistiques clients (commandes, montants, moyennes)
PROMPT
PROMPT 3. mv_stats_ventes_mensuelles (VUE MATÉRIALISÉE)
PROMPT    - Statistiques mensuelles agrégées
PROMPT    - Rafraîchissement: ON DEMAND
PROMPT    - Pour rafraîchir manuellement:
PROMPT      EXEC DBMS_MVIEW.REFRESH('mv_stats_ventes_mensuelles', 'C');
PROMPT
PROMPT ========================================
