-- ============================================================================
-- PROJET E-COMMERCE ORACLE - SETUP
-- Création du tablespace et de l'utilisateur administrateur
-- ============================================================================

-- 1. Créer le tablespace pour la base de données e-commerce
CREATE TABLESPACE tbs_ecommerce
  DATAFILE 'tbs_ecommerce.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE UNLIMITED
  LOGGING;

-- 2. Créer l'utilisateur administrateur
CREATE USER admin_ecommerce IDENTIFIED BY admin_ecommerce
  DEFAULT TABLESPACE tbs_ecommerce
  QUOTA UNLIMITED ON tbs_ecommerce;

-- 3. Attribuer les privilèges système nécessaires
GRANT CREATE SESSION TO admin_ecommerce;
GRANT CREATE TABLE TO admin_ecommerce;
GRANT CREATE VIEW TO admin_ecommerce;
GRANT CREATE SEQUENCE TO admin_ecommerce;
GRANT CREATE PROCEDURE TO admin_ecommerce;
GRANT CREATE TRIGGER TO admin_ecommerce;
GRANT CREATE PACKAGE TO admin_ecommerce;
GRANT CREATE SYNONYM TO admin_ecommerce;
GRANT UNLIMITED TABLESPACE TO admin_ecommerce;

-- 4. Accorder les privilèges d'audit et de base de données
GRANT AUDIT SYSTEM TO admin_ecommerce;
GRANT EXECUTE ON DBMS_XPLAN TO admin_ecommerce;

-- Message de confirmation
PROMPT ========================================
PROMPT Tablespace et utilisateur créés avec succès
PROMPT Utilisateur: admin_ecommerce
PROMPT Tablespace: tbs_ecommerce
PROMPT ========================================