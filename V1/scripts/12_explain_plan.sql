/*================================================================================
  FILE: 12_explain_plan.sql
  PURPOSE: Analyze query execution plans using EXPLAIN PLAN and DBMS_XPLAN
  - Display execution plan for complex query BEFORE index optimization
  - Display execution plan AFTER index creation
  - Compare statistics and cost differences
  - Demonstrate impact of indexes on query performance
================================================================================*/

-- ============================================================================
-- SETUP: Create test query that will benefit from indexes
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Query Performance Analysis with EXPLAIN PLAN
PROMPT ============================================
PROMPT

-- Create a plan table for EXPLAIN PLAN output
BEGIN
  EXECUTE IMMEDIATE 'CREATE TABLE PLAN_TABLE (
    STATEMENT_ID        VARCHAR2(30),
    PLAN_ID             NUMBER,
    TIMESTAMP           DATE,
    REMARKS             VARCHAR2(4000),
    OPERATION           VARCHAR2(30),
    OPTIONS             VARCHAR2(255),
    OBJECT_NODE         VARCHAR2(128),
    OBJECT_OWNER        VARCHAR2(30),
    OBJECT_NAME         VARCHAR2(30),
    OBJECT_ALIAS        VARCHAR2(65),
    OBJECT_INSTANCE     NUMBER(38),
    OBJECT_TYPE         VARCHAR2(30),
    OPTIMIZER           VARCHAR2(255),
    SEARCH_COLUMNS      NUMBER,
    ID                  NUMBER(38),
    PARENT_ID           NUMBER(38),
    POSITION            NUMBER(38),
    COST                NUMBER(38),
    CARDINALITY         NUMBER(38),
    BYTES               NUMBER(38),
    OTHER_TAG           VARCHAR2(255),
    PARTITION_START     VARCHAR2(255),
    PARTITION_STOP      VARCHAR2(255),
    PARTITION_ID        NUMBER(38),
    OTHER               CLOB,
    DISTRIBUTION        VARCHAR2(30),
    CPU_COST            NUMBER(38),
    IO_COST             NUMBER(38),
    TEMP_SPACE          NUMBER(38),
    ACCESS_PREDICATES   VARCHAR2(4000),
    FILTER_PREDICATES   VARCHAR2(4000),
    PROJECTION          VARCHAR2(4000),
    TIME                NUMBER(38),
    QBLOCK_NAME         VARCHAR2(30),
    OTHER_XML           CLOB
  )';
  DBMS_OUTPUT.PUT_LINE('[✓] PLAN_TABLE created for EXPLAIN PLAN analysis');
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = -955 THEN
      DBMS_OUTPUT.PUT_LINE('[⚠] PLAN_TABLE already exists');
    ELSE
      RAISE;
    END IF;
END;
/

-- ============================================================================
-- TEST QUERY 1: Complex JOIN with multiple conditions
-- This query will benefit from proper indexing
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT TEST QUERY 1: Order Details with Client and Status
PROMPT ============================================
PROMPT
PROMPT Query: JOIN between COMMANDES, CLIENTS, LIGNES_COMMANDE, 
PROMPT         PRODUITS with multiple filter conditions
PROMPT

DECLARE
  v_query VARCHAR2(2000);
BEGIN
  v_query := 'SELECT 
              C.ID_COMMANDE,
              CL.NOM,
              CL.EMAIL,
              C.MONTANT_TOTAL,
              S.NOM_STATUT,
              P.NOM_PRODUIT,
              LC.QUANTITE,
              LC.PRIX_UNITAIRE,
              (LC.QUANTITE * LC.PRIX_UNITAIRE) AS MONTANT_LIGNE
            FROM COMMANDES C
            JOIN CLIENTS CL ON C.ID_CLIENT = CL.ID_CLIENT
            JOIN LIGNES_COMMANDE LC ON C.ID_COMMANDE = LC.ID_COMMANDE
            JOIN PRODUITS P ON LC.ID_PRODUIT = P.ID_PRODUIT
            JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
            WHERE C.DATE_COMMANDE >= TRUNC(SYSDATE) - 30
              AND C.MONTANT_TOTAL > 100
              AND S.NOM_STATUT IN (''DELIVERED'', ''SHIPPED'')
              AND CL.STATUT = ''ACTIF''
              AND P.ACTIF = ''Y''
            ORDER BY C.DATE_COMMANDE DESC';
              
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('SQL: ' || SUBSTR(v_query, 1, 100) || '...');
END;
/

-- ============================================================================
-- EXPLAIN PLAN ANALYSIS 1: BEFORE Optimization
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT EXPLAIN PLAN - BEFORE Index Optimization
PROMPT ============================================
PROMPT

EXPLAIN PLAN 
  SET STATEMENT_ID = 'Q1_BEFORE_INDEX'
  INTO PLAN_TABLE
FOR
SELECT 
  C.ID_COMMANDE,
  CL.NOM,
  CL.EMAIL,
  C.MONTANT_TOTAL,
  S.NOM_STATUT,
  P.NOM_PRODUIT,
  LC.QUANTITE,
  LC.PRIX_UNITAIRE,
  (LC.QUANTITE * LC.PRIX_UNITAIRE) AS MONTANT_LIGNE
FROM COMMANDES C
JOIN CLIENTS CL ON C.ID_CLIENT = CL.ID_CLIENT
JOIN LIGNES_COMMANDE LC ON C.ID_COMMANDE = LC.ID_COMMANDE
JOIN PRODUITS P ON LC.ID_PRODUIT = P.ID_PRODUIT
JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
WHERE C.DATE_COMMANDE >= TRUNC(SYSDATE) - 30
  AND C.MONTANT_TOTAL > 100
  AND S.NOM_STATUT IN ('DELIVERED', 'SHIPPED')
  AND CL.STATUT = 'ACTIF'
  AND P.ACTIF = 'Y'
ORDER BY C.DATE_COMMANDE DESC;

PROMPT
PROMPT Execution Plan (BEFORE Index Optimization):
PROMPT

-- Display plan using DBMS_XPLAN
SET LINESIZE 200
SET PAGESIZE 100

SELECT PLAN_TABLE_OUTPUT
  FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'Q1_BEFORE_INDEX', 'ALL'))
 ORDER BY ID;

-- ============================================================================
-- Display Plan Statistics Before
-- ============================================================================
PROMPT
PROMPT Detailed Plan Statistics (BEFORE):
PROMPT

SELECT 
  ID,
  OPERATION,
  OPTIONS,
  OBJECT_NAME,
  COST,
  CARDINALITY,
  BYTES
FROM PLAN_TABLE
WHERE STATEMENT_ID = 'Q1_BEFORE_INDEX'
ORDER BY ID;

-- ============================================================================
-- TEST QUERY 2: Product Search by Name (Case-Insensitive)
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT TEST QUERY 2: Product Search (Case-Insensitive)
PROMPT ============================================
PROMPT
PROMPT This query will demonstrate benefit of FUNCTIONAL INDEX on UPPER(NOM_PRODUIT)
PROMPT

EXPLAIN PLAN 
  SET STATEMENT_ID = 'Q2_BEFORE_FUNC_INDEX'
  INTO PLAN_TABLE
FOR
SELECT 
  ID_PRODUIT,
  NOM_PRODUIT,
  PRIX,
  STOCK
FROM PRODUITS
WHERE UPPER(NOM_PRODUIT) LIKE '%SENSOR%'
  AND ACTIF = 'Y'
  AND STOCK > 0
ORDER BY PRIX DESC;

PROMPT
PROMPT Execution Plan (BEFORE Functional Index):
PROMPT

SELECT PLAN_TABLE_OUTPUT
  FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'Q2_BEFORE_FUNC_INDEX', 'ALL'))
 ORDER BY ID;

-- ============================================================================
-- TEST QUERY 3: Status-Based Filter (Bitmap Index Test)
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT TEST QUERY 3: Status-Based Filter (Bitmap Index)
PROMPT ============================================
PROMPT
PROMPT This query will demonstrate benefit of BITMAP INDEX on low-cardinality columns
PROMPT

EXPLAIN PLAN 
  SET STATEMENT_ID = 'Q3_BEFORE_BITMAP_INDEX'
  INTO PLAN_TABLE
FOR
SELECT 
  COUNT(*) AS active_clients,
  COUNT(DISTINCT ID_CLIENT) AS unique_clients,
  NOM_STATUT
FROM CLIENTS
WHERE STATUT IN ('ACTIF', 'INACTIF')
GROUP BY STATUT
HAVING COUNT(*) > 0;

PROMPT
PROMPT Execution Plan (BEFORE Bitmap Index):
PROMPT

SELECT PLAN_TABLE_OUTPUT
  FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'Q3_BEFORE_BITMAP_INDEX', 'ALL'))
 ORDER BY ID;

-- ============================================================================
-- CLEAR PREVIOUS PLANS AND GATHER NEW STATISTICS
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Re-gathering Statistics for Accurate Comparison
PROMPT ============================================
PROMPT

BEGIN
  -- Re-gather statistics to update cardinality estimates
  DBMS_STATS.GATHER_SCHEMA_STATS(
    ownname   => USER,
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO',
    cascade   => TRUE
  );
  DBMS_OUTPUT.PUT_LINE('[✓] Schema statistics re-gathered');
END;
/

-- ============================================================================
-- EXPLAIN PLAN ANALYSIS 2: AFTER Index Optimization
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT EXPLAIN PLAN - AFTER Index Optimization
PROMPT ============================================
PROMPT

EXPLAIN PLAN 
  SET STATEMENT_ID = 'Q1_AFTER_INDEX'
  INTO PLAN_TABLE
FOR
SELECT 
  C.ID_COMMANDE,
  CL.NOM,
  CL.EMAIL,
  C.MONTANT_TOTAL,
  S.NOM_STATUT,
  P.NOM_PRODUIT,
  LC.QUANTITE,
  LC.PRIX_UNITAIRE,
  (LC.QUANTITE * LC.PRIX_UNITAIRE) AS MONTANT_LIGNE
FROM COMMANDES C
JOIN CLIENTS CL ON C.ID_CLIENT = CL.ID_CLIENT
JOIN LIGNES_COMMANDE LC ON C.ID_COMMANDE = LC.ID_COMMANDE
JOIN PRODUITS P ON LC.ID_PRODUIT = P.ID_PRODUIT
JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
WHERE C.DATE_COMMANDE >= TRUNC(SYSDATE) - 30
  AND C.MONTANT_TOTAL > 100
  AND S.NOM_STATUT IN ('DELIVERED', 'SHIPPED')
  AND CL.STATUT = 'ACTIF'
  AND P.ACTIF = 'Y'
ORDER BY C.DATE_COMMANDE DESC;

PROMPT
PROMPT Execution Plan (AFTER Index Optimization):
PROMPT

SELECT PLAN_TABLE_OUTPUT
  FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'Q1_AFTER_INDEX', 'ALL'))
 ORDER BY ID;

-- ============================================================================
-- Display Plan Statistics After
-- ============================================================================
PROMPT
PROMPT Detailed Plan Statistics (AFTER):
PROMPT

SELECT 
  ID,
  OPERATION,
  OPTIONS,
  OBJECT_NAME,
  COST,
  CARDINALITY,
  BYTES
FROM PLAN_TABLE
WHERE STATEMENT_ID = 'Q1_AFTER_INDEX'
ORDER BY ID;

-- ============================================================================
-- COMPARISON: Cost Analysis BEFORE vs AFTER
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Cost Comparison: BEFORE vs AFTER Indexing
PROMPT ============================================
PROMPT

DECLARE
  v_cost_before NUMBER;
  v_cost_after NUMBER;
  v_improvement NUMBER;
  v_improvement_pct NUMBER;
BEGIN
  
  SELECT COST INTO v_cost_before
    FROM PLAN_TABLE
   WHERE STATEMENT_ID = 'Q1_BEFORE_INDEX'
     AND PARENT_ID IS NULL;
  
  SELECT COST INTO v_cost_after
    FROM PLAN_TABLE
   WHERE STATEMENT_ID = 'Q1_AFTER_INDEX'
     AND PARENT_ID IS NULL;
  
  v_improvement := v_cost_before - v_cost_after;
  v_improvement_pct := ROUND((v_improvement / v_cost_before) * 100, 2);
  
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('Query Cost Analysis:');
  DBMS_OUTPUT.PUT_LINE('====================');
  DBMS_OUTPUT.PUT_LINE('Cost BEFORE indexing: ' || v_cost_before);
  DBMS_OUTPUT.PUT_LINE('Cost AFTER indexing:  ' || v_cost_after);
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('Improvement:        ' || v_improvement || ' units');
  DBMS_OUTPUT.PUT_LINE('Improvement %:      ' || v_improvement_pct || '%');
  DBMS_OUTPUT.PUT_LINE('');
  
  IF v_improvement > 0 THEN
    DBMS_OUTPUT.PUT_LINE('[✓] Indexing provides POSITIVE impact');
  ELSIF v_improvement < 0 THEN
    DBMS_OUTPUT.PUT_LINE('[⚠] Indexing provides NEGATIVE impact (unused index)');
  ELSE
    DBMS_OUTPUT.PUT_LINE('[⚠] Indexing provides NO significant impact');
  END IF;
  
END;
/

-- ============================================================================
-- FUNCTIONAL INDEX IMPROVEMENT
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Functional Index Impact Analysis
PROMPT ============================================
PROMPT

SELECT PLAN_TABLE_OUTPUT
  FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'Q2_BEFORE_FUNC_INDEX', 'BASIC'))
 ORDER BY ID;

-- ============================================================================
-- BITMAP INDEX IMPROVEMENT
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Bitmap Index Impact Analysis
PROMPT ============================================
PROMPT

SELECT PLAN_TABLE_OUTPUT
  FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'Q3_BEFORE_BITMAP_INDEX', 'BASIC'))
 ORDER BY ID;

-- ============================================================================
-- RECOMMENDATIONS AND BEST PRACTICES
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Query Optimization Recommendations
PROMPT ============================================
PROMPT

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('1. INDEX USAGE ANALYSIS:');
  DBMS_OUTPUT.PUT_LINE('   - B-TREE indexes best for range queries and high-cardinality columns');
  DBMS_OUTPUT.PUT_LINE('   - BITMAP indexes best for low-cardinality columns (Status, Flags)');
  DBMS_OUTPUT.PUT_LINE('   - Functional indexes enable case-insensitive searches');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('2. QUERY PLAN OPTIMIZATION:');
  DBMS_OUTPUT.PUT_LINE('   - Analyze EXPLAIN PLAN output for full table scans');
  DBMS_OUTPUT.PUT_LINE('   - Look for INDEX_RANGE_SCAN instead of TABLE_ACCESS_FULL');
  DBMS_OUTPUT.PUT_LINE('   - Monitor COST and CARDINALITY estimates');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('3. STATISTICS GATHERING:');
  DBMS_OUTPUT.PUT_LINE('   - Run DBMS_STATS after data load or significant changes');
  DBMS_OUTPUT.PUT_LINE('   - Accurate statistics enable better execution plans');
  DBMS_OUTPUT.PUT_LINE('   - Schedule automatic statistics gathering');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('4. MONITORING AND TUNING:');
  DBMS_OUTPUT.PUT_LINE('   - Use EXPLAIN PLAN before and after index creation');
  DBMS_OUTPUT.PUT_LINE('   - Track query performance over time');
  DBMS_OUTPUT.PUT_LINE('   - Remove unused indexes to reduce maintenance overhead');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('5. USEFUL COMMANDS:');
  DBMS_OUTPUT.PUT_LINE('   - Set timing ON to measure query execution time');
  DBMS_OUTPUT.PUT_LINE('   - Use DBMS_XPLAN.DISPLAY for detailed plan analysis');
  DBMS_OUTPUT.PUT_LINE('   - Query DBA_IND_USAGE for index usage statistics');
  DBMS_OUTPUT.PUT_LINE('');
END;
/

-- ============================================================================
-- CLEANUP AND FINAL SUMMARY
-- ============================================================================
PROMPT
PROMPT ============================================
PROMPT Analysis Complete
PROMPT ============================================
PROMPT

BEGIN
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('Plan Table Contents Preserved:');
  DBMS_OUTPUT.PUT_LINE('  - STATEMENT_ID ''Q1_BEFORE_INDEX'' (complex join before indexing)');
  DBMS_OUTPUT.PUT_LINE('  - STATEMENT_ID ''Q1_AFTER_INDEX'' (complex join after indexing)');
  DBMS_OUTPUT.PUT_LINE('  - STATEMENT_ID ''Q2_BEFORE_FUNC_INDEX'' (functional index test)');
  DBMS_OUTPUT.PUT_LINE('  - STATEMENT_ID ''Q3_BEFORE_BITMAP_INDEX'' (bitmap index test)');
  DBMS_OUTPUT.PUT_LINE('');
  DBMS_OUTPUT.PUT_LINE('To view stored plans:');
  DBMS_OUTPUT.PUT_LINE('  SELECT * FROM PLAN_TABLE WHERE STATEMENT_ID = ''Q1_BEFORE_INDEX''');
  DBMS_OUTPUT.PUT_LINE('');
END;
/

COMMIT;
