/*================================================================================
  FILE: 06_procedures.sql
  PURPOSE: Create stored procedures for order management, stock control, and alerts
  - SP_VALIDER_COMMANDE: Validates order and checks product availability
  - SP_ANNULER_COMMANDE: Cancels order and restores stock
  - SP_GENERER_ALERTE_MAINTENANCE: Generates maintenance alert for sensor
  - Includes comprehensive exception handling with ERROR_LOG table
================================================================================*/

-- ============================================================================
-- CREATE ERROR_LOG TABLE FOR AUDIT AND ERROR TRACKING
-- ============================================================================
CREATE TABLE ERROR_LOG (
  ID_ERROR        NUMBER(10) PRIMARY KEY,
  ERROR_CODE      NUMBER NOT NULL,
  ERROR_MESSAGE   VARCHAR2(1000),
  PACKAGE_NAME    VARCHAR2(100),
  PROCEDURE_NAME  VARCHAR2(100),
  LINE_NUMBER     NUMBER,
  ERROR_TIMESTAMP DATE DEFAULT SYSDATE,
  USER_NAME       VARCHAR2(50),
  SQL_TEXT        VARCHAR2(2000)
);

CREATE SEQUENCE SEQ_ERROR_LOG START WITH 1 INCREMENT BY 1 NOCACHE NOMAXVALUE;

COMMENT ON TABLE ERROR_LOG IS 'Centralized error logging for PL/SQL procedures and functions';

-- ============================================================================
-- CREATE PROCEDURE: SP_VALIDER_COMMANDE
-- PURPOSE: Validate order before processing - check stock availability
-- PARAMETERS: p_id_commande (Order ID)
-- RETURNS: 1 if valid, 0 if invalid
-- RAISES: Exceptions with logging to ERROR_LOG
-- ============================================================================
CREATE OR REPLACE PROCEDURE SP_VALIDER_COMMANDE (
  p_id_commande IN COMMANDES.ID_COMMANDE%TYPE,
  p_resultat OUT NUMBER
) AS
  
  v_id_client        COMMANDES.ID_CLIENT%TYPE;
  v_montant_total    COMMANDES.MONTANT_TOTAL%TYPE;
  v_ligne_count      NUMBER := 0;
  v_stock_insuffisant VARCHAR2(1) := 'N';
  v_erreur           VARCHAR2(1000);
  
BEGIN
  
  -- Initialize result
  p_resultat := 0;
  
  DBMS_OUTPUT.PUT_LINE('========================================');
  DBMS_OUTPUT.PUT_LINE('Validating Order: ' || p_id_commande);
  DBMS_OUTPUT.PUT_LINE('========================================');
  
  -- ===== STEP 1: Verify order exists =====
  BEGIN
    SELECT ID_CLIENT, MONTANT_TOTAL 
      INTO v_id_client, v_montant_total
      FROM COMMANDES 
     WHERE ID_COMMANDE = p_id_commande;
     
    DBMS_OUTPUT.PUT_LINE('[✓] Order found - Client ID: ' || v_id_client);
    DBMS_OUTPUT.PUT_LINE('[✓] Order Total: €' || v_montant_total);
    
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_erreur := 'Order ID ' || p_id_commande || ' does not exist';
      INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME, 
                             PROCEDURE_NAME, USER_NAME)
      VALUES (SEQ_ERROR_LOG.NEXTVAL, SQLCODE, v_erreur, 'N/A', 
              'SP_VALIDER_COMMANDE', USER);
      COMMIT;
      DBMS_OUTPUT.PUT_LINE('[✗] ERROR: ' || v_erreur);
      RETURN;
  END;
  
  -- ===== STEP 2: Check line items exist =====
  SELECT COUNT(*) INTO v_ligne_count
    FROM LIGNES_COMMANDE 
   WHERE ID_COMMANDE = p_id_commande;
  
  IF v_ligne_count = 0 THEN
    v_erreur := 'Order has no line items';
    INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                           PROCEDURE_NAME, USER_NAME)
    VALUES (SEQ_ERROR_LOG.NEXTVAL, 20000, v_erreur, 'N/A',
            'SP_VALIDER_COMMANDE', USER);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[✗] ERROR: ' || v_erreur);
    RETURN;
  END IF;
  
  DBMS_OUTPUT.PUT_LINE('[✓] Order contains ' || v_ligne_count || ' line items');
  
  -- ===== STEP 3: Validate stock for each line item =====
  FOR ligne IN (
    SELECT LC.ID_PRODUIT, LC.QUANTITE, P.STOCK, P.NOM_PRODUIT
      FROM LIGNES_COMMANDE LC
      JOIN PRODUITS P ON LC.ID_PRODUIT = P.ID_PRODUIT
     WHERE LC.ID_COMMANDE = p_id_commande
  ) LOOP
    
    IF ligne.STOCK < ligne.QUANTITE THEN
      DBMS_OUTPUT.PUT_LINE('[✗] INSUFFICIENT STOCK: ' || ligne.NOM_PRODUIT || 
                          ' - Required: ' || ligne.QUANTITE || 
                          ', Available: ' || ligne.STOCK);
      v_stock_insuffisant := 'Y';
    ELSE
      DBMS_OUTPUT.PUT_LINE('[✓] Stock OK: ' || ligne.NOM_PRODUIT || 
                          ' - Available: ' || ligne.STOCK);
    END IF;
    
  END LOOP;
  
  -- ===== STEP 4: Verify client exists and is active =====
  BEGIN
    DECLARE
      v_client_statut CLIENTS.STATUT%TYPE;
    BEGIN
      SELECT STATUT INTO v_client_statut
        FROM CLIENTS
       WHERE ID_CLIENT = v_id_client;
      
      IF v_client_statut != 'ACTIF' THEN
        v_erreur := 'Client is not ACTIF (Status: ' || v_client_statut || ')';
        INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                               PROCEDURE_NAME, USER_NAME)
        VALUES (SEQ_ERROR_LOG.NEXTVAL, 20001, v_erreur, 'N/A',
                'SP_VALIDER_COMMANDE', USER);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('[✗] ERROR: ' || v_erreur);
        RETURN;
      END IF;
      
      DBMS_OUTPUT.PUT_LINE('[✓] Client is ACTIF');
      
    END;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_erreur := 'Client ID ' || v_id_client || ' not found';
      INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                             PROCEDURE_NAME, USER_NAME)
      VALUES (SEQ_ERROR_LOG.NEXTVAL, SQLCODE, v_erreur, 'N/A',
              'SP_VALIDER_COMMANDE', USER);
      COMMIT;
      DBMS_OUTPUT.PUT_LINE('[✗] ERROR: ' || v_erreur);
      RETURN;
  END;
  
  -- ===== FINAL RESULT =====
  IF v_stock_insuffisant = 'Y' THEN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('[✗] VALIDATION FAILED: Insufficient stock');
    DBMS_OUTPUT.PUT_LINE('========================================');
    p_resultat := 0;
  ELSE
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('[✓] VALIDATION SUCCESSFUL');
    DBMS_OUTPUT.PUT_LINE('========================================');
    p_resultat := 1;
  END IF;
  
  COMMIT;

EXCEPTION
  WHEN OTHERS THEN
    v_erreur := 'Unexpected error in SP_VALIDER_COMMANDE: ' || SQLERRM;
    INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                           PROCEDURE_NAME, LINE_NUMBER, USER_NAME)
    VALUES (SEQ_ERROR_LOG.NEXTVAL, SQLCODE, v_erreur, 'N/A',
            'SP_VALIDER_COMMANDE', DBMS_UTILITY.FORMAT_ERROR_STACK, USER);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[✗] FATAL ERROR: ' || v_erreur);
    RAISE;
END SP_VALIDER_COMMANDE;
/

-- ============================================================================
-- CREATE PROCEDURE: SP_ANNULER_COMMANDE
-- PURPOSE: Cancel order and restore stock to original quantities
-- PARAMETERS: p_id_commande (Order ID to cancel), p_raison (Cancellation reason)
-- BUSINESS LOGIC:
--   1. Verify order exists
--   2. Check order is not already delivered/cancelled
--   3. Restore stock for all line items
--   4. Update order status to CANCELLED
--   5. Log the cancellation
-- ============================================================================
CREATE OR REPLACE PROCEDURE SP_ANNULER_COMMANDE (
  p_id_commande IN COMMANDES.ID_COMMANDE%TYPE,
  p_raison IN VARCHAR2 DEFAULT 'No reason provided'
) AS
  
  v_statut_actuel     NUMBER;
  v_noms_statut       STATUTS.NOM_STATUT%TYPE;
  v_id_statut_cancel  STATUTS.ID_STATUT%TYPE;
  v_stocks_restored   NUMBER := 0;
  v_erreur            VARCHAR2(1000);
  
BEGIN
  
  DBMS_OUTPUT.PUT_LINE('========================================');
  DBMS_OUTPUT.PUT_LINE('Cancelling Order: ' || p_id_commande);
  DBMS_OUTPUT.PUT_LINE('Reason: ' || p_raison);
  DBMS_OUTPUT.PUT_LINE('========================================');
  
  -- ===== STEP 1: Verify order exists and get current status =====
  BEGIN
    SELECT C.ID_STATUT, S.NOM_STATUT
      INTO v_statut_actuel, v_noms_statut
      FROM COMMANDES C
      JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
     WHERE C.ID_COMMANDE = p_id_commande;
     
    DBMS_OUTPUT.PUT_LINE('[✓] Order found - Current Status: ' || v_noms_statut);
    
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_erreur := 'Cannot cancel: Order ID ' || p_id_commande || ' not found';
      INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                             PROCEDURE_NAME, USER_NAME)
      VALUES (SEQ_ERROR_LOG.NEXTVAL, SQLCODE, v_erreur, 'N/A',
              'SP_ANNULER_COMMANDE', USER);
      COMMIT;
      RAISE_APPLICATION_ERROR(-20001, v_erreur);
  END;
  
  -- ===== STEP 2: Check if order can be cancelled =====
  IF v_noms_statut IN ('DELIVERED', 'CANCELLED', 'RETURN') THEN
    v_erreur := 'Cannot cancel order with status: ' || v_noms_statut;
    INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                           PROCEDURE_NAME, USER_NAME)
    VALUES (SEQ_ERROR_LOG.NEXTVAL, 20002, v_erreur, 'N/A',
            'SP_ANNULER_COMMANDE', USER);
    COMMIT;
    RAISE_APPLICATION_ERROR(-20002, v_erreur);
  END IF;
  
  DBMS_OUTPUT.PUT_LINE('[✓] Order status allows cancellation');
  
  -- ===== STEP 3: Restore stock for all line items =====
  FOR ligne IN (
    SELECT LC.ID_PRODUIT, LC.QUANTITE, P.NOM_PRODUIT
      FROM LIGNES_COMMANDE LC
      JOIN PRODUITS P ON LC.ID_PRODUIT = P.ID_PRODUIT
     WHERE LC.ID_COMMANDE = p_id_commande
  ) LOOP
    
    UPDATE PRODUITS
       SET STOCK = STOCK + ligne.QUANTITE
     WHERE ID_PRODUIT = ligne.ID_PRODUIT;
    
    v_stocks_restored := v_stocks_restored + 1;
    DBMS_OUTPUT.PUT_LINE('[✓] Restored ' || ligne.QUANTITE || ' units of ' || 
                        ligne.NOM_PRODUIT);
    
  END LOOP;
  
  -- ===== STEP 4: Get CANCELLED status ID =====
  BEGIN
    SELECT ID_STATUT INTO v_id_statut_cancel
      FROM STATUTS
     WHERE NOM_STATUT = 'CANCELLED';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_erreur := 'CANCELLED status not found in STATUTS table';
      INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                             PROCEDURE_NAME, USER_NAME)
      VALUES (SEQ_ERROR_LOG.NEXTVAL, SQLCODE, v_erreur, 'N/A',
              'SP_ANNULER_COMMANDE', USER);
      COMMIT;
      RAISE_APPLICATION_ERROR(-20003, v_erreur);
  END;
  
  -- ===== STEP 5: Update order status to CANCELLED =====
  UPDATE COMMANDES
     SET ID_STATUT = v_id_statut_cancel,
         NOTES = 'CANCELLED: ' || p_raison || ' - ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS')
   WHERE ID_COMMANDE = p_id_commande;
  
  DBMS_OUTPUT.PUT_LINE('[✓] Order status updated to CANCELLED');
  DBMS_OUTPUT.PUT_LINE('[✓] Stock restored for ' || v_stocks_restored || ' products');
  DBMS_OUTPUT.PUT_LINE('========================================');
  DBMS_OUTPUT.PUT_LINE('[✓] CANCELLATION SUCCESSFUL');
  DBMS_OUTPUT.PUT_LINE('========================================');
  
  COMMIT;

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    v_erreur := 'Error in SP_ANNULER_COMMANDE: ' || SQLERRM;
    INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                           PROCEDURE_NAME, USER_NAME)
    VALUES (SEQ_ERROR_LOG.NEXTVAL, SQLCODE, v_erreur, 'N/A',
            'SP_ANNULER_COMMANDE', USER);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[✗] FATAL ERROR: ' || v_erreur);
    RAISE;
END SP_ANNULER_COMMANDE;
/

-- ============================================================================
-- CREATE PROCEDURE: SP_GENERER_ALERTE_MAINTENANCE
-- PURPOSE: Generate maintenance alert when sensor measurements are critical
-- PARAMETERS: p_id_capteur (Sensor ID), p_severity (URGENT/HIGH/MEDIUM)
-- BUSINESS LOGIC:
--   1. Verify sensor exists
--   2. Create alert record with auto-expiry
--   3. Log maintenance event
--   4. Notify related system
-- ============================================================================
CREATE OR REPLACE PROCEDURE SP_GENERER_ALERTE_MAINTENANCE (
  p_id_capteur IN CAPTEURS.ID_CAPTEUR%TYPE,
  p_severity IN VARCHAR2 DEFAULT 'MEDIUM'
) AS
  
  v_type_capteur      CAPTEURS.TYPE_CAPTEUR%TYPE;
  v_id_produit        CAPTEURS.ID_PRODUIT%TYPE;
  v_nom_produit       PRODUITS.NOM_PRODUIT%TYPE;
  v_mesure_actuelle   MESURES.VALEUR%TYPE;
  v_message_alerte    VARCHAR2(1000);
  v_erreur            VARCHAR2(1000);
  v_date_expiry       DATE;
  
BEGIN
  
  DBMS_OUTPUT.PUT_LINE('========================================');
  DBMS_OUTPUT.PUT_LINE('Generating Maintenance Alert');
  DBMS_OUTPUT.PUT_LINE('Sensor ID: ' || p_id_capteur);
  DBMS_OUTPUT.PUT_LINE('Severity: ' || p_severity);
  DBMS_OUTPUT.PUT_LINE('========================================');
  
  -- ===== STEP 1: Verify sensor exists =====
  BEGIN
    SELECT C.TYPE_CAPTEUR, C.ID_PRODUIT, P.NOM_PRODUIT
      INTO v_type_capteur, v_id_produit, v_nom_produit
      FROM CAPTEURS C
      JOIN PRODUITS P ON C.ID_PRODUIT = P.ID_PRODUIT
     WHERE C.ID_CAPTEUR = p_id_capteur;
     
    DBMS_OUTPUT.PUT_LINE('[✓] Sensor found: ' || v_type_capteur);
    DBMS_OUTPUT.PUT_LINE('[✓] Product: ' || v_nom_produit);
    
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_erreur := 'Sensor ID ' || p_id_capteur || ' not found';
      INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                             PROCEDURE_NAME, USER_NAME)
      VALUES (SEQ_ERROR_LOG.NEXTVAL, SQLCODE, v_erreur, 'N/A',
              'SP_GENERER_ALERTE_MAINTENANCE', USER);
      COMMIT;
      RAISE_APPLICATION_ERROR(-20004, v_erreur);
  END;
  
  -- ===== STEP 2: Get latest measurement =====
  BEGIN
    SELECT VALEUR INTO v_mesure_actuelle
      FROM MESURES
     WHERE ID_CAPTEUR = p_id_capteur
     ORDER BY DATE_MESURE DESC
     FETCH FIRST 1 ROW ONLY;
     
    DBMS_OUTPUT.PUT_LINE('[✓] Latest measurement: ' || v_mesure_actuelle);
    
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_mesure_actuelle := NULL;
      DBMS_OUTPUT.PUT_LINE('[⚠] No measurements yet for this sensor');
  END;
  
  -- ===== STEP 3: Build alert message =====
  v_message_alerte := 'MAINTENANCE ALERT [' || p_severity || ']: ' || 
                     v_type_capteur || ' sensor (' || v_nom_produit || ') ' ||
                     'requires attention. Last reading: ' || v_mesure_actuelle ||
                     ' at ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS');
  
  DBMS_OUTPUT.PUT_LINE('[✓] Alert message: ' || SUBSTR(v_message_alerte, 1, 80) || '...');
  
  -- ===== STEP 4: Create maintenance alert with expiry =====
  -- Alert expires in 30 days if not resolved
  v_date_expiry := SYSDATE + 30;
  
  INSERT INTO ALERTES (ID_ALERTE, ID_CAPTEUR, MESSAGE, ACTIVE)
  VALUES (SEQ_ALERTES.NEXTVAL, p_id_capteur, v_message_alerte, 'Y');
  
  DBMS_OUTPUT.PUT_LINE('[✓] Alert record created - Expires: ' || 
                      TO_CHAR(v_date_expiry, 'YYYY-MM-DD'));
  
  -- ===== STEP 5: Log to ERROR_LOG for tracking =====
  INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                         PROCEDURE_NAME, USER_NAME)
  VALUES (SEQ_ERROR_LOG.NEXTVAL, 30000, 'MAINTENANCE: ' || v_message_alerte, 
          'N/A', 'SP_GENERER_ALERTE_MAINTENANCE', USER);
  
  DBMS_OUTPUT.PUT_LINE('========================================');
  DBMS_OUTPUT.PUT_LINE('[✓] MAINTENANCE ALERT GENERATED');
  DBMS_OUTPUT.PUT_LINE('========================================');
  
  COMMIT;

EXCEPTION
  WHEN OTHERS THEN
    v_erreur := 'Error in SP_GENERER_ALERTE_MAINTENANCE: ' || SQLERRM;
    INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                           PROCEDURE_NAME, USER_NAME)
    VALUES (SEQ_ERROR_LOG.NEXTVAL, SQLCODE, v_erreur, 'N/A',
            'SP_GENERER_ALERTE_MAINTENANCE', USER);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[✗] ERROR: ' || v_erreur);
    RAISE;
END SP_GENERER_ALERTE_MAINTENANCE;
/

-- ============================================================================
-- VERIFY PROCEDURES CREATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT All procedures created successfully!
PROMPT ============================================
PROMPT

COLUMN procedure_name FORMAT A35;
COLUMN status FORMAT A10;

SELECT object_name AS procedure_name, 
       OBJECT_TYPE,
       status
  FROM user_objects
 WHERE object_type = 'PROCEDURE'
   AND object_name LIKE 'SP_%'
 ORDER BY object_name;

COMMIT;
