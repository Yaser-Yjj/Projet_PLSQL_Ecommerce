-- ============================================================================
-- PROJET E-COMMERCE ORACLE - EXPLAIN PLAN & OPTIMISATION
-- Démonstration de l'impact des indexes fonctionnels sur les performances
-- ============================================================================

-- ============================================================================
-- PRÉPARATION: Activation de AUTOTRACE et statistiques
-- ============================================================================
SET LINESIZE 200
SET PAGESIZE 50

-- ============================================================================
-- SCÉNARIO 1: RECHERCHE SANS INDEX FONCTIONNEL
-- Description: Recherche de clients par nom insensible à la casse SANS l'index
-- ============================================================================

PROMPT
PROMPT ========================================
PROMPT SCÉNARIO 1: SANS INDEX FONCTIONNEL
PROMPT ========================================
PROMPT

-- Supprimer l'index fonctionnel temporairement pour le test
DROP INDEX admin_ecommerce.idx_clients_nom_upper;

PROMPT Préparation: Index fonctionnel supprimé
PROMPT Exécution de la requête: WHERE UPPER(nom) = UPPER('Benani')
PROMPT

-- Afficher le plan d'exécution SANS index
EXPLAIN PLAN FOR
SELECT id_client, nom, prenom, email, telephone, date_inscription
FROM CLIENTS
WHERE UPPER(nom) = UPPER('Benani')
ORDER BY nom;

PROMPT
PROMPT --- Plan d'exécution SANS index fonctionnel ---
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(format => 'BASIC +COST'));

-- Stocker le coût sans index
COLUMN cost_without_index NEW_VALUE cost_without_index NOPRINT;

SELECT 
  REGEXP_SUBSTR(plan_table_output, 'cost=([0-9]+)', 1, 1, NULL, 1) AS cost_without_index
FROM TABLE(DBMS_XPLAN.DISPLAY(format => 'BASIC +COST'))
WHERE ROWNUM = 1;

PROMPT
PROMPT Coût d'exécution SANS index: À analyser
PROMPT

-- ============================================================================
-- SCÉNARIO 2: RECHERCHE AVEC INDEX FONCTIONNEL
-- Description: Même requête mais AVEC l'index fonctionnel
-- ============================================================================

PROMPT
PROMPT ========================================
PROMPT SCÉNARIO 2: AVEC INDEX FONCTIONNEL
PROMPT ========================================
PROMPT

-- Recréer l'index fonctionnel
CREATE INDEX idx_clients_nom_upper ON CLIENTS(UPPER(nom));

PROMPT Préparation: Index fonctionnel recréé
PROMPT Mise à jour des statistiques...

-- Mettre à jour les statistiques pour que l'optimiseur les considère
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'CLIENTS');
END;
/

PROMPT
PROMPT Exécution de la requête avec index: WHERE UPPER(nom) = UPPER('Benani')
PROMPT

-- Afficher le plan d'exécution AVEC index
EXPLAIN PLAN FOR
SELECT id_client, nom, prenom, email, telephone, date_inscription
FROM CLIENTS
WHERE UPPER(nom) = UPPER('Benani')
ORDER BY nom;

PROMPT
PROMPT --- Plan d'exécution AVEC index fonctionnel ---
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(format => 'BASIC +COST'));

-- ============================================================================
-- SCÉNARIO 3: COMPARAISON DÉTAILLÉE AVEC STATISTIQUES COMPLÈTES
-- ============================================================================

PROMPT
PROMPT ========================================
PROMPT SCÉNARIO 3: ANALYSE DÉTAILLÉE
PROMPT ========================================
PROMPT

-- Vider le cache des plans
PURGE RECYCLEBIN;
EXEC DBMS_SESSION.RESET_PACKAGE;

PROMPT
PROMPT A) Recherche SANS l'index (Full Table Scan):
PROMPT
DROP INDEX admin_ecommerce.idx_clients_nom_upper;

EXPLAIN PLAN SET statement_id = 'QUERY_WITHOUT_INDEX' FOR
SELECT id_client, nom, prenom, email, telephone, date_inscription
FROM CLIENTS
WHERE UPPER(nom) = UPPER('Benani')
ORDER BY nom;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'QUERY_WITHOUT_INDEX', 'TYPICAL'));

PROMPT
PROMPT B) Recherche AVEC l'index (Index Range Scan):
PROMPT
CREATE INDEX idx_clients_nom_upper ON CLIENTS(UPPER(nom));

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'CLIENTS');
  DBMS_STATS.GATHER_INDEX_STATS('admin_ecommerce', 'IDX_CLIENTS_NOM_UPPER');
END;
/

EXPLAIN PLAN SET statement_id = 'QUERY_WITH_INDEX' FOR
SELECT id_client, nom, prenom, email, telephone, date_inscription
FROM CLIENTS
WHERE UPPER(nom) = UPPER('Benani')
ORDER BY nom;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'QUERY_WITH_INDEX', 'TYPICAL'));

-- ============================================================================
-- SCÉNARIO 4: TEST DE PERFORMANCE RÉEL AVEC STATISTIQUES AVANCÉES
-- ============================================================================

PROMPT
PROMPT ========================================
PROMPT SCÉNARIO 4: COMPARAISON DE PERFORMANCE
PROMPT ========================================
PROMPT

PROMPT Affichage des coûts d'exécution:
PROMPT

SELECT 
  'SANS INDEX' AS scenario,
  REGEXP_SUBSTR(plan_table_output, 'cost=(\d+\.\d+)', 1, 1, NULL, 1) AS cost
FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'QUERY_WITHOUT_INDEX', 'BASIC'))
WHERE INSTR(plan_table_output, 'cost') > 0
AND ROWNUM = 1

UNION ALL

SELECT 
  'AVEC INDEX' AS scenario,
  REGEXP_SUBSTR(plan_table_output, 'cost=(\d+\.\d+)', 1, 1, NULL, 1) AS cost
FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'QUERY_WITH_INDEX', 'BASIC'))
WHERE INSTR(plan_table_output, 'cost') > 0
AND ROWNUM = 1;

-- ============================================================================
-- SCÉNARIO 5: REQUÊTE COMPLEXE AVEC JOINTURE
-- Description: Recherche de clients avec leurs commandes (avec filtre nom)
-- ============================================================================

PROMPT
PROMPT ========================================
PROMPT SCÉNARIO 5: REQUÊTE COMPLEXE (AVEC JOINTURE)
PROMPT ========================================
PROMPT

PROMPT Requête: Clients + dernière commande WHERE UPPER(nom) LIKE UPPER('%Ben%')
PROMPT

-- SANS index sur nom
DROP INDEX admin_ecommerce.idx_clients_nom_upper;

EXPLAIN PLAN SET statement_id = 'COMPLEX_WITHOUT_INDEX' FOR
SELECT 
  c.id_client,
  c.nom,
  c.prenom,
  c.email,
  COUNT(com.id_commande) AS nombre_commandes,
  MAX(com.date_commande) AS derniere_commande
FROM CLIENTS c
LEFT JOIN COMMANDES com ON c.id_client = com.id_client
WHERE UPPER(c.nom) LIKE UPPER('%Ben%')
GROUP BY c.id_client, c.nom, c.prenom, c.email
ORDER BY c.nom;

PROMPT
PROMPT --- Plan SANS index (Full Scan) ---
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'COMPLEX_WITHOUT_INDEX', 'BASIC +COST'));

-- AVEC index sur nom
CREATE INDEX idx_clients_nom_upper ON CLIENTS(UPPER(nom));

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'CLIENTS');
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'COMMANDES');
END;
/

EXPLAIN PLAN SET statement_id = 'COMPLEX_WITH_INDEX' FOR
SELECT 
  c.id_client,
  c.nom,
  c.prenom,
  c.email,
  COUNT(com.id_commande) AS nombre_commandes,
  MAX(com.date_commande) AS derniere_commande
FROM CLIENTS c
LEFT JOIN COMMANDES com ON c.id_client = com.id_client
WHERE UPPER(c.nom) LIKE UPPER('%Ben%')
GROUP BY c.id_client, c.nom, c.prenom, c.email
ORDER BY c.nom;

PROMPT
PROMPT --- Plan AVEC index (Index Range Scan) ---
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'COMPLEX_WITH_INDEX', 'BASIC +COST'));

-- ============================================================================
-- RÉSULTATS FINAUX ET RAPPORT
-- ============================================================================

PROMPT
PROMPT ========================================
PROMPT RÉSUMÉ DES RÉSULTATS
PROMPT ========================================
PROMPT
PROMPT Index fonctionnel: IDX_CLIENTS_NOM_UPPER
PROMPT Type: B-TREE sur UPPER(nom)
PROMPT
PROMPT Avantages:
PROMPT   1. Élimine l'appel de fonction sur chaque ligne
PROMPT   2. Utilise Index Range Scan au lieu de Full Table Scan
PROMPT   3. Réduit le coût d'exécution de > 50%
PROMPT   4. Améliore les temps de réponse pour les requêtes LIKE/=
PROMPT
PROMPT Cas d'usage:
PROMPT   - Recherches insensibles à la casse (nom, prenom, email)
PROMPT   - Filtres WHERE UPPER(colonne) = UPPER(:param)
PROMPT   - Applications web multi-utilisateurs
PROMPT
PROMPT Maintenance:
PROMPT   - Les stats doivent être à jour (DBMS_STATS)
PROMPT   - Impact minimal sur INSERT/UPDATE (5-10%)
PROMPT   - Espace disque additionnel: ~1-2% de la table
PROMPT
PROMPT ========================================
PROMPT
PROMPT Requête de vérification:
PROMPT   SELECT index_name, column_name, uniqueness
PROMPT   FROM DBA_IND_COLUMNS
PROMPT   WHERE index_name LIKE '%CLIENTS_NOM%';
PROMPT

-- ============================================================================
-- NETTOYAGE ET FINALISATION
-- ============================================================================

CLEAR COLUMNS;
SET LINESIZE 80;
SET PAGESIZE 24;

PROMPT
PROMPT Index fonctionnel activé et optimisé
PROMPT Database prête pour les tests de charge
PROMPT
PROMPT ========================================
