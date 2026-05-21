-- ============================================================================
-- PROJET E-COMMERCE ORACLE - INDICES ET SYNONYMES
-- Création des indexes B-TREE, BITMAP, fonctionnels et synonymes
-- ============================================================================

-- ============================================================================
-- 1. INDEX B-TREE SUR LE EMAIL DES CLIENTS
-- Description: Index standard pour recherches égalité et plages
-- Justification: Email est fréquemment utilisé en WHERE et UNIQUE constraint
-- Cardinalité: Haute (chaque email unique)
-- ============================================================================
CREATE INDEX idx_clients_email_btree ON CLIENTS(email);

-- ============================================================================
-- 2. INDEX BITMAP SUR LE STATUT DES COMMANDES
-- Description: Index bitmap pour les colonnes à faible cardinalité
-- Justification: Statut a peu de valeurs distinctes (5-10 max: En attente, Confirmée, Expédiée, etc.)
--                Utilisé fréquemment dans les filtres et rapports
--                Faible fréquence de mise à jour (infrequent DML)
-- Cardinalité: Basse (max ~10 valeurs distinctes)
-- ============================================================================
CREATE BITMAP INDEX idx_commandes_statut_bitmap ON COMMANDES(id_statut);

-- ============================================================================
-- 3. INDEX BITMAP SUR LE STATUT ACTIF DES CLIENTS
-- Description: Index bitmap pour la colonne actif (0 ou 1)
-- Justification: Colonne binaire très basse cardinalité (2 valeurs seulement)
--                Utilisée dans presque chaque query WHERE pour les clients actifs
--                Peu de modifications (client reste actif la majorité du temps)
-- Cardinalité: Très basse (2 valeurs: 0, 1)
-- ============================================================================
CREATE BITMAP INDEX idx_clients_actif_bitmap ON CLIENTS(actif);

-- ============================================================================
-- 4. INDEX BITMAP SUR LE STATUT ACTIF DES PRODUITS
-- Description: Index bitmap pour filtrer les produits inactifs
-- Justification: Colonne binaire avec basse cardinalité
--                Filtre systématique sur produits actifs
--                Les archivages sont rares (peu de mises à jour)
-- Cardinalité: Très basse (2 valeurs: 0, 1)
-- ============================================================================
CREATE BITMAP INDEX idx_produits_actif_bitmap ON PRODUITS(actif);

-- ============================================================================
-- 5. INDEX FONCTIONNEL SUR UPPER(NOM) DES CLIENTS
-- Description: Index utilisant une fonction pour recherches insensibles à la casse
-- Justification: Les recherches clients par nom sont usuellement insensibles à la casse
--                Améliore les requêtes du type: WHERE UPPER(nom) = UPPER(:param)
--                Évite les appels de fonction sur chaque ligne
-- ============================================================================
CREATE INDEX idx_clients_nom_upper ON CLIENTS(UPPER(nom));

-- ============================================================================
-- 6. INDEX FONCTIONNEL SUR UPPER(PRENOM) DES CLIENTS
-- Description: Index fonctionnel pour recherches par prénom
-- Justification: Similaire au nom, les recherches par prénom peuvent être insensibles à la casse
-- ============================================================================
CREATE INDEX idx_clients_prenom_upper ON CLIENTS(UPPER(prenom));

-- ============================================================================
-- 7. INDEX FONCTIONNEL SUR UPPER(NOM_PRODUIT)
-- Description: Index pour recherches produits insensibles à la casse
-- Justification: Les clients recherchent des produits par nom sans se soucier de la casse
--                Améliore les performances du moteur de recherche e-commerce
-- ============================================================================
CREATE INDEX idx_produits_nom_upper ON PRODUITS(UPPER(nom_produit));

-- ============================================================================
-- 8. INDEX COMPOSITE SUR COMMANDES (CLIENT + STATUT + DATE)
-- Description: Index multi-colonnes pour requêtes courantes
-- Justification: Requête type: Commandes d'un client dans un intervalle de dates avec un statut
-- ============================================================================
CREATE INDEX idx_commandes_client_statut_date 
  ON COMMANDES(id_client, id_statut, date_commande);

-- ============================================================================
-- 9. INDEX COMPOSITE SUR LIGNES_COMMANDE (COMMANDE + PRODUIT)
-- Description: Index pour les jointures fréquentes
-- Justification: Améliore les requêtes d'analyse du contenu des commandes
-- ============================================================================
CREATE INDEX idx_lignes_commande_composite 
  ON LIGNES_COMMANDE(id_commande, id_product); -- (Attention: assure-toi que la colonne s'appelle bien id_product selon ta création de table)

-- ============================================================================
-- 10. MISE À JOUR DES STATISTIQUES POUR TOUS LES INDICES
-- Description: L'optimiseur Oracle utilise ces stats pour les décisions d'exécution
-- Important: À exécuter après insertion de données de test
-- ============================================================================
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'CLIENTS');
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'PRODUITS');
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'COMMANDES');
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'LIGNES_COMMANDE');
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'CATEGORIES');
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'STATUTS');
  DBMS_STATS.GATHER_TABLE_STATS('admin_ecommerce', 'ROOLES');
END;
/

-- ============================================================================
-- 11. SYNONYME PUBLIC POUR LA TABLE PRODUITS
-- Description: Permet aux autres utilisateurs d'accéder à la table sans schéma
-- Syntaxe d'utilisation: SELECT * FROM produits; (au lieu de admin_ecommerce.produits)
-- ============================================================================
CREATE PUBLIC SYNONYM produits FOR admin_ecommerce.PRODUITS;

-- ============================================================================
-- 12. SYNONYME PUBLIC POUR LA TABLE CLIENTS
-- Description: Accès simplifié à la table des clients
-- ============================================================================
CREATE PUBLIC SYNONYM clients FOR admin_ecommerce.CLIENTS;

-- ============================================================================
-- 13. SYNONYME PUBLIC POUR LA TABLE COMMANDES
-- Description: Accès simplifié aux commandes
-- ============================================================================
CREATE PUBLIC SYNONYM commandes FOR admin_ecommerce.COMMANDES;

-- ============================================================================
-- 14. SYNONYME PRIVÉ POUR LA TABLE AUDIT_LOG
-- Description: Accessible uniquement par admin_ecommerce pour des raisons de sécurité
-- ============================================================================
CREATE SYNONYM audit_log_priv FOR admin_ecommerce.AUDIT_LOG;

-- ============================================================================
-- 15. SYNONYME PRIVÉ POUR LA TABLE ERROR_LOG
-- Description: Accessible uniquement par admin_ecommerce pour diagnostics
-- ============================================================================
CREATE SYNONYM error_log_priv FOR admin_ecommerce.ERROR_LOG;

-- ============================================================================
-- VÉRIFICATION DES INDICES ET SYNONYMES CRÉÉS
-- ============================================================================
PROMPT ========================================
PROMPT Tous les indices et synonymes crees avec succes
PROMPT ========================================
PROMPT
PROMPT INDICES B-TREE (Recherche egalite et plages):
PROMPT - idx_clients_email_btree (Email clients - Haute cardinalite)
PROMPT
PROMPT INDICES BITMAP (Faible cardinalite, peu de mises a jour):
PROMPT - idx_commandes_statut_bitmap (Statut commandes - 5-10 valeurs)
PROMPT - idx_clients_actif_bitmap (Clients actifs - 2 valeurs)
PROMPT - idx_produits_actif_bitmap (Produits actifs - 2 valeurs)
PROMPT
PROMPT INDICES FONCTIONNELS (Recherches insensibles a la casse):
PROMPT - idx_clients_nom_upper (UPPER(nom) clients)
PROMPT - idx_clients_prenom_upper (UPPER(prenom) clients)
PROMPT - idx_produits_nom_upper (UPPER(nom_produit))
PROMPT
PROMPT INDICES COMPOSITES (Multi-colonnes):
PROMPT - idx_commandes_client_statut_date (Client + Statut + Date)
PROMPT - idx_lignes_commande_composite (Commande + Produit)
PROMPT
PROMPT SYNONYMES PUBLICS:
PROMPT - produits (Table PRODUITS - admin_ecommerce.PRODUITS)
PROMPT - clients (Table CLIENTS - admin_ecommerce.CLIENTS)
PROMPT - commandes (Table COMMANDES - admin_ecommerce.COMMANDES)
PROMPT
PROMPT SYNONYMES PRIVÉS (Admin uniquement):
PROMPT - audit_log_priv (Acces aux audit logs)
PROMPT - error_log_priv (Acces aux error logs)
PROMPT
PROMPT ========================================
PROMPT
PROMPT UTILISATION:
PROMPT 1. Les index BITMAP ameliorent les performances sur faible cardinalite
PROMPT 2. Les index fonctionnels optimisent les WHERE UPPER(...) sans appel fonction
PROMPT 3. Les synonymes simplifient les requetes multi-utilisateurs
PROMPT 4. Les stats sont essentielles pour l'optimiseur Oracle
PROMPT
PROMPT ========================================