/*================================================================================
  FILE: 00_setup.sql
  PURPOSE: Initial Oracle Database Setup for E-Commerce Industrial IoT Platform
  - Creates tablespaces
  - Creates database user with proper quota and privileges
  - Provides connection instructions
================================================================================*/

-- ============================================================================
-- STEP 1: CREATE TABLESPACE FOR DATA (IF DBA PRIVILEGES AVAILABLE)
-- ============================================================================
-- NOTE: Tablespace creation requires SYSDBA privileges
-- If you get ORA-01031 error, this script should be run by DBA:
--   sqlplus / as sysdba @00_setup.sql
-- 
-- For non-DBA users, skip these steps and use existing tablespaces (USERS, TEMP)
-- Uncomment lines below if you have DBA privileges:
/*
CREATE TABLESPACE TS_ECOMMERCE
  DATAFILE 'ecommerce_data.dbf'
  SIZE 100M
  AUTOEXTEND ON
  NEXT 10M
  MAXSIZE UNLIMITED;
*/

-- ============================================================================
-- STEP 2: CREATE TABLESPACE FOR TEMPORARY DATA (IF DBA PRIVILEGES AVAILABLE)
-- ============================================================================
-- NOTE: Temporary tablespace creation requires SYSDBA privileges
-- Uncomment lines below if you have DBA privileges:
/*
CREATE TEMPORARY TABLESPACE TS_ECOMMERCE_TEMP
  TEMPFILE 'ecommerce_temp.dbf'
  SIZE 50M
  AUTOEXTEND ON
  NEXT 5M
  MAXSIZE UNLIMITED;
*/

-- ============================================================================
-- STEP 3: CREATE DATABASE USER (MAIN APPLICATION USER)
-- ============================================================================
-- Creates the main user account that will own all schema objects
-- PASSWORD SHOULD BE CHANGED AFTER CREATION FOR SECURITY
-- Uses default USERS tablespace (available in all Oracle installations)
CREATE USER admin_ecommerce
  IDENTIFIED BY admin_ecommerce
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP
  QUOTA 100M ON USERS;

-- ============================================================================
-- STEP 4: GRANT SYSTEM PRIVILEGES TO USER
-- ============================================================================
-- Core privileges needed for object creation and DML operations
GRANT CREATE SESSION TO admin_ecommerce;
GRANT CREATE TABLE TO admin_ecommerce;
GRANT CREATE SEQUENCE TO admin_ecommerce;
GRANT CREATE VIEW TO admin_ecommerce;
GRANT CREATE PROCEDURE TO admin_ecommerce;
GRANT CREATE TRIGGER TO admin_ecommerce;
GRANT CREATE PACKAGE TO admin_ecommerce;
GRANT CREATE FUNCTION TO admin_ecommerce;

-- ============================================================================
-- STEP 5: GRANT OBJECT PRIVILEGES
-- ============================================================================
-- Allows user to perform DML operations on their objects
GRANT CREATE ANY TABLE TO admin_ecommerce;
GRANT ALTER ANY TABLE TO admin_ecommerce;
GRANT DROP ANY TABLE TO admin_ecommerce;
GRANT SELECT ANY TABLE TO admin_ecommerce;
GRANT INSERT ANY TABLE TO admin_ecommerce;
GRANT UPDATE ANY TABLE TO admin_ecommerce;
GRANT DELETE ANY TABLE TO admin_ecommerce;

-- ============================================================================
-- CONNECTION INSTRUCTIONS
-- ============================================================================
/*
SQLPLUS CONNECTION COMMAND:
  sqlplus admin_ecommerce/admin_ecommerce@ORCL

ENVIRONMENT VARIABLES TO SET (Windows):
  set ORACLE_HOME=C:\oracle\product\19c
  set ORACLE_SID=ORCL
  set TNS_ADMIN=%ORACLE_HOME%\network\admin

VERIFY CONNECTION:
  sqlplus admin_ecommerce/admin_ecommerce @00_setup.sql

Run Setup Scripts in Order:
  1. @00_setup.sql      (Connection setup - THIS FILE)
  2. @01_tables.sql     (Create all tables)
  3. @02_sequences.sql  (Create sequences for IDs)
  4. @03_views.sql      (Create views)
  5. @04_indexes.sql    (Create indexes for performance)
  6. Additional scripts as needed

TABLESPACE INFORMATION:
  - Default tablespace: USERS (100MB quota)
  - Temporary tablespace: TEMP
  - Note: Custom tablespaces TS_ECOMMERCE and TS_ECOMMERCE_TEMP 
    require DBA privileges to create
  - To use custom tablespaces, run as: sqlplus / as sysdba @00_setup.sql

SECURITY NOTES:
  - IMPORTANT: Change password after first login
  - Do not use 'admin_ecommerce' as permanent password
  - Implement role-based access control for different users
  - Use views to control data access
  - Audit sensitive operations
*/

-- ============================================================================
-- VERIFY SETUP
-- ============================================================================
-- Display current user and tablespace information
COLUMN username FORMAT A20;
COLUMN tablespace_name FORMAT A20;
COLUMN status FORMAT A10;

SELECT username, account_status 
  FROM dba_users 
 WHERE username = 'ADMIN_ECOMMERCE';

SELECT tablespace_name, status, extent_management, allocation_type 
  FROM dba_tablespaces 
 WHERE tablespace_name IN ('USERS', 'TEMP');

PROMPT
PROMPT ============================================
PROMPT Setup Complete!
PROMPT User 'admin_ecommerce' created successfully
PROMPT ============================================
PROMPT

COMMIT;
