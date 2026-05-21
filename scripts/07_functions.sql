-- ============================================================================
-- PROJET E-COMMERCE ORACLE - FONCTIONS
-- Fonctions PL/SQL pour calculs critiques de l'e-commerce
-- ============================================================================

-- ============================================================================
-- 1. FONCTION : CALCULER_TOTAL_COMMANDE
-- Description: Calcule le montant total d'une commande (HT + TVA)
-- Paramètres:
--   p_id_commande: Identifiant de la commande
-- Retour: COMMANDES.montant_total%TYPE (Montant TTC)
-- Exceptions: NO_DATA_FOUND si la commande n'existe pas
-- ============================================================================
CREATE OR REPLACE FUNCTION calculer_total_commande (
  p_id_commande IN COMMANDES.id_commande%TYPE
) RETURN NUMBER
IS
  v_montant_ht NUMBER(10, 2) := 0;
  v_montant_tva NUMBER(10, 2);
  v_frais_livraison NUMBER(10, 2) := 0;
  v_montant_ttc NUMBER(10, 2);
  v_ligne_count NUMBER;
  v_taux_tva CONSTANT NUMBER := 0.20;  -- TVA à 20%

BEGIN
  -- Vérifier que la commande existe
  SELECT COUNT(*)
  INTO v_ligne_count
  FROM COMMANDES
  WHERE id_commande = p_id_commande;

  IF v_ligne_count = 0 THEN
    RAISE NO_DATA_FOUND;
  END IF;

  -- Calculer le montant HT (somme des lignes)
  SELECT COALESCE(SUM(montant_ligne), 0)
  INTO v_montant_ht
  FROM LIGNES_COMMANDE
  WHERE id_commande = p_id_commande;

  -- Récupérer les frais de livraison
  SELECT COALESCE(frais_livraison, 0)
  INTO v_frais_livraison
  FROM COMMANDES
  WHERE id_commande = p_id_commande;

  -- Calculer le montant HT total (articles + livraison)
  v_montant_ht := v_montant_ht + v_frais_livraison;

  -- Calculer la TVA (20% sur le montant HT)
  v_montant_tva := ROUND(v_montant_ht * v_taux_tva, 2);

  -- Calculer le montant TTC
  v_montant_ttc := ROUND(v_montant_ht + v_montant_tva, 2);

  -- Retourner le montant TTC
  RETURN v_montant_ttc;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    -- Retourner 0 si la commande n'existe pas au lieu de lever une exception
    RETURN 0;

  WHEN OTHERS THEN
    -- Log l'erreur
    INSERT INTO ERROR_LOG (
      id_error, code_erreur, message_erreur, contexte, nom_procedure,
      date_erreur, utilisateur
    ) VALUES (
      seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
      'Calcul total commande #' || p_id_commande,
      'calculer_total_commande', SYSDATE, USER
    );
    RAISE;

END calculer_total_commande;
/

-- ============================================================================
-- 2. FONCTION : CALCULER_REMISE
-- Description: Calcule une remise intelligente basée sur les règles métier
-- Règles de remise:
--   1. Fidélité client: +0.5% par commande antérieure (max 5%)
--   2. Montant panier: +2% si montant > 5000 MAD, +5% si > 10000 MAD
--   3. Promo quantité: +1% si nombre articles > 5
--   4. Client VIP: +10% (basé sur montant total dépensé > 50000 MAD)
--
-- Paramètres:
--   p_id_client: Identifiant du client
--   p_montant_panier: Montant HT avant remise
--   p_nombre_articles: Nombre d'articles dans le panier
-- Retour: Pourcentage de remise (0-20)
-- ============================================================================
CREATE OR REPLACE FUNCTION calculer_remise (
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
  v_remise_max CONSTANT NUMBER := 20;  -- Remise maximale: 20%

BEGIN
  -- Vérifier que le client existe
  SELECT COUNT(*)
  INTO v_client_existe
  FROM CLIENTS
  WHERE id_client = p_id_client
  AND actif = 1;

  IF v_client_existe = 0 THEN
    RETURN 0;
  END IF;

  -- RÈGLE 1: Remise fidélité basée sur le nombre de commandes antérieures
  -- 0.5% par commande (max 5%)
  BEGIN
    SELECT COUNT(*)
    INTO v_nombre_commandes
    FROM COMMANDES
    WHERE id_client = p_id_client
    AND id_statut IN (2, 3, 4);  -- Confirmée, Expédiée, Livrée

    -- Calculer remise fidelité: 0.5% par commande, plafonnée à 5%
    v_remise_fidelite := LEAST((v_nombre_commandes * 0.5), 5);

  EXCEPTION
    WHEN OTHERS THEN
      v_remise_fidelite := 0;
  END;

  -- RÈGLE 2: Remise basée sur le montant du panier
  -- +2% si > 5000 MAD, +5% si > 10000 MAD
  IF p_montant_panier > 10000 THEN
    v_remise_montant := 5;
  ELSIF p_montant_panier > 5000 THEN
    v_remise_montant := 2;
  ELSE
    v_remise_montant := 0;
  END IF;

  -- RÈGLE 3: Remise quantité (bonus commande importante)
  -- +1% si nombre d'articles > 5
  IF p_nombre_articles > 5 THEN
    v_remise_quantite := 1;
  ELSE
    v_remise_quantite := 0;
  END IF;

  -- RÈGLE 4: Statut VIP client (montant total dépensé > 50000 MAD)
  -- +10% pour les clients VIP (cumul fidélité + montant + quantité)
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

  -- Calculer la remise totale (si VIP, remise VIP seule, sinon cumul des autres)
  IF v_remise_vip > 0 THEN
    v_remise_total := v_remise_vip;
  ELSE
    v_remise_total := v_remise_fidelite + v_remise_montant + v_remise_quantite;
  END IF;

  -- Plafonner à 20% maximum
  v_remise_total := LEAST(v_remise_total, v_remise_max);

  -- Retourner la remise arrondie à 2 décimales
  RETURN ROUND(v_remise_total, 2);

EXCEPTION
  WHEN OTHERS THEN
    INSERT INTO ERROR_LOG (
      id_error, code_erreur, message_erreur, contexte, nom_procedure,
      date_erreur, utilisateur
    ) VALUES (
      seq_error_log.NEXTVAL, SQLCODE, SQLERRM,
      'Calcul remise client #' || p_id_client,
      'calculer_remise', SYSDATE, USER
    );
    RETURN 0;

END calculer_remise;
/

-- ============================================================================
-- 3. FONCTION : DISPONIBILITE_PRODUIT
-- Description: Détermine la disponibilité d'un produit et sa date de livraison
-- Retour: Chaîne contenant le statut et la date estimée
-- ============================================================================
CREATE OR REPLACE FUNCTION disponibilite_produit (
  p_id_produit IN PRODUITS.id_produit%TYPE
) RETURN VARCHAR2
IS
  v_stock_actuel PRODUITS.stock_actuel%TYPE;
  v_stock_minimum PRODUITS.stock_minimum%TYPE;
  v_nom_produit PRODUITS.nom_produit%TYPE;
  v_disponibilite VARCHAR2(255);
  v_delai_livraison NUMBER := 0;

BEGIN
  -- Récupérer les informations du produit
  SELECT nom_produit, stock_actuel, stock_minimum
  INTO v_nom_produit, v_stock_actuel, v_stock_minimum
  FROM PRODUITS
  WHERE id_produit = p_id_produit
  AND actif = 1;

  -- Déterminer la disponibilité
  IF v_stock_actuel > (v_stock_minimum * 2) THEN
    -- Stock abondant: livraison rapide (1-2 jours)
    v_delai_livraison := 2;
    v_disponibilite := 'En stock - Livraison en 1-2 jours';
    
  ELSIF v_stock_actuel > v_stock_minimum THEN
    -- Stock normal: livraison standard (3-5 jours)
    v_delai_livraison := 5;
    v_disponibilite := 'En stock limité - Livraison en 3-5 jours';
    
  ELSIF v_stock_actuel > 0 THEN
    -- Stock faible: délai plus long (7-10 jours)
    v_delai_livraison := 10;
    v_disponibilite := 'Stock faible (' || v_stock_actuel || ' unités) - Livraison en 7-10 jours';
    
  ELSE
    -- Rupture de stock: réapprovisionnement (14-21 jours)
    v_delai_livraison := 21;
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
      'disponibilite_produit', SYSDATE, USER
    );
    RETURN 'Erreur lors de la vérification de disponibilité';

END disponibilite_produit;
/

-- ============================================================================
-- 4. FONCTION : CALCULER_MONTANT_LIGNE
-- Description: Calcule le montant d'une ligne de commande après remise
-- Paramètres:
--   p_quantite: Quantité commandée
--   p_prix_unitaire: Prix unitaire
--   p_remise_pourcent: Pourcentage de remise (0-100)
-- Retour: Montant de la ligne HT
-- ============================================================================
CREATE OR REPLACE FUNCTION calculer_montant_ligne (
  p_quantite IN NUMBER,
  p_prix_unitaire IN NUMBER,
  p_remise_pourcent IN NUMBER DEFAULT 0
) RETURN NUMBER
IS
  v_montant_brut NUMBER(10, 2);
  v_montant_remise NUMBER(10, 2);
  v_montant_net NUMBER(10, 2);

BEGIN
  -- Validation des paramètres
  IF p_quantite <= 0 OR p_prix_unitaire <= 0 THEN
    RETURN 0;
  END IF;

  -- Calculer le montant brut (quantité × prix unitaire)
  v_montant_brut := p_quantite * p_prix_unitaire;

  -- Calculer le montant remise si applicable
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
/

-- ============================================================================
-- AFFICHAGE DE LA CONFIRMATION
-- ============================================================================
PROMPT ========================================
PROMPT Fonctions créées avec succès
PROMPT ========================================
PROMPT Fonctions:
PROMPT
PROMPT 1. calculer_total_commande(p_id_commande)
PROMPT    - Calcule montant TTC (HT + TVA 20%)
PROMPT    - Inclut frais livraison
PROMPT    - Retour: NUMBER (Montant TTC)
PROMPT
PROMPT 2. calculer_remise(p_id_client, p_montant_panier, p_nombre_articles)
PROMPT    - Règle 1: Fidélité +0.5% par commande (max 5%)
PROMPT    - Règle 2: Montant +2% (>5000), +5% (>10000)
PROMPT    - Règle 3: Quantité +1% (>5 articles)
PROMPT    - Règle 4: VIP +10% (montant dépensé >50000)
PROMPT    - Retour: Pourcentage remise (0-20%)
PROMPT
PROMPT 3. disponibilite_produit(p_id_produit)
PROMPT    - Évalue stock et date livraison estimée
PROMPT    - Retour: Texte descriptif
PROMPT
PROMPT 4. calculer_montant_ligne(p_quantite, p_prix, p_remise%)
PROMPT    - Calcule montant ligne après remise
PROMPT    - Retour: NUMBER (Montant HT)
PROMPT
PROMPT ========================================
