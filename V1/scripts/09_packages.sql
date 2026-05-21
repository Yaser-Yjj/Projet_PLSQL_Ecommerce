/*================================================================================
  FILE: 09_packages.sql
  PURPOSE: Create packages grouping related procedures and functions
  - PKG_GESTION_COMMANDES: Complete order management package
  Includes:
    - Procedures: Create, validate, cancel, ship orders
    - Functions: Calculate totals, discounts, availability checks
  Package Specification + Body with comprehensive documentation
================================================================================*/

-- ============================================================================
-- PACKAGE SPECIFICATION: PKG_GESTION_COMMANDES
-- PURPOSE: Order management functionality grouped into a single package
-- CONTAINS:
--   - Procedures for order operations
--   - Functions for calculations and validations
--   - Constants for business logic
-- ============================================================================
CREATE OR REPLACE PACKAGE PKG_GESTION_COMMANDES AS

  -- ========================================================================
  -- PACKAGE CONSTANTS
  -- ========================================================================
  
  -- Status constants
  C_STATUT_PENDING    CONSTANT VARCHAR2(20) := 'PENDING';
  C_STATUT_CONFIRMED  CONSTANT VARCHAR2(20) := 'CONFIRMED';
  C_STATUT_PROCESSING CONSTANT VARCHAR2(20) := 'PROCESSING';
  C_STATUT_SHIPPED    CONSTANT VARCHAR2(20) := 'SHIPPED';
  C_STATUT_DELIVERED  CONSTANT VARCHAR2(20) := 'DELIVERED';
  C_STATUT_CANCELLED  CONSTANT VARCHAR2(20) := 'CANCELLED';
  
  -- Error codes
  C_ERR_ORDER_NOT_FOUND     CONSTANT NUMBER := -20101;
  C_ERR_STOCK_INSUFFICIENT  CONSTANT NUMBER := -20102;
  C_ERR_CLIENT_INACTIVE     CONSTANT NUMBER := -20103;
  C_ERR_NO_LINE_ITEMS       CONSTANT NUMBER := -20104;
  C_ERR_INVALID_PARAMETER   CONSTANT NUMBER := -20105;
  
  -- ========================================================================
  -- PROCEDURE: PR_CREER_COMMANDE
  -- PURPOSE: Create new order and validate immediately
  -- PARAMETERS:
  --   p_id_client: Customer ID
  --   p_montant_total: Order total amount
  --   p_id_commande_out: OUTPUT - Created order ID
  -- RETURNS: Success/failure status
  -- ========================================================================
  PROCEDURE PR_CREER_COMMANDE (
    p_id_client IN COMMANDES.ID_CLIENT%TYPE,
    p_montant_total IN COMMANDES.MONTANT_TOTAL%TYPE,
    p_id_commande_out OUT COMMANDES.ID_COMMANDE%TYPE
  );
  
  -- ========================================================================
  -- PROCEDURE: PR_VALIDER_PUIS_CONFIRMER
  -- PURPOSE: Validate order stock and confirm if valid
  -- PARAMETERS:
  --   p_id_commande: Order ID to validate and confirm
  -- RETURNS: 1 if confirmed, 0 if validation failed
  -- ========================================================================
  PROCEDURE PR_VALIDER_PUIS_CONFIRMER (
    p_id_commande IN COMMANDES.ID_COMMANDE%TYPE,
    p_resultat OUT NUMBER
  );
  
  -- ========================================================================
  -- PROCEDURE: PR_EXPEDIR_COMMANDE
  -- PURPOSE: Ship order and update status to SHIPPED
  -- PARAMETERS:
  --   p_id_commande: Order ID to ship
  --   p_tracking_number: Tracking number for shipment
  -- ========================================================================
  PROCEDURE PR_EXPEDIR_COMMANDE (
    p_id_commande IN COMMANDES.ID_COMMANDE%TYPE,
    p_tracking_number IN VARCHAR2
  );
  
  -- ========================================================================
  -- PROCEDURE: PR_LIVRER_COMMANDE
  -- PURPOSE: Mark order as delivered
  -- PARAMETERS:
  --   p_id_commande: Order ID to mark as delivered
  -- ========================================================================
  PROCEDURE PR_LIVRER_COMMANDE (
    p_id_commande IN COMMANDES.ID_COMMANDE%TYPE
  );
  
  -- ========================================================================
  -- FUNCTION: FN_GET_TOTAL_COMMANDE
  -- PURPOSE: Calculate and return order total
  -- PARAMETERS: p_id_commande (Order ID)
  -- RETURNS: Order total in euros
  -- ========================================================================
  FUNCTION FN_GET_TOTAL_COMMANDE (
    p_id_commande IN COMMANDES.ID_COMMANDE%TYPE
  ) RETURN NUMBER;
  
  -- ========================================================================
  -- FUNCTION: FN_GET_REDUCTION_CLIENT
  -- PURPOSE: Get loyalty discount for customer
  -- PARAMETERS: p_id_client (Client ID)
  -- RETURNS: Discount percentage (0-50)
  -- ========================================================================
  FUNCTION FN_GET_REDUCTION_CLIENT (
    p_id_client IN CLIENTS.ID_CLIENT%TYPE
  ) RETURN NUMBER;
  
  -- ========================================================================
  -- FUNCTION: FN_APPLIQUER_REDUCTION
  -- PURPOSE: Calculate final price after discount
  -- PARAMETERS:
  --   p_montant_original: Original price
  --   p_pourcentage_reduction: Discount percentage
  -- RETURNS: Final price after discount
  -- ========================================================================
  FUNCTION FN_APPLIQUER_REDUCTION (
    p_montant_original IN NUMBER,
    p_pourcentage_reduction IN NUMBER
  ) RETURN NUMBER;
  
  -- ========================================================================
  -- FUNCTION: FN_VERIFIER_PRODUIT_DISPONIBLE
  -- PURPOSE: Check if product is available in quantity
  -- PARAMETERS:
  --   p_id_produit: Product ID
  --   p_quantite: Required quantity
  -- RETURNS: 1 if available, 0 if not
  -- ========================================================================
  FUNCTION FN_VERIFIER_PRODUIT_DISPONIBLE (
    p_id_produit IN PRODUITS.ID_PRODUIT%TYPE,
    p_quantite IN NUMBER
  ) RETURN NUMBER;
  
  -- ========================================================================
  -- FUNCTION: FN_NOMBRE_COMMANDES_CLIENT
  -- PURPOSE: Count total orders for a customer
  -- PARAMETERS: p_id_client (Client ID)
  -- RETURNS: Number of orders
  -- ========================================================================
  FUNCTION FN_NOMBRE_COMMANDES_CLIENT (
    p_id_client IN CLIENTS.ID_CLIENT%TYPE
  ) RETURN NUMBER;
  
  -- ========================================================================
  -- FUNCTION: FN_MONTANT_DEPENSE_CLIENT
  -- PURPOSE: Calculate total spending for customer
  -- PARAMETERS: p_id_client (Client ID)
  -- RETURNS: Total amount spent in euros
  -- ========================================================================
  FUNCTION FN_MONTANT_DEPENSE_CLIENT (
    p_id_client IN CLIENTS.ID_CLIENT%TYPE
  ) RETURN NUMBER;

END PKG_GESTION_COMMANDES;
/

-- ============================================================================
-- PACKAGE BODY: PKG_GESTION_COMMANDES
-- ============================================================================
CREATE OR REPLACE PACKAGE BODY PKG_GESTION_COMMANDES AS

  -- ========================================================================
  -- PROCEDURE BODY: PR_CREER_COMMANDE
  -- ========================================================================
  PROCEDURE PR_CREER_COMMANDE (
    p_id_client IN COMMANDES.ID_CLIENT%TYPE,
    p_montant_total IN COMMANDES.MONTANT_TOTAL%TYPE,
    p_id_commande_out OUT COMMANDES.ID_COMMANDE%TYPE
  ) IS
    
    v_id_statut_pending   STATUTS.ID_STATUT%TYPE;
    v_client_existe       NUMBER := 0;
    
  BEGIN
    
    DBMS_OUTPUT.PUT_LINE('========== PKG_GESTION_COMMANDES.PR_CREER_COMMANDE ==========');
    
    -- Validate client exists
    SELECT COUNT(*) INTO v_client_existe
      FROM CLIENTS
     WHERE ID_CLIENT = p_id_client;
    
    IF v_client_existe = 0 THEN
      RAISE_APPLICATION_ERROR(C_ERR_CLIENT_INACTIVE, 
        'Client ' || p_id_client || ' not found');
    END IF;
    
    -- Validate amount
    IF p_montant_total < 0 THEN
      RAISE_APPLICATION_ERROR(C_ERR_INVALID_PARAMETER,
        'Amount cannot be negative: ' || p_montant_total);
    END IF;
    
    -- Get PENDING status
    SELECT ID_STATUT INTO v_id_statut_pending
      FROM STATUTS
     WHERE NOM_STATUT = C_STATUT_PENDING;
    
    -- Create order
    INSERT INTO COMMANDES (ID_COMMANDE, ID_CLIENT, ID_STATUT, MONTANT_TOTAL)
    VALUES (SEQ_COMMANDES.NEXTVAL, p_id_client, v_id_statut_pending, p_montant_total)
    RETURNING ID_COMMANDE INTO p_id_commande_out;
    
    DBMS_OUTPUT.PUT_LINE('[✓] Order created: ' || p_id_commande_out || 
                        ' for Client ' || p_id_client || 
                        ' - Amount: €' || p_montant_total);
    
    COMMIT;
    
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(C_ERR_INVALID_PARAMETER,
        'PENDING status not found in STATUTS table');
    WHEN OTHERS THEN
      ROLLBACK;
      DBMS_OUTPUT.PUT_LINE('[✗] ERROR: ' || SQLERRM);
      RAISE;
  END PR_CREER_COMMANDE;

  -- ========================================================================
  -- PROCEDURE BODY: PR_VALIDER_PUIS_CONFIRMER
  -- ========================================================================
  PROCEDURE PR_VALIDER_PUIS_CONFIRMER (
    p_id_commande IN COMMANDES.ID_COMMANDE%TYPE,
    p_resultat OUT NUMBER
  ) IS
    
    v_validation_result   NUMBER := 0;
    v_id_statut_confirmed STATUTS.ID_STATUT%TYPE;
    
  BEGIN
    
    DBMS_OUTPUT.PUT_LINE('========== PKG_GESTION_COMMANDES.PR_VALIDER_PUIS_CONFIRMER ==========');
    
    -- Call standalone validation procedure
    SP_VALIDER_COMMANDE(p_id_commande, v_validation_result);
    
    IF v_validation_result = 1 THEN
      
      -- Get CONFIRMED status
      SELECT ID_STATUT INTO v_id_statut_confirmed
        FROM STATUTS
       WHERE NOM_STATUT = C_STATUT_CONFIRMED;
      
      -- Update order status to CONFIRMED
      UPDATE COMMANDES
         SET ID_STATUT = v_id_statut_confirmed
       WHERE ID_COMMANDE = p_id_commande;
      
      DBMS_OUTPUT.PUT_LINE('[✓] Order ' || p_id_commande || ' confirmed');
      p_resultat := 1;
      
    ELSE
      DBMS_OUTPUT.PUT_LINE('[✗] Order validation failed - not confirmed');
      p_resultat := 0;
    END IF;
    
    COMMIT;
    
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      p_resultat := 0;
      DBMS_OUTPUT.PUT_LINE('[✗] ERROR: ' || SQLERRM);
      RAISE;
  END PR_VALIDER_PUIS_CONFIRMER;

  -- ========================================================================
  -- PROCEDURE BODY: PR_EXPEDIR_COMMANDE
  -- ========================================================================
  PROCEDURE PR_EXPEDIR_COMMANDE (
    p_id_commande IN COMMANDES.ID_COMMANDE%TYPE,
    p_tracking_number IN VARCHAR2
  ) IS
    
    v_id_statut_shipped STATUTS.ID_STATUT%TYPE;
    
  BEGIN
    
    DBMS_OUTPUT.PUT_LINE('========== PKG_GESTION_COMMANDES.PR_EXPEDIR_COMMANDE ==========');
    
    -- Get SHIPPED status
    SELECT ID_STATUT INTO v_id_statut_shipped
      FROM STATUTS
     WHERE NOM_STATUT = C_STATUT_SHIPPED;
    
    -- Update order to SHIPPED
    UPDATE COMMANDES
       SET ID_STATUT = v_id_statut_shipped,
           NOTES = SUBSTR(NOTES || ' | SHIPPED with tracking: ' || p_tracking_number, 1, 500)
     WHERE ID_COMMANDE = p_id_commande;
    
    DBMS_OUTPUT.PUT_LINE('[✓] Order ' || p_id_commande || ' shipped');
    DBMS_OUTPUT.PUT_LINE('    Tracking: ' || p_tracking_number);
    
    COMMIT;
    
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      DBMS_OUTPUT.PUT_LINE('[✗] ERROR: ' || SQLERRM);
      RAISE;
  END PR_EXPEDIR_COMMANDE;

  -- ========================================================================
  -- PROCEDURE BODY: PR_LIVRER_COMMANDE
  -- ========================================================================
  PROCEDURE PR_LIVRER_COMMANDE (
    p_id_commande IN COMMANDES.ID_COMMANDE%TYPE
  ) IS
    
    v_id_statut_delivered STATUTS.ID_STATUT%TYPE;
    
  BEGIN
    
    DBMS_OUTPUT.PUT_LINE('========== PKG_GESTION_COMMANDES.PR_LIVRER_COMMANDE ==========');
    
    -- Get DELIVERED status
    SELECT ID_STATUT INTO v_id_statut_delivered
      FROM STATUTS
     WHERE NOM_STATUT = C_STATUT_DELIVERED;
    
    -- Update order to DELIVERED
    UPDATE COMMANDES
       SET ID_STATUT = v_id_statut_delivered,
           DATE_LIVRAISON = SYSDATE
     WHERE ID_COMMANDE = p_id_commande;
    
    DBMS_OUTPUT.PUT_LINE('[✓] Order ' || p_id_commande || ' delivered on ' || 
                        TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
    
    COMMIT;
    
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      DBMS_OUTPUT.PUT_LINE('[✗] ERROR: ' || SQLERRM);
      RAISE;
  END PR_LIVRER_COMMANDE;

  -- ========================================================================
  -- FUNCTION BODY: FN_GET_TOTAL_COMMANDE
  -- ========================================================================
  FUNCTION FN_GET_TOTAL_COMMANDE (
    p_id_commande IN COMMANDES.ID_COMMANDE%TYPE
  ) RETURN NUMBER IS
  BEGIN
    RETURN FN_CALCULER_TOTAL_COMMANDE(p_id_commande);
  END FN_GET_TOTAL_COMMANDE;

  -- ========================================================================
  -- FUNCTION BODY: FN_GET_REDUCTION_CLIENT
  -- ========================================================================
  FUNCTION FN_GET_REDUCTION_CLIENT (
    p_id_client IN CLIENTS.ID_CLIENT%TYPE
  ) RETURN NUMBER IS
  BEGIN
    RETURN FN_CALCULER_REDUCTION_FIDELITE(p_id_client);
  END FN_GET_REDUCTION_CLIENT;

  -- ========================================================================
  -- FUNCTION BODY: FN_APPLIQUER_REDUCTION
  -- ========================================================================
  FUNCTION FN_APPLIQUER_REDUCTION (
    p_montant_original IN NUMBER,
    p_pourcentage_reduction IN NUMBER
  ) RETURN NUMBER IS
    
    v_montant_reduit NUMBER(12,2);
    
  BEGIN
    
    -- Validate inputs
    IF p_montant_original < 0 OR p_pourcentage_reduction < 0 THEN
      RETURN p_montant_original;
    END IF;
    
    -- Cap discount at 100%
    IF p_pourcentage_reduction > 100 THEN
      RETURN 0;
    END IF;
    
    -- Calculate discounted amount
    v_montant_reduit := p_montant_original * (1 - (p_pourcentage_reduction / 100));
    
    DBMS_OUTPUT.PUT_LINE('[PKG] Discount applied: €' || p_montant_original || 
                        ' - ' || p_pourcentage_reduction || '% = €' || v_montant_reduit);
    
    RETURN v_montant_reduit;
    
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('[✗] Error in FN_APPLIQUER_REDUCTION: ' || SQLERRM);
      RETURN p_montant_original;
  END FN_APPLIQUER_REDUCTION;

  -- ========================================================================
  -- FUNCTION BODY: FN_VERIFIER_PRODUIT_DISPONIBLE
  -- ========================================================================
  FUNCTION FN_VERIFIER_PRODUIT_DISPONIBLE (
    p_id_produit IN PRODUITS.ID_PRODUIT%TYPE,
    p_quantite IN NUMBER
  ) RETURN NUMBER IS
  BEGIN
    RETURN FN_VERIFIER_DISPONIBILITE_PRODUIT(p_id_produit, p_quantite);
  END FN_VERIFIER_PRODUIT_DISPONIBLE;

  -- ========================================================================
  -- FUNCTION BODY: FN_NOMBRE_COMMANDES_CLIENT
  -- ========================================================================
  FUNCTION FN_NOMBRE_COMMANDES_CLIENT (
    p_id_client IN CLIENTS.ID_CLIENT%TYPE
  ) RETURN NUMBER IS
    
    v_nombre_commandes NUMBER := 0;
    
  BEGIN
    
    SELECT COUNT(*) INTO v_nombre_commandes
      FROM COMMANDES
     WHERE ID_CLIENT = p_id_client;
    
    DBMS_OUTPUT.PUT_LINE('[PKG] Client ' || p_id_client || ' has ' || 
                        v_nombre_commandes || ' orders');
    
    RETURN v_nombre_commandes;
    
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END FN_NOMBRE_COMMANDES_CLIENT;

  -- ========================================================================
  -- FUNCTION BODY: FN_MONTANT_DEPENSE_CLIENT
  -- ========================================================================
  FUNCTION FN_MONTANT_DEPENSE_CLIENT (
    p_id_client IN CLIENTS.ID_CLIENT%TYPE
  ) RETURN NUMBER IS
    
    v_montant_total NUMBER(12,2) := 0;
    
  BEGIN
    
    SELECT NVL(SUM(MONTANT_TOTAL), 0) INTO v_montant_total
      FROM COMMANDES
     WHERE ID_CLIENT = p_id_client;
    
    DBMS_OUTPUT.PUT_LINE('[PKG] Client ' || p_id_client || ' has spent €' || v_montant_total);
    
    RETURN v_montant_total;
    
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END FN_MONTANT_DEPENSE_CLIENT;

END PKG_GESTION_COMMANDES;
/

-- ============================================================================
-- VERIFY PACKAGE CREATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Package created successfully!
PROMPT ============================================
PROMPT

COLUMN object_name FORMAT A35;
COLUMN object_type FORMAT A15;
COLUMN status FORMAT A10;

SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_name = 'PKG_GESTION_COMMANDES'
 ORDER BY object_type DESC;

-- ============================================================================
-- DISPLAY PACKAGE CONTENTS
-- ============================================================================
PROMPT
PROMPT Package Procedures and Functions:
PROMPT

SELECT object_name, object_type, status
  FROM user_procedures
 WHERE object_name = 'PKG_GESTION_COMMANDES'
   OR object_name LIKE 'PR_%' OR object_name LIKE 'FN_%'
 ORDER BY object_type, object_name;

-- ============================================================================
-- SAMPLE PACKAGE USAGE
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Sample Package Usage:
PROMPT ============================================
PROMPT

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('TEST 1: Using package functions');
  DBMS_OUTPUT.PUT_LINE('===============================');
  
  -- Call package functions
  DBMS_OUTPUT.PUT_LINE('Order 1 Total: €' || PKG_GESTION_COMMANDES.FN_GET_TOTAL_COMMANDE(1));
  DBMS_OUTPUT.PUT_LINE('Client 1 Discount: ' || PKG_GESTION_COMMANDES.FN_GET_REDUCTION_CLIENT(1) || '%');
  DBMS_OUTPUT.PUT_LINE('Client 1 Orders: ' || PKG_GESTION_COMMANDES.FN_NOMBRE_COMMANDES_CLIENT(1));
  DBMS_OUTPUT.PUT_LINE('Client 1 Total Spend: €' || PKG_GESTION_COMMANDES.FN_MONTANT_DEPENSE_CLIENT(1));
  
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('TEST 2: Applying discount');
  DBMS_OUTPUT.PUT_LINE('========================');
  DECLARE
    v_montant_final NUMBER(12,2);
  BEGIN
    v_montant_final := PKG_GESTION_COMMANDES.FN_APPLIQUER_REDUCTION(100, 15);
    DBMS_OUTPUT.PUT_LINE('€100 with 15% discount = €' || v_montant_final);
  END;
  END;
/

PROMPT
PROMPT ============================================
PROMPT Package initialization complete!
PROMPT ============================================
PROMPT

COMMIT;
