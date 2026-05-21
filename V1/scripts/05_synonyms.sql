/*================================================================================
  FILE: 05_synonyms.sql
  PURPOSE: Create public and private synonyms for simplified object access
  - Public Synonyms: Accessible to all users
  - Private Synonyms: Accessible only to creating user
  Synonyms simplify query writing and provide object abstraction
================================================================================*/

-- ============================================================================
-- PUBLIC SYNONYMS - Accessible by all database users
-- Purpose: Provide common names for frequently used objects
-- ============================================================================

-- ===== Public Synonym for Clients View =====
CREATE PUBLIC SYNONYM VW_CLIENTS_ORDERS FOR ADMIN_ECOMMERCE.VW_COMMANDES_CLIENTS;

GRANT SELECT ON ADMIN_ECOMMERCE.VW_COMMANDES_CLIENTS TO PUBLIC;

-- ===== Public Synonym for Sales Statistics View =====
CREATE PUBLIC SYNONYM VW_SALES_BY_CATEGORY FOR ADMIN_ECOMMERCE.VW_VENTES_PAR_CATEGORIE;

GRANT SELECT ON ADMIN_ECOMMERCE.VW_VENTES_PAR_CATEGORIE TO PUBLIC;

-- ===== Public Synonym for Materialized View =====
CREATE PUBLIC SYNONYM MV_MONTHLY_STATS FOR ADMIN_ECOMMERCE.MV_STATISTIQUES_MENSUELLES;

GRANT SELECT ON ADMIN_ECOMMERCE.MV_STATISTIQUES_MENSUELLES TO PUBLIC;

-- ===== Public Synonym for Products Table =====
-- Note: Public access to products is read-only for security
CREATE PUBLIC SYNONYM PRODUCTS_CATALOG FOR ADMIN_ECOMMERCE.PRODUITS;

GRANT SELECT ON ADMIN_ECOMMERCE.PRODUITS TO PUBLIC;

-- ===== Public Synonym for Categories Table =====
CREATE PUBLIC SYNONYM PRODUCT_CATEGORIES FOR ADMIN_ECOMMERCE.CATEGORIES;

GRANT SELECT ON ADMIN_ECOMMERCE.CATEGORIES TO PUBLIC;

-- ============================================================================
-- PRIVATE SYNONYMS - Accessible only within ADMIN_ECOMMERCE schema
-- Purpose: Simplify object references within the application
-- ============================================================================

-- ===== Private Synonym for Clients Table =====
-- Shorter name for frequent use within schema
CREATE SYNONYM CLT FOR ADMIN_ECOMMERCE.CLIENTS;

-- ===== Private Synonym for Products Table =====
CREATE SYNONYM PRD FOR ADMIN_ECOMMERCE.PRODUITS;

-- ===== Private Synonym for Orders Table =====
CREATE SYNONYM CMD FOR ADMIN_ECOMMERCE.COMMANDES;

-- ===== Private Synonym for Order Line Items Table =====
CREATE SYNONYM LCM FOR ADMIN_ECOMMERCE.LIGNES_COMMANDE;

-- ===== Private Synonym for Sensors Table =====
CREATE SYNONYM CAP FOR ADMIN_ECOMMERCE.CAPTEURS;

-- ===== Private Synonym for Measurements Table =====
CREATE SYNONYM MES FOR ADMIN_ECOMMERCE.MESURES;

-- ===== Private Synonym for Alerts Table =====
CREATE SYNONYM ALT FOR ADMIN_ECOMMERCE.ALERTES;

-- ===== Private Synonym for Order Validation Procedure =====
CREATE SYNONYM SP_VALIDER_CMD FOR ADMIN_ECOMMERCE.SP_VALIDER_COMMANDE;

-- ===== Private Synonym for Order Cancellation Procedure =====
CREATE SYNONYM SP_CANCEL_CMD FOR ADMIN_ECOMMERCE.SP_ANNULER_COMMANDE;

-- ===== Private Synonym for Maintenance Alert Procedure =====
CREATE SYNONYM SP_MAINT_ALERT FOR ADMIN_ECOMMERCE.SP_GENERER_ALERTE_MAINTENANCE;

-- ===== Private Synonym for Order Total Function =====
CREATE SYNONYM FN_CMD_TOTAL FOR ADMIN_ECOMMERCE.FN_CALCULER_TOTAL_COMMANDE;

-- ===== Private Synonym for Loyalty Discount Function =====
CREATE SYNONYM FN_LOYALTY_DISC FOR ADMIN_ECOMMERCE.FN_CALCULER_REDUCTION_FIDELITE;

-- ===== Private Synonym for Product Availability Function =====
CREATE SYNONYM FN_PROD_AVAIL FOR ADMIN_ECOMMERCE.FN_VERIFIER_DISPONIBILITE_PRODUIT;

-- ===== Private Synonym for Order Management Package =====
CREATE SYNONYM PKG_CMD FOR ADMIN_ECOMMERCE.PKG_GESTION_COMMANDES;

-- ============================================================================
-- VERIFY SYNONYMS CREATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT All synonyms created successfully!
PROMPT ============================================
PROMPT

-- Display Public Synonyms
COLUMN synonym_name FORMAT A35;
COLUMN table_owner FORMAT A20;
COLUMN table_name FORMAT A35;
COLUMN synonym_type FORMAT A10;

PROMPT
PROMPT PUBLIC SYNONYMS:
PROMPT

SELECT OWNER AS synonym_type,
       SYNONYM_NAME,
       TABLE_OWNER,
       TABLE_NAME
  FROM DBA_SYNONYMS
 WHERE OWNER = 'PUBLIC'
   AND (SYNONYM_NAME LIKE 'VW_%' 
        OR SYNONYM_NAME LIKE 'MV_%'
        OR SYNONYM_NAME LIKE 'PRODUCT%')
 ORDER BY SYNONYM_NAME;

-- Display Private Synonyms
PROMPT
PROMPT PRIVATE SYNONYMS (ADMIN_ECOMMERCE schema):
PROMPT

SELECT SYNONYM_NAME,
       TABLE_OWNER,
       TABLE_NAME
  FROM USER_SYNONYMS
 ORDER BY SYNONYM_NAME;

-- ============================================================================
-- SAMPLE SYNONYM USAGE
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Sample Usage of Synonyms:
PROMPT ============================================
PROMPT

PROMPT
PROMPT Examples - Using Private Synonyms (shorthand):
PROMPT
PROMPT   SELECT * FROM CLT WHERE EMAIL LIKE '%@example.com';
PROMPT   SELECT * FROM PRD WHERE STOCK > 0;
PROMPT   SELECT * FROM CMD WHERE MONTANT_TOTAL > 1000;
PROMPT   EXEC SP_VALIDER_CMD(1, :result);
PROMPT   SELECT * FROM FN_CMD_TOTAL(1) FROM DUAL;
PROMPT   SELECT * FROM PKG_CMD.FN_NOMBRE_COMMANDES_CLIENT(1) FROM DUAL;
PROMPT

PROMPT
PROMPT Examples - Using Public Synonyms (application-wide):
PROMPT
PROMPT   SELECT * FROM VW_CLIENTS_ORDERS;
PROMPT   SELECT * FROM VW_SALES_BY_CATEGORY;
PROMPT   SELECT * FROM MV_MONTHLY_STATS;
PROMPT   SELECT * FROM PRODUCTS_CATALOG;
PROMPT

-- ============================================================================
-- DEMONSTRATE SYNONYM USAGE
-- ============================================================================

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('Testing Private Synonym CLT (for CLIENTS):');
  DBMS_OUTPUT.PUT_LINE('============================================');
  FOR rec IN (SELECT ID_CLIENT, NOM, EMAIL FROM CLT WHERE ROWNUM <= 3) LOOP
    DBMS_OUTPUT.PUT_LINE(rec.ID_CLIENT || ' - ' || rec.NOM || ' (' || rec.EMAIL || ')');
  END LOOP;
END;
/

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('Testing Private Synonym PRD (for PRODUITS):');
  DBMS_OUTPUT.PUT_LINE('===========================================');
  FOR rec IN (SELECT ID_PRODUIT, NOM_PRODUIT, PRIX FROM PRD WHERE ROWNUM <= 3) LOOP
    DBMS_OUTPUT.PUT_LINE(rec.ID_PRODUIT || ' - ' || rec.NOM_PRODUIT || ' (€' || rec.PRIX || ')');
  END LOOP;
END;
/

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('Testing Private Synonym CMD (for COMMANDES):');
  DBMS_OUTPUT.PUT_LINE('============================================');
  FOR rec IN (SELECT ID_COMMANDE, MONTANT_TOTAL FROM CMD WHERE ROWNUM <= 3) LOOP
    DBMS_OUTPUT.PUT_LINE('Order ' || rec.ID_COMMANDE || ' - €' || rec.MONTANT_TOTAL);
  END LOOP;
END;
/

-- ============================================================================
-- BENEFITS OF SYNONYMS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Benefits of Synonyms:
PROMPT ============================================
PROMPT
PROMPT 1. PUBLIC SYNONYMS:
PROMPT    - Provide common naming across database
PROMPT    - Allow applications to reference objects without schema prefix
PROMPT    - Simplify application code maintenance
PROMPT    - Enable central access control
PROMPT
PROMPT 2. PRIVATE SYNONYMS:
PROMPT    - Reduce typing for frequently used objects
PROMPT    - Improve code readability
PROMPT    - Allow renaming underlying objects without code changes
PROMPT    - Provide abstraction layer
PROMPT
PROMPT 3. BOTH TYPES:
PROMPT    - Hide implementation details
PROMPT    - Support migration and refactoring
PROMPT    - Improve security through controlled access
PROMPT

COMMIT;
