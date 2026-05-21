-- ============================================================================
-- PROJET E-COMMERCE ORACLE - SCRIPT DE NETTOYAGE COMPLET
-- Suppression de tous les objets de base de données en ordre inverse
-- ============================================================================

PROMPT
PROMPT ========================================
PROMPT NETTOYAGE COMPLET DE LA BASE DE DONNÉES
PROMPT ========================================
PROMPT
PROMPT Ce script supprime TOUS les objets créés
PROMPT Ordre de suppression inverse de la création
PROMPT ========================================
PROMPT

-- ============================================================================
-- 1. DÉSACTIVATION DES TRIGGERS
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'ALTER TRIGGER admin_ecommerce.trg_prevent_negative_stock DISABLE';
  EXECUTE IMMEDIATE 'ALTER TRIGGER admin_ecommerce.trg_audit_produits DISABLE';
  EXECUTE IMMEDIATE 'ALTER TRIGGER admin_ecommerce.trg_update_date_modification_produits DISABLE';
  EXECUTE IMMEDIATE 'ALTER TRIGGER admin_ecommerce.trg_update_date_modification_commandes DISABLE';
  EXECUTE IMMEDIATE 'ALTER TRIGGER admin_ecommerce.trg_audit_commandes DISABLE';
  DBMS_OUTPUT.PUT_LINE('✓ Triggers désactivés');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ℹ Triggers ne sont pas encore créés ou déjà désactivés');
END;
/

-- ============================================================================
-- 2. SUPPRESSION DES TRIGGERS
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER admin_ecommerce.trg_prevent_negative_stock';
  EXECUTE IMMEDIATE 'DROP TRIGGER admin_ecommerce.trg_audit_produits';
  EXECUTE IMMEDIATE 'DROP TRIGGER admin_ecommerce.trg_update_date_modification_produits';
  EXECUTE IMMEDIATE 'DROP TRIGGER admin_ecommerce.trg_update_date_modification_commandes';
  EXECUTE IMMEDIATE 'DROP TRIGGER admin_ecommerce.trg_audit_commandes';
  DBMS_OUTPUT.PUT_LINE('✓ Triggers supprimés');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ Erreur lors de la suppression des triggers: ' || SQLERRM);
END;
/

-- ============================================================================
-- 3. SUPPRESSION DU PACKAGE
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP PACKAGE BODY admin_ecommerce.pkg_gestion_commandes';
  EXECUTE IMMEDIATE 'DROP PACKAGE admin_ecommerce.pkg_gestion_commandes';
  DBMS_OUTPUT.PUT_LINE('✓ Package pkg_gestion_commandes supprimé (corps et spécification)');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ Package non trouvé ou erreur: ' || SQLERRM);
END;
/

-- ============================================================================
-- 4. SUPPRESSION DES PROCÉDURES AUTONOMES
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP PROCEDURE admin_ecommerce.valider_commande';
  DBMS_OUTPUT.PUT_LINE('✓ Procédure valider_commande supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ valider_commande non trouvée');
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP PROCEDURE admin_ecommerce.annuler_commande';
  DBMS_OUTPUT.PUT_LINE('✓ Procédure annuler_commande supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ annuler_commande non trouvée');
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP PROCEDURE admin_ecommerce.reapprovisionner_produit';
  DBMS_OUTPUT.PUT_LINE('✓ Procédure reapprovisionner_produit supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ reapprovisionner_produit non trouvée');
END;
/

-- ============================================================================
-- 5. SUPPRESSION DES FONCTIONS
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP FUNCTION admin_ecommerce.calculer_total_commande';
  DBMS_OUTPUT.PUT_LINE('✓ Fonction calculer_total_commande supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ calculer_total_commande non trouvée');
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP FUNCTION admin_ecommerce.calculer_remise';
  DBMS_OUTPUT.PUT_LINE('✓ Fonction calculer_remise supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ calculer_remise non trouvée');
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP FUNCTION admin_ecommerce.disponibilite_produit';
  DBMS_OUTPUT.PUT_LINE('✓ Fonction disponibilite_produit supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ disponibilite_produit non trouvée');
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP FUNCTION admin_ecommerce.calculer_montant_ligne';
  DBMS_OUTPUT.PUT_LINE('✓ Fonction calculer_montant_ligne supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ calculer_montant_ligne non trouvée');
END;
/

-- ============================================================================
-- 6. SUPPRESSION DES VUES
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP MATERIALIZED VIEW admin_ecommerce.mv_stats_ventes_mensuelles';
  DBMS_OUTPUT.PUT_LINE('✓ Vue matérialisée mv_stats_ventes_mensuelles supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ mv_stats_ventes_mensuelles non trouvée');
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP VIEW admin_ecommerce.v_statistiques_clients';
  DBMS_OUTPUT.PUT_LINE('✓ Vue v_statistiques_clients supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ v_statistiques_clients non trouvée');
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP VIEW admin_ecommerce.v_produits_details';
  DBMS_OUTPUT.PUT_LINE('✓ Vue v_produits_details supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ v_produits_details non trouvée');
END;
/

-- ============================================================================
-- 7. SUPPRESSION DES INDEXES (sauf contraintes PK/FK)
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_clients_email_btree';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_commandes_statut_bitmap';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_clients_actif_bitmap';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_produits_actif_bitmap';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_clients_nom_upper';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_clients_prenom_upper';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_produits_nom_upper';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_commandes_client_statut_date';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_lignes_commande_composite';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_mv_stats_annee';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_mv_stats_mois_num';
  DBMS_OUTPUT.PUT_LINE('✓ Indexes supprimés');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ Erreur lors de la suppression des indexes: ' || SQLERRM);
END;
/

-- Indexes sur clés étrangères
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_clients_role';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_produits_categorie';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_commandes_client';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_commandes_statut';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_lignes_commande';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_lignes_produit';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_clients_email';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_produits_nom';
  EXECUTE IMMEDIATE 'DROP INDEX admin_ecommerce.idx_produits_marque';
  DBMS_OUTPUT.PUT_LINE('✓ Indexes de clés étrangères supprimés');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ Erreur indexes FK: ' || SQLERRM);
END;
/

-- ============================================================================
-- 8. SUPPRESSION DES SYNONYMES
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP SYNONYM produits';
  EXECUTE IMMEDIATE 'DROP SYNONYM clients';
  EXECUTE IMMEDIATE 'DROP SYNONYM commandes';
  EXECUTE IMMEDIATE 'DROP SYNONYM audit_log_priv';
  EXECUTE IMMEDIATE 'DROP SYNONYM error_log_priv';
  DBMS_OUTPUT.PUT_LINE('✓ Synonymes supprimés');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ Erreur lors de la suppression des synonymes: ' || SQLERRM);
END;
/

-- ============================================================================
-- 9. SUPPRESSION DES SÉQUENCES
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE admin_ecommerce.seq_roles';
  EXECUTE IMMEDIATE 'DROP SEQUENCE admin_ecommerce.seq_clients';
  EXECUTE IMMEDIATE 'DROP SEQUENCE admin_ecommerce.seq_categories';
  EXECUTE IMMEDIATE 'DROP SEQUENCE admin_ecommerce.seq_produits';
  EXECUTE IMMEDIATE 'DROP SEQUENCE admin_ecommerce.seq_statuts';
  EXECUTE IMMEDIATE 'DROP SEQUENCE admin_ecommerce.seq_commandes';
  EXECUTE IMMEDIATE 'DROP SEQUENCE admin_ecommerce.seq_lignes_commande';
  EXECUTE IMMEDIATE 'DROP SEQUENCE admin_ecommerce.seq_error_log';
  EXECUTE IMMEDIATE 'DROP SEQUENCE admin_ecommerce.seq_audit_log';
  DBMS_OUTPUT.PUT_LINE('✓ Séquences supprimées');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ Erreur lors de la suppression des séquences: ' || SQLERRM);
END;
/

-- ============================================================================
-- 10. DÉSACTIVATION DE L'AUDIT (À faire AVANT de supprimer les tables)
-- ============================================================================
BEGIN
  -- Ignorer les erreurs si l'audit n'était pas activé ou tables déjà absentes
  EXECUTE IMMEDIATE 'NOAUDIT UPDATE, DELETE ON admin_ecommerce.PRODUITS';
  EXECUTE IMMEDIATE 'NOAUDIT INSERT ON admin_ecommerce.PRODUITS';
  EXECUTE IMMEDIATE 'NOAUDIT UPDATE, DELETE ON admin_ecommerce.COMMANDES';
  EXECUTE IMMEDIATE 'NOAUDIT INSERT ON admin_ecommerce.COMMANDES';
  EXECUTE IMMEDIATE 'NOAUDIT UPDATE, DELETE ON admin_ecommerce.CLIENTS';
  EXECUTE IMMEDIATE 'NOAUDIT INSERT ON admin_ecommerce.CLIENTS';
  EXECUTE IMMEDIATE 'NOAUDIT INSERT, DELETE ON admin_ecommerce.LIGNES_COMMANDE';
  EXECUTE IMMEDIATE 'NOAUDIT CREATE SESSION';
  DBMS_OUTPUT.PUT_LINE('✓ Audit désactivé');
EXCEPTION
  WHEN OTHERS THEN
    NULL; -- On ignore les erreurs ici pour que le script de nettoyage continue
END;
/

-- ============================================================================
-- 11. SUPPRESSION DES TABLES (ordre inverse de création)
-- ============================================================================
BEGIN
  -- Supprimer d'abord les tables avec clés étrangères
  EXECUTE IMMEDIATE 'DROP TABLE admin_ecommerce.LIGNES_COMMANDE';
  DBMS_OUTPUT.PUT_LINE('✓ Table LIGNES_COMMANDE supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ LIGNES_COMMANDE: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE admin_ecommerce.COMMANDES';
  DBMS_OUTPUT.PUT_LINE('✓ Table COMMANDES supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ COMMANDES: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE admin_ecommerce.PRODUITS';
  DBMS_OUTPUT.PUT_LINE('✓ Table PRODUITS supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ PRODUITS: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE admin_ecommerce.CATEGORIES';
  DBMS_OUTPUT.PUT_LINE('✓ Table CATEGORIES supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ CATEGORIES: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE admin_ecommerce.CLIENTS';
  DBMS_OUTPUT.PUT_LINE('✓ Table CLIENTS supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ CLIENTS: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE admin_ecommerce.STATUTS';
  DBMS_OUTPUT.PUT_LINE('✓ Table STATUTS supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ STATUTS: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE admin_ecommerce.ROOLES';
  DBMS_OUTPUT.PUT_LINE('✓ Table ROOLES supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ ROOLES: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE admin_ecommerce.ERROR_LOG';
  DBMS_OUTPUT.PUT_LINE('✓ Table ERROR_LOG supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ ERROR_LOG: ' || SQLERRM);
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE admin_ecommerce.AUDIT_LOG';
  DBMS_OUTPUT.PUT_LINE('✓ Table AUDIT_LOG supprimée');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ AUDIT_LOG: ' || SQLERRM);
END;
/

-- ============================================================================
-- 12. SUPPRESSION DES RÔLES
-- ============================================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP ROLE gestionnaire_stock';
  EXECUTE IMMEDIATE 'DROP ROLE client_app';
  DBMS_OUTPUT.PUT_LINE('✓ Rôles supprimés');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('⚠ Rôles non trouvés: ' || SQLERRM);
END;
/

-- ============================================================================
-- 13. SUPPRESSION DES UTILISATEURS (OPTIONNEL - À DÉCOMMENTER SI SOUHAITÉ)
-- ============================================================================
-- Commenté par défaut pour éviter les suppressions accidentelles
--BEGIN
--  EXECUTE IMMEDIATE 'DROP USER user_gestionnaire CASCADE';
--  EXECUTE IMMEDIATE 'DROP USER user_client CASCADE';
--  EXECUTE IMMEDIATE 'DROP USER admin_ecommerce CASCADE';
--  DBMS_OUTPUT.PUT_LINE('✓ Utilisateurs supprimés');
--EXCEPTION
--  WHEN OTHERS THEN
--    DBMS_OUTPUT.PUT_LINE('⚠ Utilisateurs non trouvés: ' || SQLERRM);
--END;
--/

-- ============================================================================
-- 14. SUPPRESSION DU TABLESPACE (OPTIONNEL - À DÉCOMMENTER SI SOUHAITÉ)
-- ============================================================================
-- Commenté par défaut pour éviter les suppressions accidentelles
--BEGIN
--  EXECUTE IMMEDIATE 'DROP TABLESPACE tbs_ecommerce INCLUDING CONTENTS AND DATAFILES';
--  DBMS_OUTPUT.PUT_LINE('✓ Tablespace supprimé');
--EXCEPTION
--  WHEN OTHERS THEN
--    DBMS_OUTPUT.PUT_LINE('⚠ Tablespace: ' || SQLERRM);
--END;
--/

-- ============================================================================
-- AFFICHAGE DE LA CONFIRMATION FINALE
-- ============================================================================
PROMPT
PROMPT ========================================
PROMPT NETTOYAGE TERMINÉ
PROMPT ========================================
PROMPT
PROMPT ✓ Tous les objets de base de données ont été supprimés
PROMPT
PROMPT Objets conservés (optionnels):
PROMPT   - Utilisateurs (décommenter DROP USER si nécessaire)
PROMPT   - Tablespace (décommenter DROP TABLESPACE si nécessaire)
PROMPT
PROMPT Pour relancer le projet:
PROMPT   SQL> @00_setup.sql
PROMPT   SQL> @01_tables.sql
PROMPT   SQL> @02_sequences.sql
PROMPT   SQL> @03_views.sql
PROMPT   SQL> @04_indexes.sql
PROMPT   SQL> @06_procedures.sql
PROMPT   SQL> @07_functions.sql
PROMPT   SQL> @08_triggers.sql
PROMPT   SQL> @09_packages.sql
PROMPT   SQL> @10_users_roles.sql
PROMPT   SQL> @11_data_test.sql
PROMPT
PROMPT ========================================
