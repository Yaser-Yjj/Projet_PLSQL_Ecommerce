/*================================================================================
  FILE: 02_sequences.sql
  PURPOSE: Create sequences for all auto-incrementing ID columns
  - One sequence per numeric ID column
  - All start at 1 with INCREMENT BY 1 and NOCACHE
  - Used for PRIMARY KEY generation in INSERT operations
================================================================================*/

-- ============================================================================
-- SEQUENCE: SEQ_ROLES - Generate ID_ROLE values
-- ============================================================================
CREATE SEQUENCE SEQ_ROLES
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_CLIENTS - Generate ID_CLIENT values
-- ============================================================================
CREATE SEQUENCE SEQ_CLIENTS
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_ADMINS - Generate ID_ADMIN values
-- ============================================================================
CREATE SEQUENCE SEQ_ADMINS
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_HISTORIQUE_CONNEXIONS - Generate ID_HISTORIQUE values
-- ============================================================================
CREATE SEQUENCE SEQ_HISTORIQUE_CONNEXIONS
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_CATEGORIES - Generate ID_CATEGORIE values
-- ============================================================================
CREATE SEQUENCE SEQ_CATEGORIES
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_PRODUITS - Generate ID_PRODUIT values
-- ============================================================================
CREATE SEQUENCE SEQ_PRODUITS
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_CAPTEURS - Generate ID_CAPTEUR values
-- ============================================================================
CREATE SEQUENCE SEQ_CAPTEURS
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_MESURES - Generate ID_MESURE values (high volume)
-- ============================================================================
-- Note: Using NUMBER(15) for ID_MESURE to handle high volume of measurements
CREATE SEQUENCE SEQ_MESURES
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_ALERTES - Generate ID_ALERTE values
-- ============================================================================
CREATE SEQUENCE SEQ_ALERTES
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_STATUTS - Generate ID_STATUT values
-- ============================================================================
CREATE SEQUENCE SEQ_STATUTS
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_COMMANDES - Generate ID_COMMANDE values
-- ============================================================================
CREATE SEQUENCE SEQ_COMMANDES
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- SEQUENCE: SEQ_LIGNES_COMMANDE - Generate ID_LIGNE values
-- ============================================================================
CREATE SEQUENCE SEQ_LIGNES_COMMANDE
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOMAXVALUE;

-- ============================================================================
-- USAGE EXAMPLES
-- ============================================================================
/*
USING SEQUENCES IN INSERT STATEMENTS:

1. Insert into ROLES:
   INSERT INTO ROLES (ID_ROLE, NOM_ROLE, DESCRIPTION)
   VALUES (SEQ_ROLES.NEXTVAL, 'ADMIN', 'Administrator role with full access');

2. Insert into CLIENTS:
   INSERT INTO CLIENTS (ID_CLIENT, NOM, PRENOM, EMAIL, STATUT)
   VALUES (SEQ_CLIENTS.NEXTVAL, 'Dupont', 'Jean', 'jean.dupont@example.com', 'ACTIF');

3. Insert into COMMANDES:
   INSERT INTO COMMANDES (ID_COMMANDE, ID_CLIENT, ID_STATUT, MONTANT_TOTAL)
   VALUES (SEQ_COMMANDES.NEXTVAL, 1, 1, 1500.00);

4. Get the current sequence value (for reference):
   SELECT SEQ_ROLES.CURRVAL FROM DUAL;

5. View all sequences:
   SELECT sequence_name, min_value, max_value, increment_by, last_number
     FROM user_sequences
    ORDER BY sequence_name;
*/

-- ============================================================================
-- VERIFY SEQUENCE CREATION
-- ============================================================================
COLUMN sequence_name FORMAT A30;
COLUMN last_number FORMAT 9999999999;
COLUMN increment_by FORMAT 999;

PROMPT
PROMPT ============================================
PROMPT All sequences created successfully!
PROMPT ============================================
PROMPT

SELECT sequence_name, 
       last_number, 
       increment_by, 
       cache_size,
       CASE WHEN cache_size = 0 THEN 'NOCACHE' ELSE 'CACHE ' || cache_size END AS cache_option
  FROM user_sequences
 ORDER BY sequence_name;

PROMPT
PROMPT Next Values Available:
PROMPT
SELECT 'SEQ_ROLES next value: ' || SEQ_ROLES.NEXTVAL FROM DUAL;

-- Reset sequences back to 1 for first insert
-- Note: This is just for demonstration. Uncomment if needed after first NEXTVAL call
-- DROP SEQUENCE SEQ_ROLES; CREATE SEQUENCE SEQ_ROLES START WITH 1 INCREMENT BY 1 NOCACHE NOMAXVALUE;

COMMIT;
