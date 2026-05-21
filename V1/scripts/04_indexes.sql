/*================================================================================
  FILE: 04_indexes.sql
  PURPOSE: Create indexes for query optimization and performance tuning
  - B-TREE Indexes: Standard index on high-cardinality columns
  - BITMAP Indexes: Optimized for low-cardinality columns (Status values)
  - Functional Indexes: Index on expressions (UPPER(column))
  - Statistics gathering with DBMS_STATS
================================================================================*/

-- ============================================================================
-- B-TREE INDEXES (Standard Indexes on High-Cardinality Columns)
-- Purpose: Fast lookups on columns with many unique values
-- ============================================================================

-- B-TREE Index on email (high cardinality, frequently searched)
CREATE INDEX IDX_CLIENTS_EMAIL_BTREE ON CLIENTS(EMAIL)
TABLESPACE TS_ECOMMERCE;

-- B-TREE Index on order dates (time-range queries)
CREATE INDEX IDX_COMMANDES_DATE_COMMANDE ON COMMANDES(DATE_COMMANDE DESC)
TABLESPACE TS_ECOMMERCE;

-- B-TREE Index on product names (text search)
CREATE INDEX IDX_PRODUITS_NOM_BTREE ON PRODUITS(NOM_PRODUIT)
TABLESPACE TS_ECOMMERCE;

-- B-TREE Index on sensor measurement values
CREATE INDEX IDX_MESURES_VALEUR ON MESURES(VALEUR)
TABLESPACE TS_ECOMMERCE;

-- B-TREE Composite Index (multiple columns)
CREATE INDEX IDX_LIGNES_COMMANDE_COMPOSITE 
  ON LIGNES_COMMANDE(ID_COMMANDE, ID_PRODUIT)
TABLESPACE TS_ECOMMERCE;

-- ============================================================================
-- BITMAP INDEXES (Optimized for Low-Cardinality Columns)
-- Purpose: Efficient for columns with few distinct values (Status, Y/N flags)
-- Ideal for: STATUT, ACTIF, ACTIVE columns with minimal distinct values
-- ============================================================================

-- BITMAP Index on Client Status (ACTIF, INACTIF, SUSPENDU)
CREATE BITMAP INDEX IDX_CLIENTS_STATUT_BITMAP ON CLIENTS(STATUT)
TABLESPACE TS_ECOMMERCE;

-- BITMAP Index on Product Active Flag (Y/N)
CREATE BITMAP INDEX IDX_PRODUITS_ACTIF_BITMAP ON PRODUITS(ACTIF)
TABLESPACE TS_ECOMMERCE;

-- BITMAP Index on Alert Active Flag (Y/N)
CREATE BITMAP INDEX IDX_ALERTES_ACTIVE_BITMAP ON ALERTES(ACTIVE)
TABLESPACE TS_ECOMMERCE;

-- BITMAP Index on Measurement Status (NORMAL, ALERTE, CRITIQUE)
CREATE BITMAP INDEX IDX_MESURES_STATUT_BITMAP ON MESURES(STATUT)
TABLESPACE TS_ECOMMERCE;

-- BITMAP Index on Admin Status
CREATE BITMAP INDEX IDX_ADMINS_STATUT_BITMAP ON ADMINS(STATUT)
TABLESPACE TS_ECOMMERCE;

-- ============================================================================
-- FUNCTIONAL INDEXES (Indexes on Expressions)
-- Purpose: Index computed values for case-insensitive searches and functions
-- ============================================================================

-- Functional Index on UPPER(NOM_PRODUIT) for case-insensitive product searches
CREATE INDEX IDX_PRODUITS_NOM_UPPER 
  ON PRODUITS(UPPER(NOM_PRODUIT))
TABLESPACE TS_ECOMMERCE;

-- Functional Index on UPPER(EMAIL) for case-insensitive email lookups
CREATE INDEX IDX_CLIENTS_EMAIL_UPPER 
  ON CLIENTS(UPPER(EMAIL))
TABLESPACE TS_ECOMMERCE;

-- Functional Index on UPPER(NOM) for name searches (case-insensitive)
CREATE INDEX IDX_CLIENTS_NOM_UPPER 
  ON CLIENTS(UPPER(NOM))
TABLESPACE TS_ECOMMERCE;

-- ============================================================================
-- GATHER TABLE AND INDEX STATISTICS WITH DBMS_STATS
-- Purpose: Update optimizer statistics for query plan generation
-- Impact: Improves query execution performance significantly
-- ============================================================================

PROMPT
PROMPT ============================================
PROMPT Gathering statistics for all tables...
PROMPT ============================================
PROMPT

-- Gather statistics on CLIENTS table
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname   => USER,
    tabname   => 'CLIENTS',
    cascade   => TRUE,  -- Gather stats on indexes too
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO'
  );
  DBMS_OUTPUT.PUT_LINE('[✓] Statistics gathered for CLIENTS table');
END;
/

-- Gather statistics on PRODUITS table
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname   => USER,
    tabname   => 'PRODUITS',
    cascade   => TRUE,
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO'
  );
  DBMS_OUTPUT.PUT_LINE('[✓] Statistics gathered for PRODUITS table');
END;
/

-- Gather statistics on COMMANDES table
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname   => USER,
    tabname   => 'COMMANDES',
    cascade   => TRUE,
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO'
  );
  DBMS_OUTPUT.PUT_LINE('[✓] Statistics gathered for COMMANDES table');
END;
/

-- Gather statistics on LIGNES_COMMANDE table
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname   => USER,
    tabname   => 'LIGNES_COMMANDE',
    cascade   => TRUE,
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO'
  );
  DBMS_OUTPUT.PUT_LINE('[✓] Statistics gathered for LIGNES_COMMANDE table');
END;
/

-- Gather statistics on MESURES table (high volume)
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname   => USER,
    tabname   => 'MESURES',
    cascade   => TRUE,
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO'
  );
  DBMS_OUTPUT.PUT_LINE('[✓] Statistics gathered for MESURES table');
END;
/

-- Gather statistics on CAPTEURS table
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname   => USER,
    tabname   => 'CAPTEURS',
    cascade   => TRUE,
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO'
  );
  DBMS_OUTPUT.PUT_LINE('[✓] Statistics gathered for CAPTEURS table');
END;
/

-- Gather statistics on ALERTES table
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname   => USER,
    tabname   => 'ALERTES',
    cascade   => TRUE,
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO'
  );
  DBMS_OUTPUT.PUT_LINE('[✓] Statistics gathered for ALERTES table');
END;
/

-- Gather statistics on all other tables
BEGIN
  DBMS_STATS.GATHER_SCHEMA_STATS(
    ownname   => USER,
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO',
    cascade   => TRUE
  );
  DBMS_OUTPUT.PUT_LINE('[✓] Statistics gathered for entire schema');
END;
/

-- ============================================================================
-- VERIFY INDEXES CREATION
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT All indexes created successfully!
PROMPT ============================================
PROMPT

COLUMN index_name FORMAT A40;
COLUMN index_type FORMAT A20;
COLUMN table_name FORMAT A20;
COLUMN uniqueness FORMAT A10;

SELECT index_name, 
       index_type, 
       table_name, 
       uniqueness
  FROM user_indexes
 WHERE table_name IN ('CLIENTS', 'PRODUITS', 'COMMANDES', 'LIGNES_COMMANDE', 
                     'MESURES', 'CAPTEURS', 'ALERTES')
 ORDER BY table_name, index_name;

-- ============================================================================
-- DISPLAY INDEX STATISTICS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Index Statistics (from USER_IND_STATISTICS):
PROMPT ============================================
PROMPT

COLUMN ind_name FORMAT A40;
COLUMN blevel FORMAT 99;
COLUMN leaf_blocks FORMAT 9999;
COLUMN distinct_keys FORMAT 99999;
COLUMN clust_factor FORMAT 99999;

SELECT index_name AS ind_name,
       blevel,
       leaf_blocks,
       distinct_keys,
       CASE WHEN clust_factor = 0 THEN 'PERFECT' 
            ELSE TO_CHAR(ROUND(clust_factor * 100 / num_rows, 2)) || '%' 
       END AS clustering_factor
  FROM user_ind_statistics
 WHERE index_name LIKE 'IDX_%'
 ORDER BY index_name;

-- ============================================================================
-- DISPLAY TABLE STATISTICS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Table Statistics:
PROMPT ============================================
PROMPT

COLUMN tab_name FORMAT A25;
COLUMN num_rows FORMAT 9999999;
COLUMN avg_row_len FORMAT 99999;
COLUMN blocks FORMAT 9999;

SELECT table_name AS tab_name,
       num_rows,
       avg_row_len,
       blocks
  FROM user_tables
 WHERE table_name IN ('CLIENTS', 'PRODUITS', 'COMMANDES', 'LIGNES_COMMANDE',
                     'MESURES', 'CAPTEURS', 'ALERTES')
 ORDER BY table_name;

-- ============================================================================
-- DISPLAY COLUMN STATISTICS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Column Statistics Sample (PRODUITS table):
PROMPT ============================================
PROMPT

COLUMN col_name FORMAT A20;
COLUMN num_distinct FORMAT 99999;
COLUMN low_value FORMAT A15;
COLUMN high_value FORMAT A15;
COLUMN density FORMAT 0.000000;

SELECT column_name AS col_name,
       num_distinct,
       low_value,
       high_value,
       density
  FROM user_col_statistics
 WHERE table_name = 'PRODUITS'
 ORDER BY column_name;

COMMIT;

-- ============================================================================
-- INDEX USAGE MONITORING (Enable for query performance tracking)
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Enabling index usage monitoring...
PROMPT ============================================
PROMPT

ALTER SESSION SET STATISTICS_LEVEL = 3;

PROMPT
PROMPT To view index usage later, query:
PROMPT SELECT * FROM V$OBJECT_USAGE WHERE BITAND(flags, 1) = 1;
PROMPT

COMMIT;
