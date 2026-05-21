-- ============================================================================
-- PROJET E-COMMERCE ORACLE - UTILISATEURS ET RÔLES
-- Création des rôles, utilisateurs et gestion des privilèges
-- ============================================================================

-- ============================================================================
-- 1. CRÉATION DES RÔLES
-- ============================================================================

-- Rôle pour la gestion du stock
CREATE ROLE gestionnaire_stock;

-- Rôle pour l'application cliente
CREATE ROLE client_app;

-- ============================================================================
-- 2. ATTRIBUTION DES PRIVILÈGES AU RÔLE GESTIONNAIRE_STOCK
-- ============================================================================

-- Privilèges sur la table PRODUITS
GRANT SELECT, UPDATE, DELETE ON admin_ecommerce.PRODUITS TO gestionnaire_stock;

-- Privilèges sur la table CATEGORIES
GRANT SELECT ON admin_ecommerce.CATEGORIES TO gestionnaire_stock;

-- Privilèges sur la table STATUTS
GRANT SELECT ON admin_ecommerce.STATUTS TO gestionnaire_stock;

-- Privilèges sur la table AUDIT_LOG (lecture seule pour audit)
GRANT SELECT ON admin_ecommerce.AUDIT_LOG TO gestionnaire_stock;

-- Privilèges sur la table ERROR_LOG (lecture seule)
GRANT SELECT ON admin_ecommerce.ERROR_LOG TO gestionnaire_stock;

-- Privilèges pour exécuter les procédures/packages
GRANT EXECUTE ON admin_ecommerce.pkg_gestion_commandes TO gestionnaire_stock;

-- Accès aux séquences pour numérotation
GRANT SELECT ON admin_ecommerce.seq_produits TO gestionnaire_stock;

-- Privilèges système essentiels
GRANT CREATE SESSION TO gestionnaire_stock;
GRANT CREATE TABLE TO gestionnaire_stock;
GRANT CREATE VIEW TO gestionnaire_stock;

PROMPT Privileges GESTIONNAIRE_STOCK attribues;

-- ============================================================================
-- 3. ATTRIBUTION DES PRIVILÈGES AU RÔLE CLIENT_APP
-- ============================================================================

-- Privilèges sur PRODUITS (lecture seule)
GRANT SELECT ON admin_ecommerce.PRODUITS TO client_app;

-- Privilèges sur CATEGORIES (lecture seule)
GRANT SELECT ON admin_ecommerce.CATEGORIES TO client_app;

-- Privilèges sur CLIENTS (lecture et insertion)
GRANT SELECT, INSERT ON admin_ecommerce.CLIENTS TO client_app;

-- Privilèges sur COMMANDES (lecture et insertion)
GRANT SELECT, INSERT ON admin_ecommerce.COMMANDES TO client_app;

-- Privilèges sur LIGNES_COMMANDE (lecture et insertion)
GRANT SELECT, INSERT ON admin_ecommerce.LIGNES_COMMANDE TO client_app;

-- Privilèges sur les vues
GRANT SELECT ON admin_ecommerce.v_produits_details TO client_app;
GRANT SELECT ON admin_ecommerce.v_statistiques_clients TO client_app;

-- Privilèges pour exécuter le package
GRANT EXECUTE ON admin_ecommerce.pkg_gestion_commandes TO client_app;

-- Accès aux séquences
GRANT SELECT ON admin_ecommerce.seq_clients TO client_app;
GRANT SELECT ON admin_ecommerce.seq_commandes TO client_app;
GRANT SELECT ON admin_ecommerce.seq_lignes_commande TO client_app;

-- Privilèges système essentiels
GRANT CREATE SESSION TO client_app;

PROMPT Privileges CLIENT_APP attribues;

-- ============================================================================
-- 4. CRÉATION DES UTILISATEURS DE TEST
-- ============================================================================

-- Utilisateur gestionnaire de stock
CREATE USER user_gestionnaire IDENTIFIED BY user_gestionnaire
  DEFAULT TABLESPACE tbs_ecommerce
  QUOTA UNLIMITED ON tbs_ecommerce;

-- Assigner le rôle gestionnaire_stock
GRANT gestionnaire_stock TO user_gestionnaire;
GRANT CREATE SESSION TO user_gestionnaire;

-- Utilisateur application client
CREATE USER user_client IDENTIFIED BY user_client
  DEFAULT TABLESPACE tbs_ecommerce
  QUOTA UNLIMITED ON tbs_ecommerce;

-- Assigner le rôle client_app
GRANT client_app TO user_client;
GRANT CREATE SESSION TO user_client;

PROMPT Utilisateurs de test crees;

-- ============================================================================
-- 5. ACTIVATION DE L'AUDIT SYSTÈME
-- ============================================================================

-- Audit sur les modifications de PRODUITS
AUDIT UPDATE, DELETE ON admin_ecommerce.PRODUITS BY ACCESS;
AUDIT INSERT ON admin_ecommerce.PRODUITS BY ACCESS;

-- Audit sur les modifications de COMMANDES
AUDIT UPDATE, DELETE ON admin_ecommerce.COMMANDES BY ACCESS;
AUDIT INSERT ON admin_ecommerce.COMMANDES BY ACCESS;

-- Audit sur les modifications de CLIENTS
AUDIT UPDATE, DELETE ON admin_ecommerce.CLIENTS BY ACCESS;
AUDIT INSERT ON admin_ecommerce.CLIENTS BY ACCESS;

-- Audit sur les modifications de LIGNES_COMMANDE
AUDIT INSERT, DELETE ON admin_ecommerce.LIGNES_COMMANDE BY ACCESS;

-- Audit sur les connexions
AUDIT CREATE SESSION BY ACCESS;

-- Audit sur les modifications de schéma (Création/Suppression de tables)
AUDIT TABLE BY ACCESS;

PROMPT Audit systeme active;

-- ============================================================================
-- 6. RAPPORT DE CONFIGURATION AUDIT
-- ============================================================================
PROMPT
PROMPT ========================================
PROMPT CONFIGURATION TERMINEE
PROMPT ========================================
PROMPT
PROMPT ROOLES CREES:
PROMPT   1. gestionnaire_stock
PROMPT      - SELECT, UPDATE, DELETE sur PRODUITS
PROMPT      - SELECT sur CATEGORIES, STATUTS
PROMPT      - EXECUTE sur pkg_gestion_commandes
PROMPT
PROMPT   2. client_app
PROMPT      - SELECT sur PRODUITS, CATEGORIES
PROMPT      - SELECT, INSERT sur CLIENTS, COMMANDES, LIGNES_COMMANDE
PROMPT      - EXECUTE sur pkg_gestion_commandes
PROMPT
PROMPT UTILISATEURS DE TEST:
PROMPT   1. user_gestionnaire / user_gestionnaire
PROMPT      - Role: gestionnaire_stock
PROMPT
PROMPT   2. user_client / user_client
PROMPT      - Role: client_app
PROMPT
PROMPT AUDIT ACTIVE SUR:
PROMPT   - PRODUITS (INSERT, UPDATE, DELETE)
PROMPT   - COMMANDES (INSERT, UPDATE, DELETE)
PROMPT   - CLIENTS (INSERT, UPDATE, DELETE)
PROMPT   - LIGNES_COMMANDE (INSERT, DELETE)
PROMPT   - Connexions utilisateur
PROMPT
PROMPT VERIFICATION DE L'AUDIT:
PROMPT   SELECT * FROM DBA_AUDIT_TRAIL
PROMPT   WHERE TIMESTAMP >= TRUNC(SYSDATE)
PROMPT   ORDER BY TIMESTAMP DESC;
PROMPT
PROMPT ========================================