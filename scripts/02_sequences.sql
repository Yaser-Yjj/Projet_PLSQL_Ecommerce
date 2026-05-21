-- ============================================================================
-- PROJET E-COMMERCE ORACLE - SÉQUENCES
-- Création des séquences pour l'auto-génération des identifiants
-- ============================================================================

-- 1. SÉQUENCE POUR LA TABLE ROOLES
CREATE SEQUENCE seq_roles
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- 2. SÉQUENCE POUR LA TABLE CLIENTS
CREATE SEQUENCE seq_clients
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- 3. SÉQUENCE POUR LA TABLE CATEGORIES
CREATE SEQUENCE seq_categories
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- 4. SÉQUENCE POUR LA TABLE PRODUITS
CREATE SEQUENCE seq_produits
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- 5. SÉQUENCE POUR LA TABLE STATUTS
CREATE SEQUENCE seq_statuts
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- 6. SÉQUENCE POUR LA TABLE COMMANDES
CREATE SEQUENCE seq_commandes
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- 7. SÉQUENCE POUR LA TABLE LIGNES_COMMANDE
CREATE SEQUENCE seq_lignes_commande
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- 8. SÉQUENCE POUR LA TABLE ERROR_LOG
CREATE SEQUENCE seq_error_log
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- 9. SÉQUENCE POUR LA TABLE AUDIT_LOG
CREATE SEQUENCE seq_audit_log
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- ============================================================================
-- VÉRIFICATION DES SÉQUENCES CRÉÉES
-- ============================================================================
PROMPT ========================================
PROMPT Toutes les sequences ont ete creees avec succes
PROMPT ========================================
PROMPT Sequences creees:
PROMPT - seq_roles
PROMPT - seq_clients
PROMPT - seq_categories
PROMPT - seq_produits
PROMPT - seq_statuts
PROMPT - seq_commandes
PROMPT - seq_lignes_commande
PROMPT - seq_error_log
PROMPT - seq_audit_log
PROMPT ========================================