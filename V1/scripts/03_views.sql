/*================================================================================
  FILE: 03_views.sql
  PURPOSE: Create views for reporting and data access optimization
  - Simple View: JOIN of 2 tables for easy access
  - Complex View: with GROUP BY for aggregated reporting
  - Materialized View: Pre-calculated monthly statistics with REFRESH ON DEMAND
================================================================================*/

-- ============================================================================
-- VIEW 1: VW_COMMANDES_CLIENTS (Simple View)
-- PURPOSE: Join orders with client information for easy reporting
-- LOGIC: COMMANDES + CLIENTS + STATUTS with all key information
-- ============================================================================
CREATE OR REPLACE VIEW VW_COMMANDES_CLIENTS AS
SELECT 
  C.ID_COMMANDE,
  C.DATE_COMMANDE,
  CL.ID_CLIENT,
  CL.NOM,
  CL.PRENOM,
  CL.EMAIL,
  CL.TELEPHONE,
  CL.VILLE,
  C.MONTANT_TOTAL,
  S.NOM_STATUT,
  C.DATE_LIVRAISON,
  C.NOTES
FROM COMMANDES C
JOIN CLIENTS CL ON C.ID_CLIENT = CL.ID_CLIENT
JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
ORDER BY C.DATE_COMMANDE DESC;

COMMENT ON TABLE VW_COMMANDES_CLIENTS IS 'Simple view joining orders with customer and status information';
COMMENT ON COLUMN VW_COMMANDES_CLIENTS.ID_COMMANDE IS 'Order ID';
COMMENT ON COLUMN VW_COMMANDES_CLIENTS.NOM_STATUT IS 'Order status name';

GRANT SELECT ON VW_COMMANDES_CLIENTS TO PUBLIC;

-- ============================================================================
-- VIEW 2: VW_VENTES_PAR_CATEGORIE (Complex View with GROUP BY)
-- PURPOSE: Monthly sales statistics by product category
-- LOGIC: Aggregates order data, line items, products, and categories
--        Groups by category with COUNT, SUM, AVG
-- ============================================================================
CREATE OR REPLACE VIEW VW_VENTES_PAR_CATEGORIE AS
SELECT 
  CAT.ID_CATEGORIE,
  CAT.NOM_CATEGORIE,
  COUNT(DISTINCT LC.ID_COMMANDE) AS NOMBRE_COMMANDES,
  COUNT(DISTINCT C.ID_CLIENT) AS NOMBRE_CLIENTS,
  SUM(LC.QUANTITE) AS QUANTITE_TOTALE,
  SUM(LC.QUANTITE * LC.PRIX_UNITAIRE) AS MONTANT_TOTAL,
  ROUND(AVG(LC.PRIX_UNITAIRE), 2) AS PRIX_MOYEN,
  MAX(LC.PRIX_UNITAIRE) AS PRIX_MAX,
  MIN(LC.PRIX_UNITAIRE) AS PRIX_MIN,
  ROUND(SUM(LC.QUANTITE * LC.PRIX_UNITAIRE) / COUNT(DISTINCT C.ID_CLIENT), 2) AS MONTANT_PAR_CLIENT
FROM CATEGORIES CAT
LEFT JOIN PRODUITS P ON CAT.ID_CATEGORIE = P.ID_CATEGORIE
LEFT JOIN LIGNES_COMMANDE LC ON P.ID_PRODUIT = LC.ID_PRODUIT
LEFT JOIN COMMANDES C ON LC.ID_COMMANDE = C.ID_COMMANDE
LEFT JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
WHERE S.NOM_STATUT = 'DELIVERED' OR S.NOM_STATUT IS NULL
GROUP BY CAT.ID_CATEGORIE, CAT.NOM_CATEGORIE
ORDER BY MONTANT_TOTAL DESC;

COMMENT ON TABLE VW_VENTES_PAR_CATEGORIE IS 'Complex view with GROUP BY showing sales statistics per product category';
COMMENT ON COLUMN VW_VENTES_PAR_CATEGORIE.NOMBRE_COMMANDES IS 'Count of orders for category';
COMMENT ON COLUMN VW_VENTES_PAR_CATEGORIE.MONTANT_TOTAL IS 'Total revenue for category';

GRANT SELECT ON VW_VENTES_PAR_CATEGORIE TO PUBLIC;

-- ============================================================================
-- VIEW 3: VW_DETAIL_COMMANDES_PRODUITS (Supporting View for Materialized)
-- PURPOSE: Detail view for order line items with all product information
-- LOGIC: Used as basis for materialized view calculations
-- ============================================================================
CREATE OR REPLACE VIEW VW_DETAIL_COMMANDES_PRODUITS AS
SELECT 
  C.ID_COMMANDE,
  C.DATE_COMMANDE,
  TRUNC(C.DATE_COMMANDE, 'MM') AS MOIS_COMMANDE,
  CL.ID_CLIENT,
  CL.NOM || ' ' || CL.PRENOM AS NOM_CLIENT,
  P.ID_PRODUIT,
  P.NOM_PRODUIT,
  CAT.NOM_CATEGORIE,
  LC.QUANTITE,
  LC.PRIX_UNITAIRE,
  (LC.QUANTITE * LC.PRIX_UNITAIRE) AS MONTANT_LIGNE,
  S.NOM_STATUT
FROM COMMANDES C
JOIN CLIENTS CL ON C.ID_CLIENT = CL.ID_CLIENT
JOIN LIGNES_COMMANDE LC ON C.ID_COMMANDE = LC.ID_COMMANDE
JOIN PRODUITS P ON LC.ID_PRODUIT = P.ID_PRODUIT
JOIN CATEGORIES CAT ON P.ID_CATEGORIE = CAT.ID_CATEGORIE
JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT;

COMMENT ON TABLE VW_DETAIL_COMMANDES_PRODUITS IS 'Detail view for order line items with product information';

-- ============================================================================
-- MATERIALIZED VIEW: MV_STATISTIQUES_MENSUELLES
-- PURPOSE: Pre-calculated monthly sales and alert statistics
-- FEATURES:
--   - Aggregated at month level
--   - Includes sales totals, quantities, customer counts
--   - Includes alert statistics
--   - REFRESH ON DEMAND (manual refresh)
--   - Suitable for dashboard/BI reporting
-- ============================================================================
CREATE MATERIALIZED VIEW MV_STATISTIQUES_MENSUELLES
BUILD DEFERRED
ENABLE QUERY REWRITE
AS
SELECT 
  'SALES' AS STATISTIC_TYPE,
  TO_CHAR(DCP.MOIS_COMMANDE, 'YYYY-MM') AS PERIODE,
  DCP.NOM_CATEGORIE AS CATEGORIE,
  COUNT(DISTINCT DCP.ID_COMMANDE) AS NOMBRE_COMMANDES,
  COUNT(DISTINCT DCP.ID_CLIENT) AS NOMBRE_CLIENTS,
  SUM(DCP.QUANTITE) AS QUANTITE_TOTALE,
  SUM(DCP.MONTANT_LIGNE) AS MONTANT_TOTAL,
  ROUND(AVG(DCP.MONTANT_LIGNE), 2) AS MONTANT_MOYEN,
  TO_DATE(TO_CHAR(DCP.MOIS_COMMANDE, 'YYYY-MM') || '-01', 'YYYY-MM-DD') AS DATE_STAT,
  SYSDATE AS DATE_CALCUL
FROM VW_DETAIL_COMMANDES_PRODUITS DCP
WHERE DCP.NOM_STATUT = 'DELIVERED'
GROUP BY 
  TO_CHAR(DCP.MOIS_COMMANDE, 'YYYY-MM'),
  DCP.NOM_CATEGORIE,
  TO_DATE(TO_CHAR(DCP.MOIS_COMMANDE, 'YYYY-MM') || '-01', 'YYYY-MM-DD')

UNION ALL

SELECT 
  'ALERTS' AS STATISTIC_TYPE,
  TO_CHAR(A.DATE_CREATION, 'YYYY-MM') AS PERIODE,
  CAP.TYPE_CAPTEUR AS CATEGORIE,
  COUNT(*) AS NOMBRE_COMMANDES,
  COUNT(DISTINCT CAP.ID_PRODUIT) AS NOMBRE_CLIENTS,
  SUM(CASE WHEN A.ACTIVE = 'Y' THEN 1 ELSE 0 END) AS QUANTITE_TOTALE,
  COUNT(*) AS MONTANT_TOTAL,
  ROUND(AVG(A.ID_ALERTE), 2) AS MONTANT_MOYEN,
  TO_DATE(TO_CHAR(A.DATE_CREATION, 'YYYY-MM') || '-01', 'YYYY-MM-DD') AS DATE_STAT,
  SYSDATE AS DATE_CALCUL
FROM ALERTES A
JOIN CAPTEURS CAP ON A.ID_CAPTEUR = CAP.ID_CAPTEUR
GROUP BY 
  TO_CHAR(A.DATE_CREATION, 'YYYY-MM'),
  CAP.TYPE_CAPTEUR,
  TO_DATE(TO_CHAR(A.DATE_CREATION, 'YYYY-MM') || '-01', 'YYYY-MM-DD');

COMMENT ON MATERIALIZED VIEW MV_STATISTIQUES_MENSUELLES IS 
  'Pre-calculated monthly statistics for sales and alerts - REFRESH ON DEMAND';

-- ============================================================================
-- CREATE INDEX ON MATERIALIZED VIEW FOR PERFORMANCE
-- ============================================================================
CREATE INDEX IDX_MV_STATS_PERIODE ON MV_STATISTIQUES_MENSUELLES(PERIODE);
CREATE INDEX IDX_MV_STATS_TYPE ON MV_STATISTIQUES_MENSUELLES(STATISTIC_TYPE, PERIODE);

-- ============================================================================
-- GRANT PERMISSIONS ON VIEWS
-- ============================================================================
GRANT SELECT ON VW_DETAIL_COMMANDES_PRODUITS TO PUBLIC;
GRANT SELECT ON MV_STATISTIQUES_MENSUELLES TO PUBLIC;

-- ============================================================================
-- VERIFY VIEWS CREATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT All views created successfully!
PROMPT ============================================
PROMPT

COLUMN view_name FORMAT A40;
COLUMN view_type FORMAT A25;

-- Display regular views
SELECT view_name, view_type 
FROM user_views 
WHERE view_name LIKE 'VW_%'
ORDER BY view_name;

-- Display materialized views
PROMPT
PROMPT MATERIALIZED VIEWS:
SELECT mview_name, rewrite_enabled 
  FROM user_mviews 
ORDER BY mview_name;

-- ============================================================================
-- SAMPLE VIEW QUERIES
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Sample View Usage:
PROMPT ============================================
PROMPT

PROMPT
PROMPT Query 1: VW_COMMANDES_CLIENTS (First 5 orders)
PROMPT
SELECT ID_COMMANDE, NOM, PRENOM, MONTANT_TOTAL, NOM_STATUT
  FROM VW_COMMANDES_CLIENTS
 WHERE ROWNUM <= 5;

PROMPT
PROMPT Query 2: VW_VENTES_PAR_CATEGORIE (Category sales stats)
PROMPT
SELECT NOM_CATEGORIE, NOMBRE_COMMANDES, MONTANT_TOTAL, PRIX_MOYEN
  FROM VW_VENTES_PAR_CATEGORIE
 WHERE ROWNUM <= 5;

PROMPT
PROMPT Query 3: Row count from materialized view
PROMPT
BEGIN
  FOR rec IN (
    SELECT STATISTIC_TYPE, COUNT(*) AS record_count
      FROM MV_STATISTIQUES_MENSUELLES
     GROUP BY STATISTIC_TYPE
  ) LOOP
    DBMS_OUTPUT.PUT_LINE('Type: ' || rec.STATISTIC_TYPE || ' - Records: ' || rec.record_count);
  END LOOP;
END;
/

PROMPT
PROMPT ============================================
PROMPT Refresh materialized view with:
PROMPT EXEC DBMS_MVIEW.REFRESH('MV_STATISTIQUES_MENSUELLES', 'C');
PROMPT ============================================
PROMPT

COMMIT;
