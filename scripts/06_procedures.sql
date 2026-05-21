-- ============================================================================
-- PROJET E-COMMERCE ORACLE - PROCÉDURES
-- Procédures PL/SQL pour la gestion des commandes avec exception handling
-- ============================================================================

-- ============================================================================
-- 1. PROCÉDURE : VALIDER_COMMANDE
-- Description: Valide une commande, vérifie le stock et met à jour les quantités
-- Paramètres:
--   p_id_commande: Identifiant de la commande à valider
--   p_id_statut_target: Statut cible après validation
-- Exceptions gérées:
--   - NO_DATA_FOUND: Commande ou produit introuvable
--   - stock_insuffisant: Stock insuffisant pour le produit
--   - commande_invalid: Commande déjà validée ou en erreur
-- Logging: Toutes les erreurs dans ERROR_LOG
-- ============================================================================
CREATE OR REPLACE PROCEDURE valider_commande (
  p_id_commande IN COMMANDES.id_commande%TYPE,
  p_id_statut_target IN COMMANDES.id_statut%TYPE DEFAULT 2
)
IS
  -- Variables locales
  v_id_client COMMANDES.id_client%TYPE;
  v_statut_actuel COMMANDES.id_statut%TYPE;
  v_ligne_count NUMBER;
  v_stock_dispo PRODUITS.stock_actuel%TYPE;
  v_quantite_demandee LIGNES_COMMANDE.quantite%TYPE;
  v_id_produit LIGNES_COMMANDE.id_produit%TYPE;
  v_montant_total COMMANDES.montant_total%TYPE := 0;
  v_montant_tva COMMANDES.montant_tva%TYPE := 0;
  v_error_code NUMBER;
  v_error_msg VARCHAR2(1000);

  -- Déclaration des exceptions personnalisées
  stock_insuffisant EXCEPTION;
  commande_invalid EXCEPTION;
  PRAGMA EXCEPTION_INIT(stock_insuffisant, -20001);
  PRAGMA EXCEPTION_INIT(commande_invalid, -20002);

  -- Curseur pour traiter chaque ligne de commande
  CURSOR cur_lignes IS
    SELECT lc.id_ligne, lc.id_produit, lc.quantite, lc.montant_ligne, p.stock_actuel, p.nom_produit
    FROM LIGNES_COMMANDE lc
    INNER JOIN PRODUITS p ON lc.id_produit = p.id_produit
    WHERE lc.id_commande = p_id_commande;

BEGIN
  SAVEPOINT sp_valider_commande;

  -- Étape 1: Récupérer la commande et vérifier son existence
  BEGIN
    SELECT id_client, id_statut
    INTO v_id_client, v_statut_actuel
    FROM COMMANDES
    WHERE id_commande = p_id_commande
    FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_error_code := SQLCODE;
      v_error_msg := SQLERRM || ' - Commande #' || p_id_commande || ' introuvable';
      
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure, 
        date_erreur, utilisateur, num_ligne
      ) VALUES (
        seq_error_log.NEXTVAL, v_error_code, v_error_msg, 
        'Validation commande - Recherche commande',
        'valider_commande', SYSDATE, USER, DBMS_UTILITY.FORMAT_ERROR_BACKTRACE
      );
      RAISE;
  END;

  -- Étape 2: Vérifier que la commande n'est pas déjà validée
  IF v_statut_actuel = p_id_statut_target THEN
    RAISE_APPLICATION_ERROR(-20002, 'Commande déjà validée avec le statut #' || p_id_statut_target);
  END IF;

  -- Étape 3: Vérifier qu'il y a des lignes de commande
  SELECT COUNT(*) INTO v_ligne_count
  FROM LIGNES_COMMANDE
  WHERE id_commande = p_id_commande;

  IF v_ligne_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20002, 'Commande #' || p_id_commande || ' ne contient aucun article');
  END IF;

  -- Étape 4: Vérifier le stock pour chaque article et préparer la déduction
  FOR rec_ligne IN cur_lignes LOOP
    v_id_produit := rec_ligne.id_produit;
    v_quantite_demandee := rec_ligne.quantite;
    v_stock_dispo := rec_ligne.stock_actuel;

    -- Vérification du stock
    IF v_stock_dispo < v_quantite_demandee THEN
      v_error_code := -20001;
      v_error_msg := 'Stock insuffisant pour ' || rec_ligne.nom_produit || 
                     ' - Stock: ' || v_stock_dispo || ', Demandé: ' || v_quantite_demandee;
      
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure, 
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, v_error_code, v_error_msg,
        'Commande #' || p_id_commande || ' - Produit #' || v_id_produit,
        'valider_commande', SYSDATE, USER
      );
      
      RAISE stock_insuffisant;
    END IF;

    -- Mettre à jour le stock du produit
    UPDATE PRODUITS
    SET stock_actuel = stock_actuel - v_quantite_demandee,
        date_modification = SYSDATE
    WHERE id_produit = v_id_produit;

    -- Ajouter le montant de cette ligne au total HT
    v_montant_total := v_montant_total + rec_ligne.montant_ligne;

  END LOOP;

  -- Étape 5: Calculer la TVA (20%)
  v_montant_tva := ROUND(v_montant_total * 0.20, 2);

  -- Étape 6: Mettre à jour la commande avec le statut validé et les montants
  UPDATE COMMANDES
  SET id_statut = p_id_statut_target,
      montant_total = v_montant_total + v_montant_tva,
      montant_tva = v_montant_tva,
      date_modification = SYSDATE
  WHERE id_commande = p_id_commande;

  -- Validation de la transaction
  COMMIT;

  -- Message de succès
  DBMS_OUTPUT.PUT_LINE('✓ Commande #' || p_id_commande || ' validée avec succès');
  DBMS_OUTPUT.PUT_LINE('  Montant HT: ' || v_montant_total || ' MAD');
  DBMS_OUTPUT.PUT_LINE('  TVA (20%): ' || v_montant_tva || ' MAD');
  DBMS_OUTPUT.PUT_LINE('  Total TTC: ' || (v_montant_total + v_montant_tva) || ' MAD');

EXCEPTION
  WHEN stock_insuffisant THEN
    ROLLBACK TO sp_valider_commande;
    DBMS_OUTPUT.PUT_LINE('✗ ERREUR: Stock insuffisant pour cette commande');
    RAISE;

  WHEN commande_invalid THEN
    ROLLBACK TO sp_valider_commande;
    DBMS_OUTPUT.PUT_LINE('✗ ERREUR: Commande invalide - ' || SQLERRM);
    
    INSERT INTO ERROR_LOG (
      id_error, code_erreur, message_erreur, contexte, nom_procedure,
      date_erreur, utilisateur
    ) VALUES (
      seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
      'Validation commande - Vérification statut',
      'valider_commande', SYSDATE, USER
    );
    RAISE;

  WHEN OTHERS THEN
    ROLLBACK TO sp_valider_commande;
    v_error_code := SQLCODE;
    v_error_msg := SQLERRM;

    INSERT INTO ERROR_LOG (
      id_error, code_erreur, message_erreur, contexte, nom_procedure,
      date_erreur, utilisateur
    ) VALUES (
      seq_error_log.NEXTVAL, v_error_code, v_error_msg,
      'Validation commande #' || p_id_commande,
      'valider_commande', SYSDATE, USER
    );

    DBMS_OUTPUT.PUT_LINE('✗ ERREUR: ' || v_error_msg);
    RAISE;

END valider_commande;
/

-- ============================================================================
-- 2. PROCÉDURE : ANNULER_COMMANDE
-- Description: Annule une commande et restaure le stock des produits
-- Paramètres:
--   p_id_commande: Identifiant de la commande à annuler
--   p_raison_annulation: Raison de l'annulation (motif optionnel)
-- Exceptions gérées:
--   - NO_DATA_FOUND: Commande introuvable
--   - commande_non_annulable: Commande déjà livrée
-- Logging: Toutes les erreurs dans ERROR_LOG
-- ============================================================================
CREATE OR REPLACE PROCEDURE annuler_commande (
  p_id_commande IN COMMANDES.id_commande%TYPE,
  p_raison_annulation IN VARCHAR2 DEFAULT 'Annulation client'
)
IS
  -- Variables locales
  v_statut_actuel COMMANDES.id_statut%TYPE;
  v_id_statut_annule STATUTS.id_statut%TYPE;
  v_quantite_restaure NUMBER := 0;
  v_montant_ancien COMMANDES.montant_total%TYPE;
  v_error_code NUMBER;
  v_error_msg VARCHAR2(1000);

  -- Exceptions personnalisées
  commande_non_annulable EXCEPTION;
  PRAGMA EXCEPTION_INIT(commande_non_annulable, -20003);

  -- Curseur pour restaurer le stock
  CURSOR cur_lignes_commande IS
    SELECT id_produit, quantite
    FROM LIGNES_COMMANDE
    WHERE id_commande = p_id_commande;

BEGIN
  SAVEPOINT sp_annuler_commande;

  -- Étape 1: Récupérer la commande
  BEGIN
    SELECT id_statut, montant_total
    INTO v_statut_actuel, v_montant_ancien
    FROM COMMANDES
    WHERE id_commande = p_id_commande
    FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_error_code := SQLCODE;
      v_error_msg := 'Commande #' || p_id_commande || ' introuvable pour annulation';
      
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, v_error_code, v_error_msg,
        'Annulation commande - Recherche',
        'annuler_commande', SYSDATE, USER
      );
      RAISE;
  END;

  -- Étape 2: Vérifier que la commande n'est pas déjà livrée (id_statut = 4)
  IF v_statut_actuel = 4 THEN
    RAISE_APPLICATION_ERROR(-20003, 'Impossible d''annuler une commande déjà livrée (#' || v_statut_actuel || ')');
  END IF;

  -- Étape 3: Restaurer le stock pour chaque article
  FOR rec_ligne IN cur_lignes_commande LOOP
    UPDATE PRODUITS
    SET stock_actuel = stock_actuel + rec_ligne.quantite,
        date_modification = SYSDATE
    WHERE id_produit = rec_ligne.id_produit;

    v_quantite_restaure := v_quantite_restaure + rec_ligne.quantite;
  END LOOP;

  -- Étape 4: Récupérer l'ID du statut "Annulée"
  BEGIN
    SELECT id_statut
    INTO v_id_statut_annule
    FROM STATUTS
    WHERE nom_statut = 'Annulée'
    AND ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      -- Si le statut n'existe pas, on met la valeur par défaut à 5
      v_id_statut_annule := 5;
  END;

  -- Étape 5: Mettre à jour la commande au statut "Annulée"
  UPDATE COMMANDES
  SET id_statut = v_id_statut_annule,
      montant_total = 0,
      montant_tva = 0,
      frais_livraison = 0,
      notes = SUBSTR(p_raison_annulation || ' - Annulation effectuée le ' || TO_CHAR(SYSDATE, 'DD/MM/YYYY HH24:MI:SS'), 1, 500),
      date_modification = SYSDATE
  WHERE id_commande = p_id_commande;

  -- Validation de la transaction
  COMMIT;

  -- Message de succès
  DBMS_OUTPUT.PUT_LINE('✓ Commande #' || p_id_commande || ' annulée avec succès');
  DBMS_OUTPUT.PUT_LINE('  Stock restauré: ' || v_quantite_restaure || ' articles');
  DBMS_OUTPUT.PUT_LINE('  Montant annulé: ' || v_montant_ancien || ' MAD');
  DBMS_OUTPUT.PUT_LINE('  Motif: ' || p_raison_annulation);

EXCEPTION
  WHEN commande_non_annulable THEN
    ROLLBACK TO sp_annuler_commande;
    DBMS_OUTPUT.PUT_LINE('✗ ERREUR: ' || SQLERRM);
    
    INSERT INTO ERROR_LOG (
      id_error, code_erreur, message_erreur, contexte, nom_procedure,
      date_erreur, utilisateur
    ) VALUES (
      seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
      'Annulation commande #' || p_id_commande,
      'annuler_commande', SYSDATE, USER
    );
    RAISE;

  WHEN OTHERS THEN
    ROLLBACK TO sp_annuler_commande;
    v_error_code := SQLCODE;
    v_error_msg := SQLERRM;

    INSERT INTO ERROR_LOG (
      id_error, code_erreur, message_erreur, contexte, nom_procedure,
      date_erreur, utilisateur
    ) VALUES (
      seq_error_log.NEXTVAL, v_error_code, v_error_msg,
      'Annulation commande #' || p_id_commande || ' - ' || p_raison_annulation,
      'annuler_commande', SYSDATE, USER
    );

    DBMS_OUTPUT.PUT_LINE('✗ ERREUR: ' || v_error_msg);
    RAISE;

END annuler_commande;
/

-- ============================================================================
-- 3. PROCÉDURE : REAPPROVISIONNER_PRODUIT
-- Description: Procédure utilitaire pour réapprovisionner les produits
-- Paramètres:
--   p_id_produit: Identifiant du produit
--   p_quantite: Quantité à ajouter au stock
-- ============================================================================
CREATE OR REPLACE PROCEDURE reapprovisionner_produit (
  p_id_produit IN PRODUITS.id_produit%TYPE,
  p_quantite IN NUMBER
)
IS
  v_nom_produit PRODUITS.nom_produit%TYPE;
  v_stock_ancien PRODUITS.stock_actuel%TYPE;
  v_stock_nouveau PRODUITS.stock_actuel%TYPE;
  v_error_code NUMBER;
  v_error_msg VARCHAR2(1000);

BEGIN
  SAVEPOINT sp_reapprovisionner;

  -- Vérifier que la quantité est positive
  IF p_quantite <= 0 THEN
    RAISE_APPLICATION_ERROR(-20004, 'La quantité de réapprovisionnement doit être positive');
  END IF;

  -- Récupérer le produit
  BEGIN
    SELECT nom_produit, stock_actuel
    INTO v_nom_produit, v_stock_ancien
    FROM PRODUITS
    WHERE id_produit = p_id_produit
    FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_error_code := SQLCODE;
      v_error_msg := 'Produit #' || p_id_produit || ' introuvable';
      
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, v_error_code, v_error_msg,
        'Réapprovisionnement produit',
        'reapprovisionner_produit', SYSDATE, USER
      );
      RAISE;
  END;

  -- Mettre à jour le stock
  UPDATE PRODUITS
  SET stock_actuel = stock_actuel + p_quantite,
      date_modification = SYSDATE
  WHERE id_produit = p_id_produit;

  v_stock_nouveau := v_stock_ancien + p_quantite;

  COMMIT;

  DBMS_OUTPUT.PUT_LINE('✓ Produit réapprovisionné: ' || v_nom_produit);
  DBMS_OUTPUT.PUT_LINE('  Stock précédent: ' || v_stock_ancien);
  DBMS_OUTPUT.PUT_LINE('  Quantité ajoutée: ' || p_quantite);
  DBMS_OUTPUT.PUT_LINE('  Nouveau stock: ' || v_stock_nouveau);

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_reapprovisionner;
    v_error_code := SQLCODE;
    v_error_msg := SQLERRM;

    INSERT INTO ERROR_LOG (
      id_error, code_erreur, message_erreur, contexte, nom_procedure,
      date_erreur, utilisateur
    ) VALUES (
      seq_error_log.NEXTVAL, v_error_code, v_error_msg,
      'Réapprovisionnement produit #' || p_id_produit,
      'reapprovisionner_produit', SYSDATE, USER
    );

    DBMS_OUTPUT.PUT_LINE('✗ ERREUR: ' || v_error_msg);
    RAISE;

END reapprovisionner_produit;
/

-- ============================================================================
-- AFFICHAGE DE LA CONFIRMATION
-- ============================================================================
PROMPT ========================================
PROMPT Procédures créées avec succès
PROMPT ========================================
PROMPT Procédures:
PROMPT 1. valider_commande(p_id_commande, p_id_statut_target)
PROMPT    - Valide commande et déduit le stock
PROMPT    - Exception handling: NO_DATA_FOUND, stock_insuffisant
PROMPT    - Log ERROR_LOG avec SQLCODE/SQLERRM
PROMPT
PROMPT 2. annuler_commande(p_id_commande, p_raison_annulation)
PROMPT    - Annule commande et restaure stock
PROMPT    - Exception handling: NO_DATA_FOUND, commande_non_annulable
PROMPT    - Log ERROR_LOG avec contexte
PROMPT
PROMPT 3. reapprovisionner_produit(p_id_produit, p_quantite)
PROMPT    - Ajoute du stock pour un produit
PROMPT    - Validation quantité > 0
PROMPT
PROMPT ========================================
