/*================================================================================
  FILE: 10_users_roles.sql
  PURPOSE: Create database roles, users, and assign privileges
  - Create 2 roles: GESTIONNAIRE_STOCK (inventory management)
  - Create 2 roles: CLIENT_APP (application users)
  - Create users and assign appropriate roles
  - Grant table-level and object-level privileges
  - Enable AUDIT tracking on PRODUITS table
================================================================================*/

-- ============================================================================
-- STEP 1: CREATE ROLES WITH SPECIFIC PERMISSIONS
-- ============================================================================

-- Role 1: GESTIONNAIRE_STOCK (Stock/Inventory Manager)
-- Purpose: Manage product inventory, stock levels, and product information
CREATE ROLE GESTIONNAIRE_STOCK;

-- Grant system privileges to stock manager role
GRANT CREATE SESSION TO GESTIONNAIRE_STOCK;
GRANT CREATE TABLE TO GESTIONNAIRE_STOCK;
GRANT CREATE VIEW TO GESTIONNAIRE_STOCK;
GRANT CREATE PROCEDURE TO GESTIONNAIRE_STOCK;

-- Grant table privileges to stock manager
GRANT SELECT, INSERT, UPDATE ON ADMIN_ECOMMERCE.PRODUITS TO GESTIONNAIRE_STOCK;
GRANT SELECT, INSERT, UPDATE ON ADMIN_ECOMMERCE.CATEGORIES TO GESTIONNAIRE_STOCK;
GRANT SELECT, INSERT, UPDATE ON ADMIN_ECOMMERCE.CAPTEURS TO GESTIONNAIRE_STOCK;
GRANT SELECT, INSERT, UPDATE ON ADMIN_ECOMMERCE.ALERTES TO GESTIONNAIRE_STOCK;
GRANT SELECT ON ADMIN_ECOMMERCE.COMMANDES TO GESTIONNAIRE_STOCK;
GRANT SELECT ON ADMIN_ECOMMERCE.LIGNES_COMMANDE TO GESTIONNAIRE_STOCK;
GRANT SELECT ON ADMIN_ECOMMERCE.CLIENTS TO GESTIONNAIRE_STOCK;

-- Grant procedure execution to stock manager
GRANT EXECUTE ON ADMIN_ECOMMERCE.SP_VALIDER_COMMANDE TO GESTIONNAIRE_STOCK;
GRANT EXECUTE ON ADMIN_ECOMMERCE.SP_GENERER_ALERTE_MAINTENANCE TO GESTIONNAIRE_STOCK;

-- Grant view access
GRANT SELECT ON ADMIN_ECOMMERCE.VW_COMMANDES_CLIENTS TO GESTIONNAIRE_STOCK;
GRANT SELECT ON ADMIN_ECOMMERCE.VW_VENTES_PAR_CATEGORIE TO GESTIONNAIRE_STOCK;

BEGIN
  DBMS_OUTPUT.PUT_LINE('[✓] Role GESTIONNAIRE_STOCK created with privileges');
END;
/

-- Role 2: CLIENT_APP (Application/Client Users)
-- Purpose: Limited access for external application users - read-only on products, order access
CREATE ROLE CLIENT_APP;

-- Grant system privileges to client app role
GRANT CREATE SESSION TO CLIENT_APP;

-- Grant SELECT on product/catalog tables (read-only)
GRANT SELECT ON ADMIN_ECOMMERCE.PRODUITS TO CLIENT_APP;
GRANT SELECT ON ADMIN_ECOMMERCE.CATEGORIES TO CLIENT_APP;
GRANT SELECT ON ADMIN_ECOMMERCE.CAPTEURS TO CLIENT_APP;
GRANT SELECT ON ADMIN_ECOMMERCE.CLIENTS TO CLIENT_APP;

-- Grant order access (select only, no insert)
GRANT SELECT ON ADMIN_ECOMMERCE.COMMANDES TO CLIENT_APP;
GRANT SELECT ON ADMIN_ECOMMERCE.LIGNES_COMMANDE TO CLIENT_APP;

-- Grant view access
GRANT SELECT ON ADMIN_ECOMMERCE.VW_COMMANDES_CLIENTS TO CLIENT_APP;
GRANT SELECT ON ADMIN_ECOMMERCE.VW_VENTES_PAR_CATEGORIE TO CLIENT_APP;
GRANT SELECT ON ADMIN_ECOMMERCE.MV_STATISTIQUES_MENSUELLES TO CLIENT_APP;

-- Grant function execution (read-only functions)
GRANT EXECUTE ON ADMIN_ECOMMERCE.FN_CALCULER_TOTAL_COMMANDE TO CLIENT_APP;
GRANT EXECUTE ON ADMIN_ECOMMERCE.FN_CALCULER_REDUCTION_FIDELITE TO CLIENT_APP;
GRANT EXECUTE ON ADMIN_ECOMMERCE.FN_VERIFIER_DISPONIBILITE_PRODUIT TO CLIENT_APP;

-- Grant package access (package functions)
GRANT EXECUTE ON ADMIN_ECOMMERCE.PKG_GESTION_COMMANDES TO CLIENT_APP;

BEGIN
  DBMS_OUTPUT.PUT_LINE('[✓] Role CLIENT_APP created with privileges');
END;
/

-- ============================================================================
-- STEP 2: CREATE USERS AND ASSIGN ROLES
-- ============================================================================

-- User 1: STOCK_MGR_01 (Stock Manager)
CREATE USER STOCK_MGR_01 IDENTIFIED BY Stock_Manager_Pwd_01
  DEFAULT TABLESPACE TS_ECOMMERCE
  TEMPORARY TABLESPACE TS_ECOMMERCE_TEMP
  QUOTA 50M ON TS_ECOMMERCE;

GRANT GESTIONNAIRE_STOCK TO STOCK_MGR_01;
GRANT UNLIMITED TABLESPACE TO STOCK_MGR_01;

BEGIN
  DBMS_OUTPUT.PUT_LINE('[✓] User STOCK_MGR_01 created and assigned GESTIONNAIRE_STOCK role');
END;
/

-- User 2: STOCK_MGR_02 (Stock Manager)
CREATE USER STOCK_MGR_02 IDENTIFIED BY Stock_Manager_Pwd_02
  DEFAULT TABLESPACE TS_ECOMMERCE
  TEMPORARY TABLESPACE TS_ECOMMERCE_TEMP
  QUOTA 50M ON TS_ECOMMERCE;

GRANT GESTIONNAIRE_STOCK TO STOCK_MGR_02;
GRANT UNLIMITED TABLESPACE TO STOCK_MGR_02;

BEGIN
  DBMS_OUTPUT.PUT_LINE('[✓] User STOCK_MGR_02 created and assigned GESTIONNAIRE_STOCK role');
END;
/

-- User 3: APP_USER_01 (Application User)
CREATE USER APP_USER_01 IDENTIFIED BY App_User_Pwd_01
  DEFAULT TABLESPACE TS_ECOMMERCE
  TEMPORARY TABLESPACE TS_ECOMMERCE_TEMP
  QUOTA 10M ON TS_ECOMMERCE;

GRANT CLIENT_APP TO APP_USER_01;

BEGIN
  DBMS_OUTPUT.PUT_LINE('[✓] User APP_USER_01 created and assigned CLIENT_APP role');
END;
/

-- User 4: APP_USER_02 (Application User)
CREATE USER APP_USER_02 IDENTIFIED BY App_User_Pwd_02
  DEFAULT TABLESPACE TS_ECOMMERCE
  TEMPORARY TABLESPACE TS_ECOMMERCE_TEMP
  QUOTA 10M ON TS_ECOMMERCE;

GRANT CLIENT_APP TO APP_USER_02;

BEGIN
  DBMS_OUTPUT.PUT_LINE('[✓] User APP_USER_02 created and assigned CLIENT_APP role');
END;
/

-- ============================================================================
-- STEP 3: CREATE AUDIT POLICY AND ENABLE AUDIT TRACKING
-- ============================================================================

-- Enable audit trail for PRODUITS table (UPDATE and DELETE operations)
PROMPT
PROMPT ============================================
PROMPT Enabling audit trail for PRODUITS table
PROMPT ============================================
PROMPT

-- Audit UPDATE operations on PRODUITS (all users)
AUDIT UPDATE ON ADMIN_ECOMMERCE.PRODUITS BY ACCESS;

BEGIN
  DBMS_OUTPUT.PUT_LINE('[✓] AUDIT enabled for UPDATE on PRODUITS table');
END;
/

-- Audit DELETE operations on PRODUITS (all users)
AUDIT DELETE ON ADMIN_ECOMMERCE.PRODUITS BY ACCESS;

BEGIN
  DBMS_OUTPUT.PUT_LINE('[✓] AUDIT enabled for DELETE on PRODUITS table');
END;
/

-- Audit INSERT operations on PRODUITS (all users)
AUDIT INSERT ON ADMIN_ECOMMERCE.PRODUITS BY ACCESS;

BEGIN
  DBMS_OUTPUT.PUT_LINE('[✓] AUDIT enabled for INSERT on PRODUITS table');
END;
/

-- Create AUDIT_TRAIL table if not exists
BEGIN
  EXECUTE IMMEDIATE 'CREATE TABLE AUDIT_TRAIL (
    ID_AUDIT        NUMBER(10) PRIMARY KEY,
    TABLE_NAME      VARCHAR2(50),
    OPERATION       VARCHAR2(20),
    USER_NAME       VARCHAR2(50),
    TIMESTAMP_AUDIT DATE,
    OLD_ROW_DATA    VARCHAR2(2000),
    NEW_ROW_DATA    VARCHAR2(2000)
  )';
  EXECUTE IMMEDIATE 'CREATE SEQUENCE SEQ_AUDIT_TRAIL START WITH 1 INCREMENT BY 1 NOCACHE NOMAXVALUE';
  DBMS_OUTPUT.PUT_LINE('[✓] AUDIT_TRAIL table created');
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = -955 THEN
      DBMS_OUTPUT.PUT_LINE('[⚠] AUDIT_TRAIL table already exists');
    ELSE
      RAISE;
    END IF;
END;
/

-- ============================================================================
-- STEP 4: VERIFY ROLES AND USERS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Verifying Roles and Users
PROMPT ============================================
PROMPT

-- Display roles
BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('ROLES CREATED:');
END;
/

SELECT * FROM DBA_ROLES WHERE ROLE IN ('GESTIONNAIRE_STOCK', 'CLIENT_APP');

-- Display users
BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('USERS CREATED:');
END;
/

SELECT USERNAME, ACCOUNT_STATUS, CREATED
  FROM DBA_USERS
 WHERE USERNAME IN ('STOCK_MGR_01', 'STOCK_MGR_02', 'APP_USER_01', 'APP_USER_02')
 ORDER BY USERNAME;

-- Display role assignments
BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('USER ROLE ASSIGNMENTS:');
END;
/

SELECT GRANTEE, GRANTED_ROLE
  FROM DBA_ROLE_PRIVS
 WHERE GRANTEE IN ('STOCK_MGR_01', 'STOCK_MGR_02', 'APP_USER_01', 'APP_USER_02')
 ORDER BY GRANTEE, GRANTED_ROLE;

-- ============================================================================
-- STEP 5: DISPLAY PRIVILEGE GRANTS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Table Privileges Granted to Roles
PROMPT ============================================
PROMPT

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('GESTIONNAIRE_STOCK Role Privileges:');
END;
/

COLUMN grantee FORMAT A25;
COLUMN table_name FORMAT A25;
COLUMN privilege FORMAT A10;

SELECT GRANTEE, TABLE_NAME, PRIVILEGE
  FROM DBA_TAB_PRIVS
 WHERE GRANTEE = 'GESTIONNAIRE_STOCK'
 ORDER BY TABLE_NAME, PRIVILEGE;

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('CLIENT_APP Role Privileges:');
END;
/

SELECT GRANTEE, TABLE_NAME, PRIVILEGE
  FROM DBA_TAB_PRIVS
 WHERE GRANTEE = 'CLIENT_APP'
 ORDER BY TABLE_NAME, PRIVILEGE;

-- ============================================================================
-- STEP 6: DEMONSTRATE USER PERMISSIONS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT User Permission Summary
PROMPT ============================================
PROMPT

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('USER: STOCK_MGR_01');
  DBMS_OUTPUT.PUT_LINE('  Role: GESTIONNAIRE_STOCK');
  DBMS_OUTPUT.PUT_LINE('  Can: SELECT/INSERT/UPDATE on PRODUITS, CATEGORIES, CAPTEURS, ALERTES');
  DBMS_OUTPUT.PUT_LINE('  Can: SELECT on COMMANDES, LIGNES_COMMANDE, CLIENTS');
  DBMS_OUTPUT.PUT_LINE('  Can: EXECUTE stored procedures for validation and alerts');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('USER: APP_USER_01');
  DBMS_OUTPUT.PUT_LINE('  Role: CLIENT_APP');
  DBMS_OUTPUT.PUT_LINE('  Can: SELECT on PRODUITS, CATEGORIES, CLIENTS');
  DBMS_OUTPUT.PUT_LINE('  Can: SELECT on COMMANDES (read orders only)');
  DBMS_OUTPUT.PUT_LINE('  Can: EXECUTE calculation and availability functions');
  DBMS_OUTPUT.PUT_LINE('  Cannot: INSERT/UPDATE/DELETE on any table');
  DBMS_OUTPUT.PUT_LINE('');
END;
/

-- ============================================================================
-- STEP 7: QUERY AUDIT INFORMATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Audit Configuration
PROMPT ============================================
PROMPT

-- Show current audit settings
BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('AUDIT TRAIL STATUS:');
  DBMS_OUTPUT.PUT_LINE('Object: ADMIN_ECOMMERCE.PRODUITS');
  DBMS_OUTPUT.PUT_LINE('Operations Audited:');
  DBMS_OUTPUT.PUT_LINE('  - INSERT (all users)');
  DBMS_OUTPUT.PUT_LINE('  - UPDATE (all users)');
  DBMS_OUTPUT.PUT_LINE('  - DELETE (all users)');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('Audit Records stored in: DBA_AUDIT_OBJECT');
  DBMS_OUTPUT.PUT_LINE('Query with: SELECT * FROM DBA_AUDIT_OBJECT WHERE OBJ_NAME = ''PRODUITS''');
  DBMS_OUTPUT.PUT_LINE('');
END;
/

-- Count audit records
DECLARE
  v_audit_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_audit_count
    FROM DBA_AUDIT_OBJECT
   WHERE OBJ_NAME = 'PRODUITS';
  DBMS_OUTPUT.PUT_LINE('Total audit records for PRODUITS: ' || v_audit_count);
END;
/

-- ============================================================================
-- CONNECTION INSTRUCTIONS FOR NEW USERS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Connection Instructions for New Users
PROMPT ============================================
PROMPT

PROMPT
PROMPT STOCK_MGR_01 (Inventory Manager):
PROMPT   sqlplus STOCK_MGR_01/Stock_Manager_Pwd_01@ORCL
PROMPT   - Can view and modify product inventory
PROMPT   - Can manage product information and sensors
PROMPT   - Can view orders and validate stock
PROMPT

PROMPT
PROMPT APP_USER_01 (Application User):
PROMPT   sqlplus APP_USER_01/App_User_Pwd_01@ORCL
PROMPT   - Read-only access to product catalog
PROMPT   - Can view orders (read-only)
PROMPT   - Can calculate order totals and discounts
PROMPT   - Cannot modify any data
PROMPT

-- ============================================================================
-- SECURITY RECOMMENDATIONS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Security Recommendations
PROMPT ============================================
PROMPT

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('1. CHANGE PASSWORDS IMMEDIATELY:');
  DBMS_OUTPUT.PUT_LINE('   ALTER USER STOCK_MGR_01 IDENTIFIED BY <new_strong_password>;');
  DBMS_OUTPUT.PUT_LINE('   ALTER USER APP_USER_01 IDENTIFIED BY <new_strong_password>;');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('2. MONITOR AUDIT TRAIL:');
  DBMS_OUTPUT.PUT_LINE('   SELECT * FROM DBA_AUDIT_OBJECT');
  DBMS_OUTPUT.PUT_LINE('   WHERE TIMESTAMP# >= TRUNC(SYSDATE - 1);');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('3. LOCK INACTIVE USERS:');
  DBMS_OUTPUT.PUT_LINE('   ALTER USER <username> ACCOUNT LOCK;');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('4. REVOKE UNNECESSARY PRIVILEGES:');
  DBMS_OUTPUT.PUT_LINE('   REVOKE <privilege> ON <table> FROM <username>;');
  DBMS_OUTPUT.PUT_LINE('');
END;
/

COMMIT;
