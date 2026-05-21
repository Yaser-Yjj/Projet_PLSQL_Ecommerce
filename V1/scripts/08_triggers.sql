/*================================================================================
  FILE: 08_triggers.sql
  PURPOSE: Create triggers for business rules, audit logging, and data integrity
  - TR_PRODUITS_PREVENT_NEGATIVE_STOCK: Prevent stock from going negative
  - TR_PRODUITS_AUDIT_LOG: Audit all UPDATE/DELETE operations on PRODUITS
  - TR_PRODUITS_UPDATE_MODIFICATION_DATE: Auto-update DATE_MODIFICATION
  Enforces data integrity and maintains audit trail
================================================================================*/

-- ============================================================================
-- SETUP: Add DATE_MODIFICATION column to PRODUITS if not exists
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'ALTER TABLE PRODUITS ADD DATE_MODIFICATION DATE DEFAULT SYSDATE';
  DBMS_OUTPUT.PUT_LINE('[✓] Column DATE_MODIFICATION added to PRODUITS');
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = -1430 THEN
      DBMS_OUTPUT.PUT_LINE('[⚠] Column DATE_MODIFICATION already exists');
    ELSE
      RAISE;
    END IF;
END;
/

-- ============================================================================
-- CREATE AUDIT_LOG TABLE FOR TRACKING CHANGES
-- ============================================================================
CREATE TABLE AUDIT_LOG (
  ID_AUDIT          NUMBER(10) PRIMARY KEY,
  TABLE_NAME        VARCHAR2(50) NOT NULL,
  OPERATION_TYPE    VARCHAR2(10) NOT NULL,
  RECORD_ID         NUMBER(10),
  COLUMN_NAME       VARCHAR2(50),
  OLD_VALUE         VARCHAR2(2000),
  NEW_VALUE         VARCHAR2(2000),
  USER_NAME         VARCHAR2(50),
  OPERATION_DATE    DATE DEFAULT SYSDATE,
  IP_ADDRESS        VARCHAR2(45),
  SESSION_ID        NUMBER
);

CREATE SEQUENCE SEQ_AUDIT_LOG START WITH 1 INCREMENT BY 1 NOCACHE NOMAXVALUE;

-- ============================================================================
-- TRIGGER 1: TR_PRODUITS_PREVENT_NEGATIVE_STOCK
-- PURPOSE: Business Rule - Prevent stock from becoming negative
-- FIRES ON: UPDATE or INSERT on PRODUITS table
-- LOGIC:
--   - Before any INSERT or UPDATE operation
--   - Check if STOCK column would become negative
--   - Raise exception if violation detected
--   - Log attempt to ERROR_LOG
-- ============================================================================
CREATE OR REPLACE TRIGGER TR_PRODUITS_PREVENT_NEGATIVE_STOCK
  BEFORE INSERT OR UPDATE ON PRODUITS
  FOR EACH ROW
  DECLARE
    v_error_msg VARCHAR2(1000);
  BEGIN
    
    -- Check for negative stock
    IF :NEW.STOCK < 0 THEN
      v_error_msg := 'BUSINESS RULE VIOLATION: Stock cannot be negative for product ' || 
                    :NEW.ID_PRODUIT || '. Attempted value: ' || :NEW.STOCK;
      
      -- Log to ERROR_LOG
      INSERT INTO ERROR_LOG (ID_ERROR, ERROR_CODE, ERROR_MESSAGE, PACKAGE_NAME,
                             PROCEDURE_NAME, USER_NAME)
      VALUES (SEQ_ERROR_LOG.NEXTVAL, -20100, v_error_msg, 'TRIGGER',
              'TR_PRODUITS_PREVENT_NEGATIVE_STOCK', USER);
      COMMIT;
      
      DBMS_OUTPUT.PUT_LINE('[✗] ' || v_error_msg);
      RAISE_APPLICATION_ERROR(-20100, v_error_msg);
    END IF;
    
    -- Log successful stock updates (for monitoring)
    IF UPDATING AND :OLD.STOCK <> :NEW.STOCK THEN
      DBMS_OUTPUT.PUT_LINE('[✓] Stock update authorized for product ' || 
                          :NEW.ID_PRODUIT || 
                          ' from ' || :OLD.STOCK || ' to ' || :NEW.STOCK);
    END IF;
    
  END TR_PRODUITS_PREVENT_NEGATIVE_STOCK;
/

-- ============================================================================
-- TRIGGER 2: TR_PRODUITS_AUDIT_LOG
-- PURPOSE: Audit Trigger - Log all UPDATE and DELETE operations on PRODUITS
-- FIRES ON: UPDATE or DELETE on PRODUITS table
-- LOGIC:
--   - After any UPDATE or DELETE operation
--   - Capture old and new values for key columns
--   - Insert audit record with user and timestamp
--   - Track: ID_PRODUIT, NOM_PRODUIT, PRIX, STOCK, ACTIF
-- ============================================================================
CREATE OR REPLACE TRIGGER TR_PRODUITS_AUDIT_LOG
  AFTER UPDATE OR DELETE ON PRODUITS
  FOR EACH ROW
  DECLARE
    v_operation_type  VARCHAR2(10);
    v_product_id      NUMBER(10);
    v_audit_count     NUMBER := 0;
  BEGIN
    
    -- Determine operation type
    IF DELETING THEN
      v_operation_type := 'DELETE';
      v_product_id := :OLD.ID_PRODUIT;
    ELSE
      v_operation_type := 'UPDATE';
      v_product_id := :NEW.ID_PRODUIT;
    END IF;
    
    -- Audit NOM_PRODUIT changes
    IF UPDATING AND :OLD.NOM_PRODUIT <> :NEW.NOM_PRODUIT THEN
      INSERT INTO AUDIT_LOG (ID_AUDIT, TABLE_NAME, OPERATION_TYPE, RECORD_ID,
                             COLUMN_NAME, OLD_VALUE, NEW_VALUE, USER_NAME)
      VALUES (SEQ_AUDIT_LOG.NEXTVAL, 'PRODUITS', v_operation_type, v_product_id,
              'NOM_PRODUIT', :OLD.NOM_PRODUIT, :NEW.NOM_PRODUIT, USER);
      v_audit_count := v_audit_count + 1;
    END IF;
    
    -- Audit PRIX changes
    IF UPDATING AND :OLD.PRIX <> :NEW.PRIX THEN
      INSERT INTO AUDIT_LOG (ID_AUDIT, TABLE_NAME, OPERATION_TYPE, RECORD_ID,
                             COLUMN_NAME, OLD_VALUE, NEW_VALUE, USER_NAME)
      VALUES (SEQ_AUDIT_LOG.NEXTVAL, 'PRODUITS', v_operation_type, v_product_id,
              'PRIX', TO_CHAR(:OLD.PRIX), TO_CHAR(:NEW.PRIX), USER);
      v_audit_count := v_audit_count + 1;
    END IF;
    
    -- Audit STOCK changes
    IF UPDATING AND :OLD.STOCK <> :NEW.STOCK THEN
      INSERT INTO AUDIT_LOG (ID_AUDIT, TABLE_NAME, OPERATION_TYPE, RECORD_ID,
                             COLUMN_NAME, OLD_VALUE, NEW_VALUE, USER_NAME)
      VALUES (SEQ_AUDIT_LOG.NEXTVAL, 'PRODUITS', v_operation_type, v_product_id,
              'STOCK', TO_CHAR(:OLD.STOCK), TO_CHAR(:NEW.STOCK), USER);
      v_audit_count := v_audit_count + 1;
    END IF;
    
    -- Audit ACTIF changes
    IF UPDATING AND :OLD.ACTIF <> :NEW.ACTIF THEN
      INSERT INTO AUDIT_LOG (ID_AUDIT, TABLE_NAME, OPERATION_TYPE, RECORD_ID,
                             COLUMN_NAME, OLD_VALUE, NEW_VALUE, USER_NAME)
      VALUES (SEQ_AUDIT_LOG.NEXTVAL, 'PRODUITS', v_operation_type, v_product_id,
              'ACTIF', :OLD.ACTIF, :NEW.ACTIF, USER);
      v_audit_count := v_audit_count + 1;
    END IF;
    
    -- Audit DELETE operation - log all columns
    IF DELETING THEN
      INSERT INTO AUDIT_LOG (ID_AUDIT, TABLE_NAME, OPERATION_TYPE, RECORD_ID,
                             COLUMN_NAME, OLD_VALUE, USER_NAME)
      VALUES (SEQ_AUDIT_LOG.NEXTVAL, 'PRODUITS', 'DELETE', v_product_id,
              'FULL_RECORD', :OLD.NOM_PRODUIT || ' (ID:' || :OLD.ID_PRODUIT || ')', USER);
      v_audit_count := 1;
    END IF;
    
    -- Log audit activity
    IF v_audit_count > 0 THEN
      DBMS_OUTPUT.PUT_LINE('[AUDIT] ' || v_operation_type || ' operation logged for Product ' || 
                          v_product_id || ' (' || v_audit_count || ' field(s) changed)');
    END IF;
    
  END TR_PRODUITS_AUDIT_LOG;
/

-- ============================================================================
-- TRIGGER 3: TR_PRODUITS_UPDATE_MODIFICATION_DATE
-- PURPOSE: Technical Trigger - Automatically update DATE_MODIFICATION timestamp
-- FIRES ON: UPDATE on PRODUITS table
-- LOGIC:
--   - Before any UPDATE operation
--   - Set DATE_MODIFICATION to current system timestamp (SYSDATE)
--   - Ensures all modifications are timestamped
-- ============================================================================
CREATE OR REPLACE TRIGGER TR_PRODUITS_UPDATE_MODIFICATION_DATE
  BEFORE UPDATE ON PRODUITS
  FOR EACH ROW
  BEGIN
    
    -- Always update modification date when record is updated
    :NEW.DATE_MODIFICATION := SYSDATE;
    
    DBMS_OUTPUT.PUT_LINE('[AUTO-UPDATE] DATE_MODIFICATION set to ' || 
                        TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') || 
                        ' for Product ' || :NEW.ID_PRODUIT);
    
  END TR_PRODUITS_UPDATE_MODIFICATION_DATE;
/

-- ============================================================================
-- VERIFY TRIGGERS CREATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT All triggers created successfully!
PROMPT ============================================
PROMPT

COLUMN trigger_name FORMAT A40;
COLUMN trigger_type FORMAT A20;
COLUMN trigger_event FORMAT A15;
COLUMN status FORMAT A10;

SELECT trigger_name,
       trigger_type,
       triggering_event AS trigger_event,
       status
  FROM user_triggers
 WHERE trigger_name LIKE 'TR_%'
 ORDER BY trigger_name;

-- ============================================================================
-- DISPLAY TABLES CREATED FOR TRIGGERS
-- ============================================================================
PROMPT
PROMPT Supporting Tables for Triggers:
PROMPT

SELECT table_name
  FROM user_tables
 WHERE table_name IN ('AUDIT_LOG', 'ERROR_LOG')
 ORDER BY table_name;

PROMPT
PROMPT Sequences for Audit/Error Logging:
PROMPT

SELECT sequence_name, last_number
  FROM user_sequences
 WHERE sequence_name IN ('SEQ_AUDIT_LOG', 'SEQ_ERROR_LOG')
 ORDER BY sequence_name;

COMMIT;

-- ============================================================================
-- SAMPLE TRIGGER DEMONSTRATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Sample Trigger Demonstrations:
PROMPT ============================================
PROMPT

PROMPT
PROMPT TEST 1: TR_PRODUITS_PREVENT_NEGATIVE_STOCK
PROMPT (Attempting to set negative stock - should fail)
PROMPT

BEGIN
  BEGIN
    UPDATE PRODUITS 
       SET STOCK = -100 
     WHERE ID_PRODUIT = 1;
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('[EXPECTED ERROR] ' || SQLERRM);
  END;
END;
/

PROMPT
PROMPT TEST 2: TR_PRODUITS_UPDATE_MODIFICATION_DATE
PROMPT (Updating price - should auto-update DATE_MODIFICATION)
PROMPT

BEGIN
  -- Check initial DATE_MODIFICATION
  DECLARE
    v_date_before DATE;
    v_date_after DATE;
    v_product_id NUMBER := 1;
  BEGIN
    SELECT DATE_MODIFICATION INTO v_date_before
      FROM PRODUITS WHERE ID_PRODUIT = v_product_id;
    
    DBMS_OUTPUT.PUT_LINE('Before: DATE_MODIFICATION = ' || 
                        TO_CHAR(v_date_before, 'YYYY-MM-DD HH24:MI:SS'));
    
    -- Small delay to make timestamp visible
    DBMS_LOCK.SLEEP(1);
    
    -- Update price
    UPDATE PRODUITS SET PRIX = PRIX * 1.05 WHERE ID_PRODUIT = v_product_id;
    
    SELECT DATE_MODIFICATION INTO v_date_after
      FROM PRODUITS WHERE ID_PRODUIT = v_product_id;
    
    DBMS_OUTPUT.PUT_LINE('After:  DATE_MODIFICATION = ' || 
                        TO_CHAR(v_date_after, 'YYYY-MM-DD HH24:MI:SS'));
    
    IF v_date_after > v_date_before THEN
      DBMS_OUTPUT.PUT_LINE('[✓] Timestamp automatically updated');
    END IF;
  END;
END;
/

PROMPT
PROMPT TEST 3: TR_PRODUITS_AUDIT_LOG
PROMPT (Checking audit log for recent changes)
PROMPT

SELECT COUNT(*) AS audit_records
  FROM AUDIT_LOG
 WHERE OPERATION_DATE >= SYSDATE - 1
 ORDER BY OPERATION_DATE DESC;

COMMIT;
