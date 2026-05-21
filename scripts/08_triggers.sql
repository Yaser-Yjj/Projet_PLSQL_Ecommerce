-- ============================================================================
-- PROJET E-COMMERCE ORACLE - TRIGGERS
-- Triggers pour validation métier, audit et gestion des colonnes techniques
-- ============================================================================

-- ============================================================================
-- 1. TRIGGER : TRG_PREVENT_NEGATIVE_STOCK
-- Description: Empêche le stock de devenir négatif lors d'une mise à jour
-- Type: BEFORE UPDATE ON PRODUITS
-- Objectif: Garantir l'intégrité métier (stock >= 0)
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_prevent_negative_stock
  BEFORE UPDATE OF stock_actuel ON PRODUITS
  FOR EACH ROW
DECLARE
  v_stock_nouveau PRODUITS.stock_actuel%TYPE;
  v_quantite_demandee NUMBER;
BEGIN
  -- Le nouveau stock doit être >= 0
  IF :NEW.stock_actuel < 0 THEN
    RAISE_APPLICATION_ERROR(
      -20010,
      'ERREUR STOCK: Stock ne peut pas être négatif pour ' || :OLD.nom_produit ||
      '. Nouveau stock: ' || :NEW.stock_actuel || ' (minimum: 0)'
    );
  END IF;

  -- Log dans ERROR_LOG pour traçabilité
  INSERT INTO ERROR_LOG (
    id_error, code_erreur, message_erreur, contexte, nom_procedure,
    date_erreur, utilisateur
  ) VALUES (
    seq_error_log.NEXTVAL,
    -20010,
    'Tentative de mise à jour stock négatif: ' || :OLD.nom_produit,
    'Stock ancien: ' || :OLD.stock_actuel || ' → Stock nouveau: ' || :NEW.stock_actuel,
    'Trigger trg_prevent_negative_stock',
    SYSDATE,
    USER
  );

EXCEPTION
  WHEN OTHERS THEN
    RAISE;

END trg_prevent_negative_stock;
/

-- ============================================================================
-- 2. TRIGGER : TRG_AUDIT_PRODUITS
-- Description: Journalise les modifications (UPDATE/DELETE) sur la table PRODUITS
-- Type: AFTER UPDATE OR DELETE ON PRODUITS
-- Objectif: Audit trail complet des modifications produits
-- Colonnes tracées: nom_produit, prix_unitaire, stock_actuel, actif
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_audit_produits
  AFTER UPDATE OR DELETE ON PRODUITS
  FOR EACH ROW
DECLARE
  v_type_action AUDIT_LOG.type_action%TYPE;
  v_id_enregistrement PRODUITS.id_produit%TYPE;
BEGIN
  -- Déterminer le type d'action
  IF DELETING THEN
    v_type_action := 'DELETE';
    v_id_enregistrement := :OLD.id_produit;
  ELSIF UPDATING THEN
    v_type_action := 'UPDATE';
    v_id_enregistrement := :NEW.id_produit;
  END IF;

  -- LOG POUR NOM_PRODUIT
  IF UPDATING AND :OLD.nom_produit <> :NEW.nom_produit THEN
    INSERT INTO AUDIT_LOG (
      id_audit, nom_table, type_action, id_enregistrement,
      colonne_modifiee, ancienne_valeur, nouvelle_valeur,
      utilisateur, date_action
    ) VALUES (
      seq_audit_log.NEXTVAL, 'PRODUITS', v_type_action, v_id_enregistrement,
      'nom_produit', :OLD.nom_produit, :NEW.nom_produit,
      USER, SYSDATE
    );
  END IF;

  -- LOG POUR PRIX_UNITAIRE
  IF UPDATING AND :OLD.prix_unitaire <> :NEW.prix_unitaire THEN
    INSERT INTO AUDIT_LOG (
      id_audit, nom_table, type_action, id_enregistrement,
      colonne_modifiee, ancienne_valeur, nouvelle_valeur,
      utilisateur, date_action
    ) VALUES (
      seq_audit_log.NEXTVAL, 'PRODUITS', v_type_action, v_id_enregistrement,
      'prix_unitaire', TO_CHAR(:OLD.prix_unitaire), TO_CHAR(:NEW.prix_unitaire),
      USER, SYSDATE
    );
  END IF;

  -- LOG POUR STOCK_ACTUEL
  IF UPDATING AND :OLD.stock_actuel <> :NEW.stock_actuel THEN
    INSERT INTO AUDIT_LOG (
      id_audit, nom_table, type_action, id_enregistrement,
      colonne_modifiee, ancienne_valeur, nouvelle_valeur,
      utilisateur, date_action
    ) VALUES (
      seq_audit_log.NEXTVAL, 'PRODUITS', v_type_action, v_id_enregistrement,
      'stock_actuel', TO_CHAR(:OLD.stock_actuel), TO_CHAR(:NEW.stock_actuel),
      USER, SYSDATE
    );
  END IF;

  -- LOG POUR STATUT ACTIF
  IF UPDATING AND :OLD.actif <> :NEW.actif THEN
    INSERT INTO AUDIT_LOG (
      id_audit, nom_table, type_action, id_enregistrement,
      colonne_modifiee, ancienne_valeur, nouvelle_valeur,
      utilisateur, date_action
    ) VALUES (
      seq_audit_log.NEXTVAL, 'PRODUITS', v_type_action, v_id_enregistrement,
      'actif', TO_CHAR(:OLD.actif), TO_CHAR(:NEW.actif),
      USER, SYSDATE
    );
  END IF;

  -- LOG POUR DELETE COMPLET
  IF DELETING THEN
    INSERT INTO AUDIT_LOG (
      id_audit, nom_table, type_action, id_enregistrement,
      colonne_modifiee, ancienne_valeur, nouvelle_valeur,
      utilisateur, date_action
    ) VALUES (
      seq_audit_log.NEXTVAL, 'PRODUITS', 'DELETE', :OLD.id_produit,
      'SUPPRESSION', :OLD.nom_produit || ' (Prix: ' || :OLD.prix_unitaire || ')',
      '[SUPPRIMÉ]',
      USER, SYSDATE
    );
  END IF;

EXCEPTION
  WHEN OTHERS THEN
    -- Même en cas d'erreur, on insère un log d'erreur
    INSERT INTO ERROR_LOG (
      id_error, code_erreur, message_erreur, contexte, nom_procedure,
      date_erreur, utilisateur
    ) VALUES (
      seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
      'Audit PRODUITS id=' || v_id_enregistrement || ' action=' || v_type_action,
      'Trigger trg_audit_produits', SYSDATE, USER
    );

END trg_audit_produits;
/

-- ============================================================================
-- 3. TRIGGER : TRG_UPDATE_DATE_MODIFICATION_PRODUITS
-- Description: Met à jour automatiquement la colonne date_modification
-- Type: BEFORE UPDATE ON PRODUITS
-- Objectif: Traçabilité technique des modifications
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_update_date_modification_produits
  BEFORE UPDATE ON PRODUITS
  FOR EACH ROW
BEGIN
  -- Mettre à jour la date de modification à la date/heure actuelle
  :NEW.date_modification := SYSDATE;

EXCEPTION
  WHEN OTHERS THEN
    RAISE;

END trg_update_date_modification_produits;
/

-- ============================================================================
-- 4. TRIGGER : TRG_UPDATE_DATE_MODIFICATION_COMMANDES
-- Description: Met à jour automatiquement la colonne date_modification des commandes
-- Type: BEFORE UPDATE ON COMMANDES
-- Objectif: Traçabilité technique
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_update_date_modification_commandes
  BEFORE UPDATE ON COMMANDES
  FOR EACH ROW
BEGIN
  :NEW.date_modification := SYSDATE;

EXCEPTION
  WHEN OTHERS THEN
    RAISE;

END trg_update_date_modification_commandes;
/

-- ============================================================================
-- 5. TRIGGER : TRG_AUDIT_COMMANDES
-- Description: Journalise les modifications (UPDATE/DELETE) sur la table COMMANDES
-- Type: AFTER UPDATE OR DELETE ON COMMANDES
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_audit_commandes
  AFTER UPDATE OR DELETE ON COMMANDES
  FOR EACH ROW
DECLARE
  v_type_action AUDIT_LOG.type_action%TYPE;
BEGIN
  -- Déterminer le type d'action
  IF DELETING THEN
    v_type_action := 'DELETE';
  ELSIF UPDATING THEN
    v_type_action := 'UPDATE';
  END IF;

  -- LOG POUR STATUT
  IF UPDATING AND :OLD.id_statut <> :NEW.id_statut THEN
    INSERT INTO AUDIT_LOG (
      id_audit, nom_table, type_action, id_enregistrement,
      colonne_modifiee, ancienne_valeur, nouvelle_valeur,
      utilisateur, date_action
    ) VALUES (
      seq_audit_log.NEXTVAL, 'COMMANDES', v_type_action, 
      COALESCE(:NEW.id_commande, :OLD.id_commande),
      'id_statut', TO_CHAR(:OLD.id_statut), TO_CHAR(:NEW.id_statut),
      USER, SYSDATE
    );
  END IF;

  -- LOG POUR MONTANT_TOTAL
  IF UPDATING AND :OLD.montant_total <> :NEW.montant_total THEN
    INSERT INTO AUDIT_LOG (
      id_audit, nom_table, type_action, id_enregistrement,
      colonne_modifiee, ancienne_valeur, nouvelle_valeur,
      utilisateur, date_action
    ) VALUES (
      seq_audit_log.NEXTVAL, 'COMMANDES', v_type_action,
      COALESCE(:NEW.id_commande, :OLD.id_commande),
      'montant_total', TO_CHAR(:OLD.montant_total), TO_CHAR(:NEW.montant_total),
      USER, SYSDATE
    );
  END IF;

EXCEPTION
  WHEN OTHERS THEN
    INSERT INTO ERROR_LOG (
      id_error, code_erreur, message_erreur, contexte, nom_procedure,
      date_erreur, utilisateur
    ) VALUES (
      seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
      'Audit COMMANDES id=' || COALESCE(:NEW.id_commande, :OLD.id_commande),
      'Trigger trg_audit_commandes', SYSDATE, USER
    );

END trg_audit_commandes;
/

-- ============================================================================
-- AFFICHAGE DE LA CONFIRMATION
-- ============================================================================
PROMPT ========================================
PROMPT Triggers créés avec succès
PROMPT ========================================
PROMPT Triggers:
PROMPT
PROMPT 1. trg_prevent_negative_stock
PROMPT    - Type: BEFORE UPDATE ON PRODUITS
PROMPT    - Empêche stock négatif
PROMPT    - Log erreur si tentative stock < 0
PROMPT
PROMPT 2. trg_audit_produits
PROMPT    - Type: AFTER UPDATE/DELETE ON PRODUITS
PROMPT    - Journalise: nom_produit, prix_unitaire, stock, actif
PROMPT    - Colonne: ancienne_valeur → nouvelle_valeur
PROMPT    - Table AUDIT_LOG avec user, date, contexte
PROMPT
PROMPT 3. trg_update_date_modification_produits
PROMPT    - Type: BEFORE UPDATE ON PRODUITS
PROMPT    - Mise à jour automatique de date_modification
PROMPT
PROMPT 4. trg_update_date_modification_commandes
PROMPT    - Type: BEFORE UPDATE ON COMMANDES
PROMPT    - Mise à jour automatique de date_modification
PROMPT
PROMPT 5. trg_audit_commandes
PROMPT    - Type: AFTER UPDATE/DELETE ON COMMANDES
PROMPT    - Journalise: id_statut, montant_total
PROMPT
PROMPT ========================================
