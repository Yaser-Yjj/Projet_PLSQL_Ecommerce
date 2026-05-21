-- ============================================================================
-- PROJET E-COMMERCE ORACLE - PACKAGE: PKG_GESTION_COMMANDES
-- Regroupement de toutes les procédures et fonctions liées aux commandes
-- ============================================================================

-- ============================================================================
-- SPÉCIFICATION DU PACKAGE
-- ============================================================================
CREATE OR REPLACE PACKAGE pkg_gestion_commandes IS

  -- =========================================================================
  -- PROCÉDURES DE GESTION DES COMMANDES
  -- =========================================================================

  /**
   * Procédure: valider_commande
   * Description: Valide une commande, vérifie le stock et met à jour les quantités
   * Paramètres:
   *   p_id_commande: Identifiant de la commande à valider
   *   p_id_statut_target: Statut cible après validation (défaut: 2)
   * Exceptions: NO_DATA_FOUND, stock_insuffisant, commande_invalid
   */
  PROCEDURE valider_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE,
    p_id_statut_target IN COMMANDES.id_statut%TYPE DEFAULT 2
  );

  /**
   * Procédure: annuler_commande
   * Description: Annule une commande et restaure le stock des produits
   * Paramètres:
   *   p_id_commande: Identifiant de la commande à annuler
   *   p_raison_annulation: Raison de l'annulation (défaut: 'Annulation client')
   * Exceptions: NO_DATA_FOUND, commande_non_annulable
   */
  PROCEDURE annuler_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE,
    p_raison_annulation IN VARCHAR2 DEFAULT 'Annulation client'
  );

  /**
   * Procédure: reapprovisionner_produit
   * Description: Réapprovisionne les produits
   * Paramètres:
   *   p_id_produit: Identifiant du produit
   *   p_quantite: Quantité à ajouter au stock
   */
  PROCEDURE reapprovisionner_produit (
    p_id_produit IN PRODUITS.id_produit%TYPE,
    p_quantite IN NUMBER
  );

  /**
   * Procédure: creer_commande
   * Description: Crée une nouvelle commande pour un client
   * Paramètres:
   *   p_id_client: Identifiant du client
   * Retour: ID de la commande créée
   */
  FUNCTION creer_commande (
    p_id_client IN CLIENTS.id_client%TYPE
  ) RETURN COMMANDES.id_commande%TYPE;

  /**
   * Procédure: ajouter_ligne_commande
   * Description: Ajoute un article à une commande
   * Paramètres:
   *   p_id_commande: Identifiant de la commande
   *   p_id_produit: Identifiant du produit
   *   p_quantite: Quantité à ajouter
   *   p_remise: Pourcentage de remise (optionnel)
   */
  PROCEDURE ajouter_ligne_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE,
    p_id_produit IN PRODUITS.id_produit%TYPE,
    p_quantite IN NUMBER,
    p_remise IN NUMBER DEFAULT 0
  );

  -- =========================================================================
  -- FONCTIONS DE CALCUL ET VALIDATION
  -- =========================================================================

  /**
   * Fonction: calculer_total_commande
   * Description: Calcule le montant total d'une commande (HT + TVA)
   * Paramètres:
   *   p_id_commande: Identifiant de la commande
   * Retour: Montant TTC
   */
  FUNCTION calculer_total_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE
  ) RETURN NUMBER;

  /**
   * Fonction: calculer_remise
   * Description: Calcule une remise intelligente basée sur les règles métier
   * Paramètres:
   *   p_id_client: Identifiant du client
   *   p_montant_panier: Montant HT avant remise
   *   p_nombre_articles: Nombre d'articles (optionnel)
   * Retour: Pourcentage de remise (0-20)
   */
  FUNCTION calculer_remise (
    p_id_client IN CLIENTS.id_client%TYPE,
    p_montant_panier IN NUMBER,
    p_nombre_articles IN NUMBER DEFAULT 1
  ) RETURN NUMBER;

  /**
   * Fonction: disponibilite_produit
   * Description: Détermine la disponibilité d'un produit
   * Paramètres:
   *   p_id_produit: Identifiant du produit
   * Retour: Texte descriptif du statut de disponibilité
   */
  FUNCTION disponibilite_produit (
    p_id_produit IN PRODUITS.id_produit%TYPE
  ) RETURN VARCHAR2;

  /**
   * Fonction: calculer_montant_ligne
   * Description: Calcule le montant d'une ligne de commande après remise
   * Paramètres:
   *   p_quantite: Quantité commandée
   *   p_prix_unitaire: Prix unitaire
   *   p_remise_pourcent: Pourcentage de remise (optionnel)
   * Retour: Montant de la ligne HT
   */
  FUNCTION calculer_montant_ligne (
    p_quantite IN NUMBER,
    p_prix_unitaire IN NUMBER,
    p_remise_pourcent IN NUMBER DEFAULT 0
  ) RETURN NUMBER;

  /**
   * Fonction: obtenir_statut_commande
   * Description: Récupère le statut actuel d'une commande
   * Paramètres:
   *   p_id_commande: Identifiant de la commande
   * Retour: Nom du statut (ex: 'En attente', 'Confirmée')
   */
  FUNCTION obtenir_statut_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE
  ) RETURN VARCHAR2;

  /**
   * Fonction: nombre_commandes_client
   * Description: Compte le nombre de commandes d'un client
   * Paramètres:
   *   p_id_client: Identifiant du client
   *   p_statut_filtre: Statut optionnel pour filtrer (NULL = tous)
   * Retour: Nombre de commandes
   */
  FUNCTION nombre_commandes_client (
    p_id_client IN CLIENTS.id_client%TYPE,
    p_statut_filtre IN STATUTS.id_statut%TYPE DEFAULT NULL
  ) RETURN NUMBER;

END pkg_gestion_commandes;
/

-- ============================================================================
-- CORPS DU PACKAGE
-- ============================================================================
CREATE OR REPLACE PACKAGE BODY pkg_gestion_commandes IS

  -- =========================================================================
  -- IMPLÉMENTATION: VALIDER_COMMANDE
  -- =========================================================================
  PROCEDURE valider_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE,
    p_id_statut_target IN COMMANDES.id_statut%TYPE DEFAULT 2
  )
  IS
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

    stock_insuffisant EXCEPTION;
    commande_invalid EXCEPTION;
    PRAGMA EXCEPTION_INIT(stock_insuffisant, -20001);
    PRAGMA EXCEPTION_INIT(commande_invalid, -20002);

    CURSOR cur_lignes IS
      SELECT lc.id_ligne, lc.id_produit, lc.quantite, p.stock_actuel, p.nom_produit
      FROM LIGNES_COMMANDE lc
      INNER JOIN PRODUITS p ON lc.id_produit = p.id_produit
      WHERE lc.id_commande = p_id_commande;

  BEGIN
    SAVEPOINT sp_valider_commande;

    -- Récupérer la commande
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
          date_erreur, utilisateur
        ) VALUES (
          seq_error_log.NEXTVAL, v_error_code, v_error_msg,
          'Validation commande - Recherche commande',
          'pkg_gestion_commandes.valider_commande', SYSDATE, USER
        );
        RAISE;
    END;

    IF v_statut_actuel = p_id_statut_target THEN
      RAISE_APPLICATION_ERROR(-20002, 'Commande déjà validée avec le statut #' || p_id_statut_target);
    END IF;

    SELECT COUNT(*) INTO v_ligne_count
    FROM LIGNES_COMMANDE
    WHERE id_commande = p_id_commande;

    IF v_ligne_count = 0 THEN
      RAISE_APPLICATION_ERROR(-20002, 'Commande #' || p_id_commande || ' ne contient aucun article');
    END IF;

    FOR rec_ligne IN cur_lignes LOOP
      v_id_produit := rec_ligne.id_produit;
      v_quantite_demandee := rec_ligne.quantite;
      v_stock_dispo := rec_ligne.stock_actuel;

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
          'pkg_gestion_commandes.valider_commande', SYSDATE, USER
        );
        
        RAISE stock_insuffisant;
      END IF;

      UPDATE PRODUITS
      SET stock_actuel = stock_actuel - v_quantite_demandee,
          date_modification = SYSDATE
      WHERE id_produit = v_id_produit;

      v_montant_total := v_montant_total + (rec_ligne.quantite * ROUND(rec_ligne.id_ligne, 2));

    END LOOP;

    v_montant_tva := ROUND(v_montant_total * 0.20, 2);

    UPDATE COMMANDES
    SET id_statut = p_id_statut_target,
        montant_total = v_montant_total + v_montant_tva,
        montant_tva = v_montant_tva,
        date_modification = SYSDATE
    WHERE id_commande = p_id_commande;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('✓ Commande #' || p_id_commande || ' validée avec succès');

  EXCEPTION
    WHEN stock_insuffisant THEN
      ROLLBACK TO sp_valider_commande;
      DBMS_OUTPUT.PUT_LINE('✗ ERREUR: Stock insuffisant pour cette commande');
      RAISE;

    WHEN OTHERS THEN
      ROLLBACK TO sp_valider_commande;
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
        'Validation commande #' || p_id_commande,
        'pkg_gestion_commandes.valider_commande', SYSDATE, USER
      );
      RAISE;

  END valider_commande;

  -- =========================================================================
  -- IMPLÉMENTATION: ANNULER_COMMANDE
  -- =========================================================================
  PROCEDURE annuler_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE,
    p_raison_annulation IN VARCHAR2 DEFAULT 'Annulation client'
  )
  IS
    v_statut_actuel COMMANDES.id_statut%TYPE;
    v_id_statut_annule STATUTS.id_statut%TYPE;
    v_quantite_restaure NUMBER := 0;
    v_montant_ancien COMMANDES.montant_total%TYPE;
    v_error_code NUMBER;
    v_error_msg VARCHAR2(1000);

    commande_non_annulable EXCEPTION;
    PRAGMA EXCEPTION_INIT(commande_non_annulable, -20003);

    CURSOR cur_lignes_commande IS
      SELECT id_produit, quantite
      FROM LIGNES_COMMANDE
      WHERE id_commande = p_id_commande;

  BEGIN
    SAVEPOINT sp_annuler_commande;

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
          'pkg_gestion_commandes.annuler_commande', SYSDATE, USER
        );
        RAISE;
    END;

    IF v_statut_actuel = 4 THEN
      RAISE_APPLICATION_ERROR(-20003, 'Impossible d''annuler une commande déjà livrée');
    END IF;

    FOR rec_ligne IN cur_lignes_commande LOOP
      UPDATE PRODUITS
      SET stock_actuel = stock_actuel + rec_ligne.quantite,
          date_modification = SYSDATE
      WHERE id_produit = rec_ligne.id_produit;

      v_quantite_restaure := v_quantite_restaure + rec_ligne.quantite;
    END LOOP;

    BEGIN
      SELECT id_statut
      INTO v_id_statut_annule
      FROM STATUTS
      WHERE nom_statut = 'Annulée'
      AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_id_statut_annule := 5;
    END;

    UPDATE COMMANDES
    SET id_statut = v_id_statut_annule,
        montant_total = 0,
        montant_tva = 0,
        frais_livraison = 0,
        notes = SUBSTR(p_raison_annulation, 1, 500),
        date_modification = SYSDATE
    WHERE id_commande = p_id_commande;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('✓ Commande #' || p_id_commande || ' annulée avec succès');

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK TO sp_annuler_commande;
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
        'Annulation commande #' || p_id_commande,
        'pkg_gestion_commandes.annuler_commande', SYSDATE, USER
      );
      RAISE;

  END annuler_commande;

  -- =========================================================================
  -- IMPLÉMENTATION: REAPPROVISIONNER_PRODUIT
  -- =========================================================================
  PROCEDURE reapprovisionner_produit (
    p_id_produit IN PRODUITS.id_produit%TYPE,
    p_quantite IN NUMBER
  )
  IS
    v_nom_produit PRODUITS.nom_produit%TYPE;
    v_stock_ancien PRODUITS.stock_actuel%TYPE;
    v_stock_nouveau PRODUITS.stock_actuel%TYPE;

  BEGIN
    IF p_quantite <= 0 THEN
      RAISE_APPLICATION_ERROR(-20004, 'La quantité doit être positive');
    END IF;

    SELECT nom_produit, stock_actuel
    INTO v_nom_produit, v_stock_ancien
    FROM PRODUITS
    WHERE id_produit = p_id_produit
    FOR UPDATE;

    UPDATE PRODUITS
    SET stock_actuel = stock_actuel + p_quantite,
        date_modification = SYSDATE
    WHERE id_produit = p_id_produit;

    v_stock_nouveau := v_stock_ancien + p_quantite;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('✓ Produit réapprovisionné: ' || v_nom_produit);

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
        'Réapprovisionnement produit #' || p_id_produit,
        'pkg_gestion_commandes.reapprovisionner_produit', SYSDATE, USER
      );
      RAISE;

  END reapprovisionner_produit;

  -- =========================================================================
  -- IMPLÉMENTATION: CREER_COMMANDE
  -- =========================================================================
  FUNCTION creer_commande (
    p_id_client IN CLIENTS.id_client%TYPE
  ) RETURN COMMANDES.id_commande%TYPE
  IS
    v_id_commande COMMANDES.id_commande%TYPE;
    v_id_statut_initial STATUTS.id_statut%TYPE;
    v_client_existe NUMBER;

  BEGIN
    -- Vérifier que le client existe
    SELECT COUNT(*)
    INTO v_client_existe
    FROM CLIENTS
    WHERE id_client = p_id_client
    AND actif = 1;

    IF v_client_existe = 0 THEN
      RAISE_APPLICATION_ERROR(-20005, 'Client #' || p_id_client || ' introuvable ou inactif');
    END IF;

    -- Récupérer le statut initial
    BEGIN
      SELECT id_statut
      INTO v_id_statut_initial
      FROM STATUTS
      WHERE nom_statut = 'En attente'
      AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_id_statut_initial := 1;
    END;

    -- Créer la commande
    v_id_commande := seq_commandes.NEXTVAL;

    INSERT INTO COMMANDES (
      id_commande, id_client, id_statut, date_commande, 
      date_modification, montant_total, montant_tva, frais_livraison
    ) VALUES (
      v_id_commande, p_id_client, v_id_statut_initial, SYSDATE,
      SYSDATE, 0, 0, 0
    );

    COMMIT;

    RETURN v_id_commande;

  EXCEPTION
    WHEN OTHERS THEN
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
        'Création commande client #' || p_id_client,
        'pkg_gestion_commandes.creer_commande', SYSDATE, USER
      );
      RAISE;

  END creer_commande;

  -- =========================================================================
  -- IMPLÉMENTATION: AJOUTER_LIGNE_COMMANDE
  -- =========================================================================
  PROCEDURE ajouter_ligne_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE,
    p_id_produit IN PRODUITS.id_produit%TYPE,
    p_quantite IN NUMBER,
    p_remise IN NUMBER DEFAULT 0
  )
  IS
    v_prix_unitaire PRODUITS.prix_unitaire%TYPE;
    v_montant_ligne LIGNES_COMMANDE.montant_ligne%TYPE;
    v_commande_existe NUMBER;

  BEGIN
    IF p_quantite <= 0 THEN
      RAISE_APPLICATION_ERROR(-20006, 'La quantité doit être positive');
    END IF;

    SELECT COUNT(*)
    INTO v_commande_existe
    FROM COMMANDES
    WHERE id_commande = p_id_commande;

    IF v_commande_existe = 0 THEN
      RAISE_APPLICATION_ERROR(-20005, 'Commande #' || p_id_commande || ' introuvable');
    END IF;

    SELECT prix_unitaire
    INTO v_prix_unitaire
    FROM PRODUITS
    WHERE id_produit = p_id_produit;

    v_montant_ligne := calculer_montant_ligne(p_quantite, v_prix_unitaire, p_remise);

    INSERT INTO LIGNES_COMMANDE (
      id_ligne, id_commande, id_produit, quantite, 
      prix_unitaire_moment, montant_ligne, remise_appliquee
    ) VALUES (
      seq_lignes_commande.NEXTVAL, p_id_commande, p_id_produit, p_quantite,
      v_prix_unitaire, v_montant_ligne, p_remise
    );

    COMMIT;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20005, 'Produit #' || p_id_produit || ' introuvable');
    WHEN OTHERS THEN
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
        'Ajout ligne commande #' || p_id_commande || ' produit #' || p_id_produit,
        'pkg_gestion_commandes.ajouter_ligne_commande', SYSDATE, USER
      );
      RAISE;

  END ajouter_ligne_commande;

  -- =========================================================================
  -- IMPLÉMENTATION: CALCULER_TOTAL_COMMANDE
  -- =========================================================================
  FUNCTION calculer_total_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE
  ) RETURN NUMBER
  IS
    v_montant_ht NUMBER(10, 2) := 0;
    v_montant_tva NUMBER(10, 2);
    v_frais_livraison NUMBER(10, 2) := 0;
    v_montant_ttc NUMBER(10, 2);
    v_ligne_count NUMBER;
    v_taux_tva CONSTANT NUMBER := 0.20;

  BEGIN
    SELECT COUNT(*)
    INTO v_ligne_count
    FROM COMMANDES
    WHERE id_commande = p_id_commande;

    IF v_ligne_count = 0 THEN
      RAISE NO_DATA_FOUND;
    END IF;

    SELECT COALESCE(SUM(montant_ligne), 0)
    INTO v_montant_ht
    FROM LIGNES_COMMANDE
    WHERE id_commande = p_id_commande;

    SELECT COALESCE(frais_livraison, 0)
    INTO v_frais_livraison
    FROM COMMANDES
    WHERE id_commande = p_id_commande;

    v_montant_ht := v_montant_ht + v_frais_livraison;
    v_montant_tva := ROUND(v_montant_ht * v_taux_tva, 2);
    v_montant_ttc := ROUND(v_montant_ht + v_montant_tva, 2);

    RETURN v_montant_ttc;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 0;
    WHEN OTHERS THEN
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
        'Calcul total commande #' || p_id_commande,
        'pkg_gestion_commandes.calculer_total_commande', SYSDATE, USER
      );
      RETURN 0;

  END calculer_total_commande;

  -- =========================================================================
  -- IMPLÉMENTATION: CALCULER_REMISE
  -- =========================================================================
  FUNCTION calculer_remise (
    p_id_client IN CLIENTS.id_client%TYPE,
    p_montant_panier IN NUMBER,
    p_nombre_articles IN NUMBER DEFAULT 1
  ) RETURN NUMBER
  IS
    v_remise_total NUMBER(5, 2) := 0;
    v_remise_fidelite NUMBER(5, 2) := 0;
    v_remise_montant NUMBER(5, 2) := 0;
    v_remise_quantite NUMBER(5, 2) := 0;
    v_remise_vip NUMBER(5, 2) := 0;
    v_nombre_commandes NUMBER;
    v_montant_total_achats NUMBER(10, 2);
    v_client_existe NUMBER;
    v_remise_max CONSTANT NUMBER := 20;

  BEGIN
    SELECT COUNT(*)
    INTO v_client_existe
    FROM CLIENTS
    WHERE id_client = p_id_client
    AND actif = 1;

    IF v_client_existe = 0 THEN
      RETURN 0;
    END IF;

    BEGIN
      SELECT COUNT(*)
      INTO v_nombre_commandes
      FROM COMMANDES
      WHERE id_client = p_id_client
      AND id_statut IN (2, 3, 4);

      v_remise_fidelite := LEAST((v_nombre_commandes * 0.5), 5);
    EXCEPTION
      WHEN OTHERS THEN
        v_remise_fidelite := 0;
    END;

    IF p_montant_panier > 10000 THEN
      v_remise_montant := 5;
    ELSIF p_montant_panier > 5000 THEN
      v_remise_montant := 2;
    ELSE
      v_remise_montant := 0;
    END IF;

    IF p_nombre_articles > 5 THEN
      v_remise_quantite := 1;
    ELSE
      v_remise_quantite := 0;
    END IF;

    BEGIN
      SELECT COALESCE(SUM(montant_total), 0)
      INTO v_montant_total_achats
      FROM COMMANDES
      WHERE id_client = p_id_client
      AND id_statut IN (2, 3, 4);

      IF v_montant_total_achats > 50000 THEN
        v_remise_vip := 10;
      ELSE
        v_remise_vip := 0;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        v_remise_vip := 0;
    END;

    IF v_remise_vip > 0 THEN
      v_remise_total := v_remise_vip;
    ELSE
      v_remise_total := v_remise_fidelite + v_remise_montant + v_remise_quantite;
    END IF;

    v_remise_total := LEAST(v_remise_total, v_remise_max);

    RETURN ROUND(v_remise_total, 2);

  EXCEPTION
    WHEN OTHERS THEN
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
        'Calcul remise client #' || p_id_client,
        'pkg_gestion_commandes.calculer_remise', SYSDATE, USER
      );
      RETURN 0;

  END calculer_remise;

  -- =========================================================================
  -- IMPLÉMENTATION: DISPONIBILITE_PRODUIT
  -- =========================================================================
  FUNCTION disponibilite_produit (
    p_id_produit IN PRODUITS.id_produit%TYPE
  ) RETURN VARCHAR2
  IS
    v_stock_actuel PRODUITS.stock_actuel%TYPE;
    v_stock_minimum PRODUITS.stock_minimum%TYPE;
    v_nom_produit PRODUITS.nom_produit%TYPE;
    v_disponibilite VARCHAR2(255);

  BEGIN
    SELECT nom_produit, stock_actuel, stock_minimum
    INTO v_nom_produit, v_stock_actuel, v_stock_minimum
    FROM PRODUITS
    WHERE id_produit = p_id_produit
    AND actif = 1;

    IF v_stock_actuel > (v_stock_minimum * 2) THEN
      v_disponibilite := 'En stock - Livraison en 1-2 jours';
    ELSIF v_stock_actuel > v_stock_minimum THEN
      v_disponibilite := 'En stock limité - Livraison en 3-5 jours';
    ELSIF v_stock_actuel > 0 THEN
      v_disponibilite := 'Stock faible (' || v_stock_actuel || ' unités) - Livraison en 7-10 jours';
    ELSE
      v_disponibilite := 'Rupture de stock - Réapprovisionnement prévu dans 2-3 semaines';
    END IF;

    RETURN v_disponibilite;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 'Produit introuvable ou inactif';
    WHEN OTHERS THEN
      INSERT INTO ERROR_LOG (
        id_error, code_erreur, message_erreur, contexte, nom_procedure,
        date_erreur, utilisateur
      ) VALUES (
        seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
        'Vérification disponibilité produit #' || p_id_produit,
        'pkg_gestion_commandes.disponibilite_produit', SYSDATE, USER
      );
      RETURN 'Erreur lors de la vérification';

  END disponibilite_produit;

  -- =========================================================================
  -- IMPLÉMENTATION: CALCULER_MONTANT_LIGNE
  -- =========================================================================
  FUNCTION calculer_montant_ligne (
    p_quantite IN NUMBER,
    p_prix_unitaire IN NUMBER,
    p_remise_pourcent IN NUMBER DEFAULT 0
  ) RETURN NUMBER
  IS
    v_montant_brut NUMBER(10, 2);
    v_montant_remise NUMBER(10, 2);
    v_montant_net NUMBER(10, 2);

  BEGIN
    IF p_quantite <= 0 OR p_prix_unitaire <= 0 THEN
      RETURN 0;
    END IF;

    v_montant_brut := p_quantite * p_prix_unitaire;

    IF p_remise_pourcent > 0 AND p_remise_pourcent <= 100 THEN
      v_montant_remise := ROUND(v_montant_brut * (p_remise_pourcent / 100), 2);
      v_montant_net := ROUND(v_montant_brut - v_montant_remise, 2);
    ELSE
      v_montant_net := ROUND(v_montant_brut, 2);
    END IF;

    RETURN v_montant_net;

  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;

  END calculer_montant_ligne;

  -- =========================================================================
  -- IMPLÉMENTATION: OBTENIR_STATUT_COMMANDE
  -- =========================================================================
  FUNCTION obtenir_statut_commande (
    p_id_commande IN COMMANDES.id_commande%TYPE
  ) RETURN VARCHAR2
  IS
    v_nom_statut STATUTS.nom_statut%TYPE;

  BEGIN
    SELECT s.nom_statut
    INTO v_nom_statut
    FROM COMMANDES c
    INNER JOIN STATUTS s ON c.id_statut = s.id_statut
    WHERE c.id_commande = p_id_commande;

    RETURN v_nom_statut;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 'Commande introuvable';
    WHEN OTHERS THEN
      RETURN 'Erreur';

  END obtenir_statut_commande;

  -- =========================================================================
  -- IMPLÉMENTATION: NOMBRE_COMMANDES_CLIENT
  -- =========================================================================
  FUNCTION nombre_commandes_client (
    p_id_client IN CLIENTS.id_client%TYPE,
    p_statut_filtre IN STATUTS.id_statut%TYPE DEFAULT NULL
  ) RETURN NUMBER
  IS
    v_nombre NUMBER;

  BEGIN
    IF p_statut_filtre IS NULL THEN
      SELECT COUNT(*)
      INTO v_nombre
      FROM COMMANDES
      WHERE id_client = p_id_client;
    ELSE
      SELECT COUNT(*)
      INTO v_nombre
      FROM COMMANDES
      WHERE id_client = p_id_client
      AND id_statut = p_statut_filtre;
    END IF;

    RETURN v_nombre;

  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;

  END nombre_commandes_client;

END pkg_gestion_commandes;
/

-- ============================================================================
-- AFFICHAGE DE LA CONFIRMATION
-- ============================================================================
PROMPT ========================================
PROMPT Package pkg_gestion_commandes créé
PROMPT ========================================
PROMPT
PROMPT Spécification:
PROMPT   - 3 Procédures
PROMPT   - 7 Fonctions
PROMPT
PROMPT Procédures:
PROMPT   1. valider_commande
PROMPT   2. annuler_commande
PROMPT   3. reapprovisionner_produit
PROMPT
PROMPT Fonctions:
PROMPT   1. creer_commande
PROMPT   2. ajouter_ligne_commande
PROMPT   3. calculer_total_commande
PROMPT   4. calculer_remise
PROMPT   5. disponibilite_produit
PROMPT   6. calculer_montant_ligne
PROMPT   7. obtenir_statut_commande
PROMPT   8. nombre_commandes_client
PROMPT
PROMPT Utilisation:
PROMPT   EXEC pkg_gestion_commandes.valider_commande(1, 2);
PROMPT   SELECT pkg_gestion_commandes.calculer_total_commande(1);
PROMPT
PROMPT ========================================
