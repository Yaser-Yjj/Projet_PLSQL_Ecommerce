-- ============================================================================
-- PROJET E-COMMERCE ORACLE - CRÉATION DES TABLES
-- Système de gestion d'une boutique en ligne - Domaine: Électronique
-- ============================================================================

-- Connexion en tant qu'admin_ecommerce
-- CONNECT admin_ecommerce/admin_ecommerce;

-- ============================================================================
-- DROP DES TABLES EXISTANTES (si présentes)
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE LIGNES_COMMANDE CASCADE CONSTRAINTS';
  DBMS_OUTPUT.PUT_LINE('✓ LIGNES_COMMANDE supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ LIGNES_COMMANDE: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE COMMANDES CASCADE CONSTRAINTS';
  DBMS_OUTPUT.PUT_LINE('✓ COMMANDES supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ COMMANDES: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE PRODUITS CASCADE CONSTRAINTS';
  DBMS_OUTPUT.PUT_LINE('✓ PRODUITS supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ PRODUITS: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE CLIENTS CASCADE CONSTRAINTS';
  DBMS_OUTPUT.PUT_LINE('✓ CLIENTS supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ CLIENTS: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE CATEGORIES CASCADE CONSTRAINTS';
  DBMS_OUTPUT.PUT_LINE('✓ CATEGORIES supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ CATEGORIES: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE STATUTS CASCADE CONSTRAINTS';
  DBMS_OUTPUT.PUT_LINE('✓ STATUTS supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ STATUTS: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE ROOLES CASCADE CONSTRAINTS';
  DBMS_OUTPUT.PUT_LINE('✓ ROOLES supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ ROOLES: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE ERROR_LOG CASCADE CONSTRAINTS';
  DBMS_OUTPUT.PUT_LINE('✓ ERROR_LOG supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ ERROR_LOG: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE AUDIT_LOG CASCADE CONSTRAINTS';
  DBMS_OUTPUT.PUT_LINE('✓ AUDIT_LOG supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ AUDIT_LOG: ' || SQLERRM);
END;
/

-- ============================================================================
-- 1. TABLE ROOLES - Gestion des rôles utilisateur
-- ============================================================================
CREATE TABLE ROOLES (
  id_role NUMBER PRIMARY KEY,
  nom_role VARCHAR2(50) NOT NULL UNIQUE,
  description VARCHAR2(255),
  date_creation DATE DEFAULT SYSDATE,
  CONSTRAINT chk_nom_role CHECK (TRIM(nom_role) IS NOT NULL)
);

COMMENT ON TABLE ROOLES IS 'Table de gestion des rôles utilisateur (Admin, Client, Gestionnaire)';
COMMENT ON COLUMN ROOLES.id_role IS 'Identifiant unique du rôle';
COMMENT ON COLUMN ROOLES.nom_role IS 'Nom du rôle (Admin, Client, Gestionnaire_Stock)';
COMMENT ON COLUMN ROOLES.description IS 'Description des responsabilités du rôle';

-- ============================================================================
-- 2. TABLE CLIENTS - Gestion des clients
-- ============================================================================
CREATE TABLE CLIENTS (
  id_client NUMBER PRIMARY KEY,
  nom VARCHAR2(100) NOT NULL,
  prenom VARCHAR2(100) NOT NULL,
  email VARCHAR2(100) NOT NULL UNIQUE,
  telephone VARCHAR2(20),
  date_inscription DATE DEFAULT SYSDATE,
  adresse VARCHAR2(255),
  code_postal VARCHAR2(10),
  ville VARCHAR2(100),
  pays VARCHAR2(100) DEFAULT 'Maroc',
  id_role NUMBER NOT NULL,
  actif NUMBER(1) DEFAULT 1,
  CONSTRAINT fk_client_role FOREIGN KEY (id_role) REFERENCES ROOLES(id_role),
  CONSTRAINT chk_email_format CHECK (email LIKE '%@%.%'),
  CONSTRAINT chk_actif CHECK (actif IN (0, 1))
);

COMMENT ON TABLE CLIENTS IS 'Table de gestion des clients de la plateforme e-commerce';
COMMENT ON COLUMN CLIENTS.id_client IS 'Identifiant unique du client';
COMMENT ON COLUMN CLIENTS.email IS 'Email unique du client';
COMMENT ON COLUMN CLIENTS.id_role IS 'Référence au rôle de l''utilisateur';
COMMENT ON COLUMN CLIENTS.actif IS 'Statut du compte (1=actif, 0=inactif)';

-- ============================================================================
-- 3. TABLE CATEGORIES - Catégories de produits électroniques
-- ============================================================================
CREATE TABLE CATEGORIES (
  id_categorie NUMBER PRIMARY KEY,
  nom_categorie VARCHAR2(100) NOT NULL UNIQUE,
  description VARCHAR2(500),
  parent_id NUMBER,
  date_creation DATE DEFAULT SYSDATE,
  CONSTRAINT fk_parent_categorie FOREIGN KEY (parent_id) REFERENCES CATEGORIES(id_categorie),
  CONSTRAINT chk_nom_categorie CHECK (TRIM(nom_categorie) IS NOT NULL)
);

COMMENT ON TABLE CATEGORIES IS 'Table de gestion des catégories de produits (Électronique)';
COMMENT ON COLUMN CATEGORIES.id_categorie IS 'Identifiant unique de la catégorie';
COMMENT ON COLUMN CATEGORIES.nom_categorie IS 'Nom de la catégorie (ex: Téléphones, Ordinateurs)';
COMMENT ON COLUMN CATEGORIES.parent_id IS 'ID de la catégorie parent (pour sous-catégories)';

-- ============================================================================
-- 4. TABLE PRODUITS - Produits électroniques disponibles
-- ============================================================================
CREATE TABLE PRODUITS (
  id_produit NUMBER PRIMARY KEY,
  nom_produit VARCHAR2(200) NOT NULL,
  description VARCHAR2(1000),
  id_categorie NUMBER NOT NULL,
  prix_unitaire NUMBER(10, 2) NOT NULL,
  stock_actuel NUMBER(5) DEFAULT 0,
  stock_minimum NUMBER(5) DEFAULT 10,
  marque VARCHAR2(100),
  reference_fournisseur VARCHAR2(50) UNIQUE,
  date_ajout DATE DEFAULT SYSDATE,
  date_modification DATE DEFAULT SYSDATE,
  actif NUMBER(1) DEFAULT 1,
  CONSTRAINT fk_produit_categorie FOREIGN KEY (id_categorie) REFERENCES CATEGORIES(id_categorie),
  CONSTRAINT chk_prix_produit CHECK (prix_unitaire > 0),
  CONSTRAINT chk_stock_produit CHECK (stock_actuel >= 0),
  CONSTRAINT chk_stock_min CHECK (stock_minimum >= 0),
  CONSTRAINT chk_actif_produit CHECK (actif IN (0, 1))
);

COMMENT ON TABLE PRODUITS IS 'Table de gestion des produits électroniques';
COMMENT ON COLUMN PRODUITS.id_produit IS 'Identifiant unique du produit';
COMMENT ON COLUMN PRODUITS.prix_unitaire IS 'Prix unitaire en dirhams (MAD)';
COMMENT ON COLUMN PRODUITS.stock_actuel IS 'Quantité en stock disponible';
COMMENT ON COLUMN PRODUITS.stock_minimum IS 'Seuil minimum pour réapprovisionnement';

-- ============================================================================
-- 5. TABLE STATUTS - Statuts des commandes
-- ============================================================================
CREATE TABLE STATUTS (
  id_statut NUMBER PRIMARY KEY,
  nom_statut VARCHAR2(50) NOT NULL UNIQUE,
  description VARCHAR2(255),
  CONSTRAINT chk_nom_statut CHECK (TRIM(nom_statut) IS NOT NULL)
);

COMMENT ON TABLE STATUTS IS 'Table de gestion des statuts de commande';
COMMENT ON COLUMN STATUTS.id_statut IS 'Identifiant unique du statut';
COMMENT ON COLUMN STATUTS.nom_statut IS 'Nom du statut (En attente, Confirmée, Expédiée, Livrée, Annulée)';

-- ============================================================================
-- 6. TABLE COMMANDES - Commandes clients
-- ============================================================================
CREATE TABLE COMMANDES (
  id_commande NUMBER PRIMARY KEY,
  id_client NUMBER NOT NULL,
  id_statut NUMBER NOT NULL,
  date_commande DATE DEFAULT SYSDATE,
  date_modification DATE DEFAULT SYSDATE,
  montant_total NUMBER(10, 2) DEFAULT 0,
  montant_tva NUMBER(10, 2) DEFAULT 0,
  frais_livraison NUMBER(10, 2) DEFAULT 0,
  adresse_livraison VARCHAR2(255),
  notes VARCHAR2(500),
  CONSTRAINT fk_commande_client FOREIGN KEY (id_client) REFERENCES CLIENTS(id_client),
  CONSTRAINT fk_commande_statut FOREIGN KEY (id_statut) REFERENCES STATUTS(id_statut),
  CONSTRAINT chk_montant_total CHECK (montant_total >= 0),
  CONSTRAINT chk_montant_tva CHECK (montant_tva >= 0),
  CONSTRAINT chk_frais_livraison CHECK (frais_livraison >= 0)
);

COMMENT ON TABLE COMMANDES IS 'Table de gestion des commandes clients';
COMMENT ON COLUMN COMMANDES.id_commande IS 'Identifiant unique de la commande';
COMMENT ON COLUMN COMMANDES.montant_total IS 'Montant total TTC de la commande';
COMMENT ON COLUMN COMMANDES.montant_tva IS 'Montant de la TVA (20%)';
COMMENT ON COLUMN COMMANDES.frais_livraison IS 'Frais de port appliqués';

-- ============================================================================
-- 7. TABLE LIGNES_COMMANDE - Détails des articles dans chaque commande
-- ============================================================================
CREATE TABLE LIGNES_COMMANDE (
  id_ligne NUMBER PRIMARY KEY,
  id_commande NUMBER NOT NULL,
  id_produit NUMBER NOT NULL,
  quantite NUMBER(5) NOT NULL,
  prix_unitaire_moment NUMBER(10, 2) NOT NULL,
  montant_ligne NUMBER(10, 2) NOT NULL,
  remise_appliquee NUMBER(5, 2) DEFAULT 0,
  CONSTRAINT fk_ligne_commande FOREIGN KEY (id_commande) REFERENCES COMMANDES(id_commande) ON DELETE CASCADE,
  CONSTRAINT fk_ligne_produit FOREIGN KEY (id_produit) REFERENCES PRODUITS(id_produit),
  CONSTRAINT chk_quantite CHECK (quantite > 0),
  CONSTRAINT chk_prix_moment CHECK (prix_unitaire_moment > 0),
  CONSTRAINT chk_montant_ligne CHECK (montant_ligne > 0),
  CONSTRAINT chk_remise CHECK (remise_appliquee >= 0 AND remise_appliquee <= 100)
);

COMMENT ON TABLE LIGNES_COMMANDE IS 'Table de détail des articles dans chaque commande';
COMMENT ON COLUMN LIGNES_COMMANDE.id_ligne IS 'Identifiant unique de la ligne';
COMMENT ON COLUMN LIGNES_COMMANDE.prix_unitaire_moment IS 'Prix du produit au moment de la commande';
COMMENT ON COLUMN LIGNES_COMMANDE.remise_appliquee IS 'Pourcentage de remise appliquée';

-- ============================================================================
-- 8. TABLE ERROR_LOG - Journalisation des erreurs
-- ============================================================================
CREATE TABLE ERROR_LOG (
  id_error NUMBER PRIMARY KEY,
  code_erreur NUMBER,
  message_erreur VARCHAR2(1000),
  contexte VARCHAR2(500),
  nom_procedure VARCHAR2(100),
  date_erreur DATE DEFAULT SYSDATE,
  utilisateur VARCHAR2(100),
  num_ligne NUMBER
);

COMMENT ON TABLE ERROR_LOG IS 'Table de journalisation des erreurs PL/SQL';
COMMENT ON COLUMN ERROR_LOG.id_error IS 'Identifiant unique de l''erreur';
COMMENT ON COLUMN ERROR_LOG.code_erreur IS 'Code d''erreur Oracle';
COMMENT ON COLUMN ERROR_LOG.message_erreur IS 'Message d''erreur détaillé';
COMMENT ON COLUMN ERROR_LOG.contexte IS 'Contexte d''exécution';
COMMENT ON COLUMN ERROR_LOG.nom_procedure IS 'Nom de la procédure en erreur';

-- ============================================================================
-- 9. TABLE AUDIT_LOG - Journalisation des actions de modification
-- ============================================================================
CREATE TABLE AUDIT_LOG (
  id_audit NUMBER PRIMARY KEY,
  nom_table VARCHAR2(50) NOT NULL,
  type_action VARCHAR2(10) NOT NULL,
  id_enregistrement NUMBER,
  ancienne_valeur VARCHAR2(1000),
  nouvelle_valeur VARCHAR2(1000),
  colonne_modifiee VARCHAR2(100),
  utilisateur VARCHAR2(100),
  date_action DATE DEFAULT SYSDATE,
  adresse_ip VARCHAR2(15),
  CONSTRAINT chk_type_action CHECK (type_action IN ('INSERT', 'UPDATE', 'DELETE'))
);

COMMENT ON TABLE AUDIT_LOG IS 'Table d''audit pour tracer toutes les modifications critiques';
COMMENT ON COLUMN AUDIT_LOG.id_audit IS 'Identifiant unique de l''enregistrement d''audit';
COMMENT ON COLUMN AUDIT_LOG.type_action IS 'Type d''action (INSERT, UPDATE, DELETE)';
COMMENT ON COLUMN AUDIT_LOG.ancienne_valeur IS 'Valeur avant modification';
COMMENT ON COLUMN AUDIT_LOG.nouvelle_valeur IS 'Valeur après modification';

-- ============================================================================
-- CRÉATION DES INDICES
-- ============================================================================

BEGIN
  -- Index sur les clés étrangères pour optimiser les jointures
  EXECUTE IMMEDIATE 'CREATE INDEX idx_clients_role ON CLIENTS(id_role)';
  EXECUTE IMMEDIATE 'CREATE INDEX idx_produits_categorie ON PRODUITS(id_categorie)';
  EXECUTE IMMEDIATE 'CREATE INDEX idx_commandes_client ON COMMANDES(id_client)';
  EXECUTE IMMEDIATE 'CREATE INDEX idx_commandes_statut ON COMMANDES(id_statut)';
  EXECUTE IMMEDIATE 'CREATE INDEX idx_lignes_commande ON LIGNES_COMMANDE(id_commande)';
  EXECUTE IMMEDIATE 'CREATE INDEX idx_lignes_produit ON LIGNES_COMMANDE(id_produit)';

  -- Index sur les colonnes de recherche fréquente
  EXECUTE IMMEDIATE 'CREATE INDEX idx_clients_email ON CLIENTS(email)';
  EXECUTE IMMEDIATE 'CREATE INDEX idx_produits_nom ON PRODUITS(nom_produit)';
  EXECUTE IMMEDIATE 'CREATE INDEX idx_produits_marque ON PRODUITS(marque)';
  DBMS_OUTPUT.PUT_LINE('✓ Indices créés');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ Erreur lors de la création des indices: ' || SQLERRM);
END;
/

-- ============================================================================
-- AFFICHAGE DE LA CONFIRMATION
-- ============================================================================
PROMPT ========================================
PROMPT Toutes les tables ont été créées avec succès
PROMPT ========================================
PROMPT Tables créées:
PROMPT - ROOLES
PROMPT - CLIENTS
PROMPT - CATEGORIES
PROMPT - PRODUITS
PROMPT - STATUTS
PROMPT - COMMANDES
PROMPT - LIGNES_COMMANDE
PROMPT - ERROR_LOG
PROMPT - AUDIT_LOG
PROMPT ========================================
