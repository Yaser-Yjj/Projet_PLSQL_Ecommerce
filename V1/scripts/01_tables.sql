/*================================================================================
  FILE: 01_tables.sql
  PURPOSE: Create all tables for E-Commerce Industrial IoT Platform
  - User management tables (CLIENTS, ADMINS, ROLES)
  - Authentication tracking
  - Product catalog (PRODUITS, CATEGORIES, CAPTEURS)
  - Sensor measurements and alerts
  - Order management (COMMANDES, LIGNES_COMMANDE, STATUTS)
  - All tables include proper constraints (PK, FK, CHECK, NOT NULL)
================================================================================*/

-- ============================================================================
-- TABLE: ROLES - Role definitions for user access control
-- ============================================================================
CREATE TABLE ROLES (
  ID_ROLE          NUMBER(10) PRIMARY KEY,
  NOM_ROLE         VARCHAR2(50) NOT NULL UNIQUE,
  DESCRIPTION      VARCHAR2(255),
  DATE_CREATION    DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT CHK_NOM_ROLE_NOT_EMPTY CHECK (LENGTH(TRIM(NOM_ROLE)) > 0)
);

COMMENT ON TABLE ROLES IS 'Role definitions for access control';
COMMENT ON COLUMN ROLES.ID_ROLE IS 'Unique role identifier';
COMMENT ON COLUMN ROLES.NOM_ROLE IS 'Role name (e.g., ADMIN, MODERATOR)';
COMMENT ON COLUMN ROLES.DESCRIPTION IS 'Role description and permissions';
COMMENT ON COLUMN ROLES.DATE_CREATION IS 'Role creation timestamp';

-- ============================================================================
-- TABLE: CLIENTS - Customer information
-- ============================================================================
CREATE TABLE CLIENTS (
  ID_CLIENT           NUMBER(10) PRIMARY KEY,
  NOM                 VARCHAR2(50) NOT NULL,
  PRENOM              VARCHAR2(50) NOT NULL,
  EMAIL               VARCHAR2(100) NOT NULL UNIQUE,
  TELEPHONE           VARCHAR2(20),
  ADRESSE             VARCHAR2(200),
  VILLE               VARCHAR2(50),
  CODE_POSTAL         VARCHAR2(10),
  PAYS                VARCHAR2(50) DEFAULT 'France',
  DATE_INSCRIPTION    DATE DEFAULT SYSDATE NOT NULL,
  STATUT              VARCHAR2(20) DEFAULT 'ACTIF' NOT NULL,
  CONSTRAINT CHK_CLIENT_EMAIL CHECK (EMAIL LIKE '%@%'),
  CONSTRAINT CHK_CLIENT_STATUT CHECK (STATUT IN ('ACTIF', 'INACTIF', 'SUSPENDU')),
  CONSTRAINT CHK_NOM_NOT_EMPTY CHECK (LENGTH(TRIM(NOM)) > 0),
  CONSTRAINT CHK_PRENOM_NOT_EMPTY CHECK (LENGTH(TRIM(PRENOM)) > 0)
);

COMMENT ON TABLE CLIENTS IS 'Customer account information';
COMMENT ON COLUMN CLIENTS.ID_CLIENT IS 'Unique customer identifier';
COMMENT ON COLUMN CLIENTS.EMAIL IS 'Customer email (unique)';
COMMENT ON COLUMN CLIENTS.STATUT IS 'Account status: ACTIF, INACTIF, SUSPENDU';

-- ============================================================================
-- TABLE: ADMINS - Administrator users
-- ============================================================================
CREATE TABLE ADMINS (
  ID_ADMIN         NUMBER(10) PRIMARY KEY,
  ID_ROLE          NUMBER(10) NOT NULL,
  NOM              VARCHAR2(50) NOT NULL,
  PRENOM           VARCHAR2(50) NOT NULL,
  EMAIL            VARCHAR2(100) NOT NULL UNIQUE,
  MDP_HACHE        VARCHAR2(255) NOT NULL,
  DATE_CREATION    DATE DEFAULT SYSDATE NOT NULL,
  STATUT           VARCHAR2(20) DEFAULT 'ACTIF' NOT NULL,
  CONSTRAINT FK_ADMIN_ROLE FOREIGN KEY (ID_ROLE) REFERENCES ROLES(ID_ROLE),
  CONSTRAINT CHK_ADMIN_EMAIL CHECK (EMAIL LIKE '%@%'),
  CONSTRAINT CHK_ADMIN_STATUT CHECK (STATUT IN ('ACTIF', 'INACTIF', 'SUSPENDU')),
  CONSTRAINT CHK_ADMIN_NOM_NOT_EMPTY CHECK (LENGTH(TRIM(NOM)) > 0),
  CONSTRAINT CHK_ADMIN_PRENOM_NOT_EMPTY CHECK (LENGTH(TRIM(PRENOM)) > 0)
);

COMMENT ON TABLE ADMINS IS 'Administrator user accounts with role assignments';
COMMENT ON COLUMN ADMINS.ID_ADMIN IS 'Unique admin identifier';
COMMENT ON COLUMN ADMINS.ID_ROLE IS 'Foreign key to ROLES table';
COMMENT ON COLUMN ADMINS.MDP_HACHE IS 'Hashed password (use bcrypt or similar)';
COMMENT ON COLUMN ADMINS.STATUT IS 'Account status: ACTIF, INACTIF, SUSPENDU';

-- ============================================================================
-- TABLE: HISTORIQUE_CONNEXIONS - Admin login audit trail
-- ============================================================================
CREATE TABLE HISTORIQUE_CONNEXIONS (
  ID_HISTORIQUE    NUMBER(10) PRIMARY KEY,
  ID_ADMIN         NUMBER(10) NOT NULL,
  DATE_CONNEXION   DATE DEFAULT SYSDATE NOT NULL,
  IP_ADDRESS       VARCHAR2(45),
  STATUS_CONNEXION VARCHAR2(20) DEFAULT 'SUCCESS' NOT NULL,
  CONSTRAINT FK_HISTORIQUE_ADMIN FOREIGN KEY (ID_ADMIN) REFERENCES ADMINS(ID_ADMIN),
  CONSTRAINT CHK_CONNEXION_STATUS CHECK (STATUS_CONNEXION IN ('SUCCESS', 'FAILED', 'BLOCKED'))
);

COMMENT ON TABLE HISTORIQUE_CONNEXIONS IS 'Audit trail for admin login attempts';
COMMENT ON COLUMN HISTORIQUE_CONNEXIONS.ID_HISTORIQUE IS 'Unique history entry identifier';
COMMENT ON COLUMN HISTORIQUE_CONNEXIONS.STATUS_CONNEXION IS 'Connection attempt result';

-- ============================================================================
-- TABLE: CATEGORIES - Product categories
-- ============================================================================
CREATE TABLE CATEGORIES (
  ID_CATEGORIE        NUMBER(10) PRIMARY KEY,
  NOM_CATEGORIE       VARCHAR2(100) NOT NULL UNIQUE,
  DESCRIPTION         VARCHAR2(500),
  DATE_CREATION       DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT CHK_CATEGORIE_NOM_NOT_EMPTY CHECK (LENGTH(TRIM(NOM_CATEGORIE)) > 0)
);

COMMENT ON TABLE CATEGORIES IS 'Product categories (Sensors, Machines, Accessories, etc.)';
COMMENT ON COLUMN CATEGORIES.ID_CATEGORIE IS 'Unique category identifier';
COMMENT ON COLUMN CATEGORIES.NOM_CATEGORIE IS 'Category name';

-- ============================================================================
-- TABLE: PRODUITS - Main products (sensors and machines)
-- ============================================================================
CREATE TABLE PRODUITS (
  ID_PRODUIT         NUMBER(10) PRIMARY KEY,
  ID_CATEGORIE       NUMBER(10) NOT NULL,
  NOM_PRODUIT        VARCHAR2(150) NOT NULL,
  DESCRIPTION        VARCHAR2(1000),
  PRIX               NUMBER(10,2) NOT NULL,
  STOCK              NUMBER(10) DEFAULT 0 NOT NULL,
  DATE_CREATION      DATE DEFAULT SYSDATE NOT NULL,
  ACTIF              VARCHAR2(1) DEFAULT 'Y' NOT NULL,
  CONSTRAINT FK_PRODUIT_CATEGORIE FOREIGN KEY (ID_CATEGORIE) REFERENCES CATEGORIES(ID_CATEGORIE),
  CONSTRAINT CHK_PRODUIT_NOM_NOT_EMPTY CHECK (LENGTH(TRIM(NOM_PRODUIT)) > 0),
  CONSTRAINT CHK_PRODUIT_PRIX_POSITIVE CHECK (PRIX >= 0),
  CONSTRAINT CHK_PRODUIT_STOCK_POSITIVE CHECK (STOCK >= 0),
  CONSTRAINT CHK_PRODUIT_ACTIF CHECK (ACTIF IN ('Y', 'N'))
);

COMMENT ON TABLE PRODUITS IS 'Product catalog: sensors, machines, and components';
COMMENT ON COLUMN PRODUITS.ID_PRODUIT IS 'Unique product identifier';
COMMENT ON COLUMN PRODUITS.PRIX IS 'Product price in euros';
COMMENT ON COLUMN PRODUITS.STOCK IS 'Available inventory quantity';
COMMENT ON COLUMN PRODUITS.ACTIF IS 'Product availability flag (Y/N)';

-- ============================================================================
-- TABLE: CAPTEURS - Sensor specifications and configurations
-- ============================================================================
CREATE TABLE CAPTEURS (
  ID_CAPTEUR          NUMBER(10) PRIMARY KEY,
  ID_PRODUIT          NUMBER(10) NOT NULL,
  TYPE_CAPTEUR        VARCHAR2(100) NOT NULL,
  UNITE_MESURE        VARCHAR2(20),
  PLAGE_MIN           NUMBER(10,2),
  PLAGE_MAX           NUMBER(10,2),
  PRECISION           NUMBER(5,2),
  DESCRIPTION         VARCHAR2(500),
  DATE_CREATION       DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT FK_CAPTEUR_PRODUIT FOREIGN KEY (ID_PRODUIT) REFERENCES PRODUITS(ID_PRODUIT),
  CONSTRAINT CHK_CAPTEUR_PLAGE CHECK (PLAGE_MIN <= PLAGE_MAX),
  CONSTRAINT CHK_CAPTEUR_TYPE_NOT_EMPTY CHECK (LENGTH(TRIM(TYPE_CAPTEUR)) > 0)
);

COMMENT ON TABLE CAPTEURS IS 'Sensor specifications (temperature, pressure, humidity, etc.)';
COMMENT ON COLUMN CAPTEURS.ID_CAPTEUR IS 'Unique sensor identifier';
COMMENT ON COLUMN CAPTEURS.TYPE_CAPTEUR IS 'Sensor type (TEMPERATURE, PRESSURE, HUMIDITY, etc.)';
COMMENT ON COLUMN CAPTEURS.UNITE_MESURE IS 'Measurement unit (°C, bar, %, ppm, etc.)';
COMMENT ON COLUMN CAPTEURS.PLAGE_MIN IS 'Minimum measurable value';
COMMENT ON COLUMN CAPTEURS.PLAGE_MAX IS 'Maximum measurable value';
COMMENT ON COLUMN CAPTEURS.PRECISION IS 'Sensor precision/accuracy';

-- ============================================================================
-- TABLE: MESURES - Sensor measurements data
-- ============================================================================
CREATE TABLE MESURES (
  ID_MESURE       NUMBER(15) PRIMARY KEY,
  ID_CAPTEUR      NUMBER(10) NOT NULL,
  VALEUR          NUMBER(10,2) NOT NULL,
  DATE_MESURE     DATE DEFAULT SYSDATE NOT NULL,
  STATUT          VARCHAR2(20) DEFAULT 'NORMAL' NOT NULL,
  CONSTRAINT FK_MESURE_CAPTEUR FOREIGN KEY (ID_CAPTEUR) REFERENCES CAPTEURS(ID_CAPTEUR),
  CONSTRAINT CHK_MESURE_STATUT CHECK (STATUT IN ('NORMAL', 'ALERTE', 'CRITIQUE'))
);

COMMENT ON TABLE MESURES IS 'Time-series data from sensor measurements';
COMMENT ON COLUMN MESURES.ID_MESURE IS 'Unique measurement identifier';
COMMENT ON COLUMN MESURES.VALEUR IS 'Measured value';
COMMENT ON COLUMN MESURES.DATE_MESURE IS 'Timestamp of measurement';
COMMENT ON COLUMN MESURES.STATUT IS 'Alert status: NORMAL, ALERTE, CRITIQUE';

-- ============================================================================
-- TABLE: ALERTES - Alert thresholds and configurations
-- ============================================================================
CREATE TABLE ALERTES (
  ID_ALERTE       NUMBER(10) PRIMARY KEY,
  ID_CAPTEUR      NUMBER(10) NOT NULL,
  SEUIL_MIN       NUMBER(10,2),
  SEUIL_MAX       NUMBER(10,2),
  MESSAGE         VARCHAR2(500),
  ACTIVE          VARCHAR2(1) DEFAULT 'Y' NOT NULL,
  DATE_CREATION   DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT FK_ALERTE_CAPTEUR FOREIGN KEY (ID_CAPTEUR) REFERENCES CAPTEURS(ID_CAPTEUR),
  CONSTRAINT CHK_ALERTE_SEUIL CHECK (SEUIL_MIN <= SEUIL_MAX),
  CONSTRAINT CHK_ALERTE_ACTIVE CHECK (ACTIVE IN ('Y', 'N')),
  CONSTRAINT CHK_ALERTE_MESSAGE_NOT_EMPTY CHECK (LENGTH(TRIM(MESSAGE)) > 0)
);

COMMENT ON TABLE ALERTES IS 'Alert threshold configurations for sensor anomalies';
COMMENT ON COLUMN ALERTES.ID_ALERTE IS 'Unique alert configuration identifier';
COMMENT ON COLUMN ALERTES.SEUIL_MIN IS 'Lower threshold value';
COMMENT ON COLUMN ALERTES.SEUIL_MAX IS 'Upper threshold value';
COMMENT ON COLUMN ALERTES.MESSAGE IS 'Alert message text';
COMMENT ON COLUMN ALERTES.ACTIVE IS 'Alert configuration status (Y/N)';

-- ============================================================================
-- TABLE: STATUTS - Order status reference table
-- ============================================================================
CREATE TABLE STATUTS (
  ID_STATUT       NUMBER(10) PRIMARY KEY,
  NOM_STATUT      VARCHAR2(50) NOT NULL UNIQUE,
  DESCRIPTION     VARCHAR2(255),
  DATE_CREATION   DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT CHK_STATUT_NOM_NOT_EMPTY CHECK (LENGTH(TRIM(NOM_STATUT)) > 0)
);

COMMENT ON TABLE STATUTS IS 'Order status reference values';
COMMENT ON COLUMN STATUTS.ID_STATUT IS 'Unique status identifier';
COMMENT ON COLUMN STATUTS.NOM_STATUT IS 'Status name (PENDING, PROCESSING, SHIPPED, DELIVERED, CANCELLED)';

-- ============================================================================
-- TABLE: COMMANDES - Customer orders
-- ============================================================================
CREATE TABLE COMMANDES (
  ID_COMMANDE     NUMBER(10) PRIMARY KEY,
  ID_CLIENT       NUMBER(10) NOT NULL,
  ID_STATUT       NUMBER(10) NOT NULL,
  DATE_COMMANDE   DATE DEFAULT SYSDATE NOT NULL,
  MONTANT_TOTAL   NUMBER(12,2) NOT NULL,
  DATE_LIVRAISON  DATE,
  NOTES           VARCHAR2(500),
  CONSTRAINT FK_COMMANDE_CLIENT FOREIGN KEY (ID_CLIENT) REFERENCES CLIENTS(ID_CLIENT),
  CONSTRAINT FK_COMMANDE_STATUT FOREIGN KEY (ID_STATUT) REFERENCES STATUTS(ID_STATUT),
  CONSTRAINT CHK_COMMANDE_MONTANT CHECK (MONTANT_TOTAL >= 0),
  CONSTRAINT CHK_COMMANDE_DATE_LIVRAISON CHECK (DATE_LIVRAISON IS NULL OR DATE_LIVRAISON >= DATE_COMMANDE)
);

COMMENT ON TABLE COMMANDES IS 'Customer purchase orders';
COMMENT ON COLUMN COMMANDES.ID_COMMANDE IS 'Unique order identifier';
COMMENT ON COLUMN COMMANDES.MONTANT_TOTAL IS 'Total order amount in euros';
COMMENT ON COLUMN COMMANDES.DATE_LIVRAISON IS 'Expected or actual delivery date';

-- ============================================================================
-- TABLE: LIGNES_COMMANDE - Order line items
-- ============================================================================
CREATE TABLE LIGNES_COMMANDE (
  ID_LIGNE        NUMBER(10) PRIMARY KEY,
  ID_COMMANDE     NUMBER(10) NOT NULL,
  ID_PRODUIT      NUMBER(10) NOT NULL,
  QUANTITE        NUMBER(10) NOT NULL,
  PRIX_UNITAIRE   NUMBER(10,2) NOT NULL,
  DATE_AJOUT      DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT FK_LIGNE_COMMANDE FOREIGN KEY (ID_COMMANDE) REFERENCES COMMANDES(ID_COMMANDE),
  CONSTRAINT FK_LIGNE_PRODUIT FOREIGN KEY (ID_PRODUIT) REFERENCES PRODUITS(ID_PRODUIT),
  CONSTRAINT CHK_LIGNE_QUANTITE_POSITIVE CHECK (QUANTITE > 0),
  CONSTRAINT CHK_LIGNE_PRIX_POSITIVE CHECK (PRIX_UNITAIRE >= 0)
);

COMMENT ON TABLE LIGNES_COMMANDE IS 'Individual line items within orders';
COMMENT ON COLUMN LIGNES_COMMANDE.ID_LIGNE IS 'Unique line item identifier';
COMMENT ON COLUMN LIGNES_COMMANDE.QUANTITE IS 'Product quantity ordered';
COMMENT ON COLUMN LIGNES_COMMANDE.PRIX_UNITAIRE IS 'Unit price at time of order';

-- ============================================================================
-- CREATE INDEXES FOR PERFORMANCE OPTIMIZATION
-- ============================================================================

-- Indexes on Foreign Keys for faster joins
CREATE INDEX IDX_ADMINS_ID_ROLE ON ADMINS(ID_ROLE);
CREATE INDEX IDX_HISTORIQUE_ID_ADMIN ON HISTORIQUE_CONNEXIONS(ID_ADMIN);
CREATE INDEX IDX_PRODUITS_ID_CATEGORIE ON PRODUITS(ID_CATEGORIE);
CREATE INDEX IDX_CAPTEURS_ID_PRODUIT ON CAPTEURS(ID_PRODUIT);
CREATE INDEX IDX_MESURES_ID_CAPTEUR ON MESURES(ID_CAPTEUR);
CREATE INDEX IDX_ALERTES_ID_CAPTEUR ON ALERTES(ID_CAPTEUR);
CREATE INDEX IDX_COMMANDES_ID_CLIENT ON COMMANDES(ID_CLIENT);
CREATE INDEX IDX_COMMANDES_ID_STATUT ON COMMANDES(ID_STATUT);
CREATE INDEX IDX_LIGNES_COMMANDE_ID_COMMANDE ON LIGNES_COMMANDE(ID_COMMANDE);
CREATE INDEX IDX_LIGNES_COMMANDE_ID_PRODUIT ON LIGNES_COMMANDE(ID_PRODUIT);

-- Indexes on frequently searched columns
CREATE INDEX IDX_CLIENTS_EMAIL ON CLIENTS(EMAIL);
CREATE INDEX IDX_ADMINS_EMAIL ON ADMINS(EMAIL);
CREATE INDEX IDX_PRODUITS_NOM ON PRODUITS(NOM_PRODUIT);
CREATE INDEX IDX_MESURES_DATE ON MESURES(DATE_MESURE);
CREATE INDEX IDX_HISTORIQUE_DATE ON HISTORIQUE_CONNEXIONS(DATE_CONNEXION);

-- ============================================================================
-- VERIFY TABLE CREATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT All tables created successfully!
PROMPT ============================================
PROMPT

SELECT table_name 
  FROM user_tables 
 ORDER BY table_name;

COMMIT;
