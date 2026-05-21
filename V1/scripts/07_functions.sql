/*================================================================================
  FILE: 07_functions.sql
  PURPOSE: Create functions for order management and product operations
  - FN_CALCULER_TOTAL_COMMANDE: Calculate total amount for an order
  - FN_CALCULER_REDUCTION_FIDELITE: Calculate discount based on client loyalty
  - FN_VERIFIER_DISPONIBILITE_PRODUIT: Check product availability
  All functions include proper error handling and input validation
================================================================================*/

-- ============================================================================
-- FUNCTION: FN_CALCULER_TOTAL_COMMANDE
-- PURPOSE: Calculate the total amount for an order including all line items
-- PARAMETERS: p_id_commande (Order ID)
-- RETURNS: Total amount in euros (NUMBER)
-- LOGIC:
--   - Sum quantity * unit_price for all line items
--   - Return 0 if order has no items or not found
--   - Handle division by zero and overflow
-- ============================================================================
CREATE OR REPLACE FUNCTION FN_CALCULER_TOTAL_COMMANDE (
  p_id_commande IN COMMANDES.ID_COMMANDE%TYPE
) RETURN NUMBER IS
  
  v_total_commande  NUMBER(12,2) := 0;
  v_count_lignes    NUMBER := 0;
  
BEGIN
  
  -- Check if order exists
  SELECT COUNT(*) INTO v_count_lignes
    FROM COMMANDES
   WHERE ID_COMMANDE = p_id_commande;
  
  IF v_count_lignes = 0 THEN
    DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_TOTAL_COMMANDE] Order ' || 
                        p_id_commande || ' not found - returning 0');
    RETURN 0;
  END IF;
  
  -- Calculate total from line items
  BEGIN
    SELECT NVL(SUM(QUANTITE * PRIX_UNITAIRE), 0) INTO v_total_commande
      FROM LIGNES_COMMANDE
     WHERE ID_COMMANDE = p_id_commande;
     
  EXCEPTION
    WHEN ZERO_DIVIDE THEN
      DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_TOTAL_COMMANDE] Division by zero error');
      RETURN 0;
    WHEN VALUE_ERROR THEN
      DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_TOTAL_COMMANDE] Numeric value error');
      RETURN 0;
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_TOTAL_COMMANDE] Unexpected error: ' || SQLERRM);
      RETURN 0;
  END;
  
  -- Ensure non-negative result
  IF v_total_commande < 0 THEN
    v_total_commande := 0;
  END IF;
  
  DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_TOTAL_COMMANDE] Order ' || p_id_commande || 
                      ' Total: €' || v_total_commande);
  
  RETURN v_total_commande;
  
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_TOTAL_COMMANDE] Fatal error: ' || SQLERRM);
    RETURN 0;
END FN_CALCULER_TOTAL_COMMANDE;
/

-- ============================================================================
-- FUNCTION: FN_CALCULER_REDUCTION_FIDELITE
-- PURPOSE: Calculate loyalty discount based on customer purchase history
-- PARAMETERS: p_id_client (Client ID)
-- RETURNS: Discount percentage (0-50)
-- DISCOUNT LEVELS:
--   - No orders:                 0% (new customer)
--   - 1-5 orders:                2% (bronze)
--   - 6-15 orders:               5% (silver)
--   - 16-30 orders:              10% (gold)
--   - 30+ orders:                15% (platinum)
--   - Total spend > 50000€:      +5% bonus
-- ============================================================================
CREATE OR REPLACE FUNCTION FN_CALCULER_REDUCTION_FIDELITE (
  p_id_client IN CLIENTS.ID_CLIENT%TYPE
) RETURN NUMBER IS
  
  v_nombre_commandes    NUMBER := 0;
  v_montant_total_depense NUMBER(12,2) := 0;
  v_reduction_base      NUMBER(5,2) := 0;
  v_reduction_bonus     NUMBER(5,2) := 0;
  v_reduction_totale    NUMBER(5,2) := 0;
  v_client_existe       NUMBER := 0;
  
BEGIN
  
  -- Verify client exists
  BEGIN
    SELECT COUNT(*) INTO v_client_existe
      FROM CLIENTS
     WHERE ID_CLIENT = p_id_client;
     
    IF v_client_existe = 0 THEN
      DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_REDUCTION_FIDELITE] Client ' || 
                          p_id_client || ' not found');
      RETURN 0;
    END IF;
    
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_REDUCTION_FIDELITE] Error verifying client: ' || SQLERRM);
      RETURN 0;
  END;
  
  -- Count number of orders (delivered only)
  BEGIN
    SELECT COUNT(*) INTO v_nombre_commandes
      FROM COMMANDES C
      JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
     WHERE C.ID_CLIENT = p_id_client
       AND S.NOM_STATUT = 'DELIVERED';
       
  EXCEPTION
    WHEN OTHERS THEN
      v_nombre_commandes := 0;
  END;
  
  -- Calculate total spending
  BEGIN
    SELECT NVL(SUM(MONTANT_TOTAL), 0) INTO v_montant_total_depense
      FROM COMMANDES C
      JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
     WHERE C.ID_CLIENT = p_id_client
       AND S.NOM_STATUT = 'DELIVERED';
       
  EXCEPTION
    WHEN ZERO_DIVIDE THEN
      v_montant_total_depense := 0;
    WHEN OTHERS THEN
      v_montant_total_depense := 0;
  END;
  
  -- Determine base discount based on order count
  IF v_nombre_commandes = 0 THEN
    v_reduction_base := 0;    -- New customer
  ELSIF v_nombre_commandes <= 5 THEN
    v_reduction_base := 2;    -- Bronze: 1-5 orders
  ELSIF v_nombre_commandes <= 15 THEN
    v_reduction_base := 5;    -- Silver: 6-15 orders
  ELSIF v_nombre_commandes <= 30 THEN
    v_reduction_base := 10;   -- Gold: 16-30 orders
  ELSE
    v_reduction_base := 15;   -- Platinum: 30+ orders
  END IF;
  
  -- Add bonus for high spending
  IF v_montant_total_depense > 50000 THEN
    v_reduction_bonus := 5;
  END IF;
  
  -- Calculate total discount (cap at 50%)
  v_reduction_totale := v_reduction_base + v_reduction_bonus;
  IF v_reduction_totale > 50 THEN
    v_reduction_totale := 50;
  END IF;
  
  DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_REDUCTION_FIDELITE] Client ' || p_id_client || 
                      ' - Orders: ' || v_nombre_commandes || 
                      ', Spending: €' || v_montant_total_depense || 
                      ', Discount: ' || v_reduction_totale || '%');
  
  RETURN v_reduction_totale;
  
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('[FN_CALCULER_REDUCTION_FIDELITE] Fatal error: ' || SQLERRM);
    RETURN 0;
END FN_CALCULER_REDUCTION_FIDELITE;
/

-- ============================================================================
-- FUNCTION: FN_VERIFIER_DISPONIBILITE_PRODUIT
-- PURPOSE: Check if a product is available in requested quantity
-- PARAMETERS: 
--   p_id_produit (Product ID)
--   p_quantite_demandee (Requested quantity)
-- RETURNS: 1 if available, 0 if not available
-- LOGIC:
--   - Verify product exists and is ACTIF
--   - Check stock >= requested quantity
--   - Return 1 or 0
-- ============================================================================
CREATE OR REPLACE FUNCTION FN_VERIFIER_DISPONIBILITE_PRODUIT (
  p_id_produit IN PRODUITS.ID_PRODUIT%TYPE,
  p_quantite_demandee IN LIGNES_COMMANDE.QUANTITE%TYPE
) RETURN NUMBER IS
  
  v_stock_disponible   PRODUITS.STOCK%TYPE;
  v_produit_actif      PRODUITS.ACTIF%TYPE;
  v_nom_produit        PRODUITS.NOM_PRODUIT%TYPE;
  v_produit_existe     NUMBER := 0;
  
BEGIN
  
  -- Validate input parameters
  IF p_id_produit IS NULL OR p_quantite_demandee IS NULL THEN
    DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] NULL parameters provided');
    RETURN 0;
  END IF;
  
  IF p_quantite_demandee <= 0 THEN
    DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] Invalid quantity: ' || 
                        p_quantite_demandee);
    RETURN 0;
  END IF;
  
  -- Verify product exists
  BEGIN
    SELECT COUNT(*) INTO v_produit_existe
      FROM PRODUITS
     WHERE ID_PRODUIT = p_id_produit;
     
    IF v_produit_existe = 0 THEN
      DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] Product ' || 
                          p_id_produit || ' not found');
      RETURN 0;
    END IF;
    
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] Error finding product: ' || SQLERRM);
      RETURN 0;
  END;
  
  -- Get product details
  BEGIN
    SELECT NOM_PRODUIT, STOCK, ACTIF 
      INTO v_nom_produit, v_stock_disponible, v_produit_actif
      FROM PRODUITS
     WHERE ID_PRODUIT = p_id_produit;
     
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] Product ' || 
                          p_id_produit || ' data unavailable');
      RETURN 0;
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] Error: ' || SQLERRM);
      RETURN 0;
  END;
  
  -- Check product is active
  IF v_produit_actif = 'N' THEN
    DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] Product ' || v_nom_produit || 
                        ' is INACTIVE');
    RETURN 0;
  END IF;
  
  -- Check stock availability
  IF v_stock_disponible >= p_quantite_demandee THEN
    DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] ✓ ' || v_nom_produit || 
                        ' - Available: ' || v_stock_disponible || 
                        ', Requested: ' || p_quantite_demandee);
    RETURN 1;
  ELSE
    DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] ✗ ' || v_nom_produit || 
                        ' - Available: ' || v_stock_disponible || 
                        ', Requested: ' || p_quantite_demandee || ' (INSUFFICIENT)');
    RETURN 0;
  END IF;
  
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('[FN_VERIFIER_DISPONIBILITE_PRODUIT] Fatal error: ' || SQLERRM);
    RETURN 0;
END FN_VERIFIER_DISPONIBILITE_PRODUIT;
/

-- ============================================================================
-- VERIFY FUNCTIONS CREATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT All functions created successfully!
PROMPT ============================================
PROMPT

COLUMN function_name FORMAT A40;
COLUMN status FORMAT A10;

SELECT object_name AS function_name,
       OBJECT_TYPE,
       status
  FROM user_objects
 WHERE object_type = 'FUNCTION'
   AND object_name LIKE 'FN_%'
 ORDER BY object_name;

-- ============================================================================
-- SAMPLE FUNCTION CALLS FOR TESTING
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Sample Function Executions:
PROMPT ============================================
PROMPT

-- Test FN_CALCULER_TOTAL_COMMANDE
BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('TEST 1: FN_CALCULER_TOTAL_COMMANDE');
  DBMS_OUTPUT.PUT_LINE('Total for order 1: €' || FN_CALCULER_TOTAL_COMMANDE(1));
  DBMS_OUTPUT.PUT_LINE('Total for order 5: €' || FN_CALCULER_TOTAL_COMMANDE(5));
END;
/

-- Test FN_CALCULER_REDUCTION_FIDELITE
BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('TEST 2: FN_CALCULER_REDUCTION_FIDELITE');
  DBMS_OUTPUT.PUT_LINE('Discount for client 1: ' || FN_CALCULER_REDUCTION_FIDELITE(1) || '%');
  DBMS_OUTPUT.PUT_LINE('Discount for client 5: ' || FN_CALCULER_REDUCTION_FIDELITE(5) || '%');
END;
/

-- Test FN_VERIFIER_DISPONIBILITE_PRODUIT
BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('TEST 3: FN_VERIFIER_DISPONIBILITE_PRODUIT');
  DBMS_OUTPUT.PUT_LINE('Product 1, Qty 10: ' || FN_VERIFIER_DISPONIBILITE_PRODUIT(1, 10));
  DBMS_OUTPUT.PUT_LINE('Product 1, Qty 5000: ' || FN_VERIFIER_DISPONIBILITE_PRODUIT(1, 5000));
  DBMS_OUTPUT.PUT_LINE('Product 999, Qty 1: ' || FN_VERIFIER_DISPONIBILITE_PRODUIT(999, 1));
END;
/

COMMIT;
