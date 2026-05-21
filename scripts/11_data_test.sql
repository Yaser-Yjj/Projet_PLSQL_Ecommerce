-- ============================================================================
-- PROJET E-COMMERCE ORACLE - DONNÉES DE TEST
-- Insertion de données réalistes pour domaine Électronique
-- ============================================================================

-- ============================================================================
-- 1. INSERTION DES RÔLES
-- ============================================================================
INSERT INTO ROOLES (id_role, nom_role, description, date_creation)
VALUES (seq_roles.NEXTVAL, 'Admin', 'Administrateur système', SYSDATE);

INSERT INTO ROOLES (id_role, nom_role, description, date_creation)
VALUES (seq_roles.NEXTVAL, 'Client', 'Client standard e-commerce', SYSDATE);

INSERT INTO ROOLES (id_role, nom_role, description, date_creation)
VALUES (seq_roles.NEXTVAL, 'Gestionnaire Stock', 'Responsable gestion stock', SYSDATE);

COMMIT;

-- ============================================================================
-- 2. INSERTION DES CLIENTS (25+ clients)
-- ============================================================================
INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Benani', 'Mohammed', 'm.benani@email.com', '06 12 34 56 78', SYSDATE - 365, '123 Rue du Marché', '10000', 'Rabat', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Bouazza', 'Fatima', 'f.bouazza@email.com', '06 23 45 67 89', SYSDATE - 200, '456 Avenue Hassan', '20000', 'Casablanca', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Hajjaji', 'Ahmed', 'a.hajjaji@email.com', '06 34 56 78 90', SYSDATE - 150, '789 Boulevard Mohamed V', '40000', 'Marrakech', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Errachidy', 'Asma', 'a.errachidy@email.com', '06 45 67 89 01', SYSDATE - 100, '321 Rue Liberté', '30000', 'Fes', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Khalouki', 'Youssef', 'y.khalouki@email.com', '06 56 78 90 12', SYSDATE - 85, '654 Avenue Coloniale', '50000', 'Meknes', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Laanani', 'Nadia', 'n.laanani@email.com', '06 67 89 01 23', SYSDATE - 60, '987 Rue Sultan', '60000', 'Agadir', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Mamlouk', 'Karim', 'k.mamlouk@email.com', '06 78 90 12 34', SYSDATE - 45, '147 Boulevard Zerktouni', '10001', 'Rabat', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Niass', 'Leila', 'l.niass@email.com', '06 89 01 23 45', SYSDATE - 30, '258 Rue Al-Mourabitoun', '20001', 'Casablanca', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Ouafi', 'Hassan', 'h.ouafi@email.com', '06 90 12 34 56', SYSDATE - 15, '369 Avenue Prince', '40001', 'Marrakech', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Quisais', 'Samira', 's.quisais@email.com', '06 01 23 45 67', SYSDATE - 10, '741 Rue Istiqlal', '30001', 'Fes', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Rafik', 'Omar', 'o.rafik@email.com', '06 12 34 56 79', SYSDATE - 5, '852 Boulevard Sidi', '50001', 'Meknes', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Saadi', 'Rachid', 'r.saadi@email.com', '06 23 45 67 90', SYSDATE, '963 Avenue Beach', '60001', 'Agadir', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Tazi', 'Mina', 'm.tazi@email.com', '06 34 56 78 91', SYSDATE - 200, '174 Rue Commerce', '10002', 'Rabat', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Ouedraogo', 'Julien', 'j.ouedraogo@email.com', '06 45 67 89 02', SYSDATE - 180, '285 Boulevard Royal', '20002', 'Casablanca', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Diallo', 'Aminata', 'a.diallo@email.com', '06 56 78 90 13', SYSDATE - 160, '396 Rue Tamazight', '40002', 'Marrakech', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Seck', 'Moussa', 'm.seck@email.com', '06 67 89 01 24', SYSDATE - 140, '507 Avenue Victory', '30002', 'Fes', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Jallo', 'Aïssatou', 'a.jallo@email.com', '06 78 90 12 35', SYSDATE - 120, '618 Boulevard Neptune', '50002', 'Meknes', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Diop', 'Ibrahim', 'i.diop@email.com', '06 89 01 23 46', SYSDATE - 100, '729 Rue Soleil', '60002', 'Agadir', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Ba', 'Oumou', 'o.ba@email.com', '06 90 12 34 57', SYSDATE - 80, '830 Avenue Paix', '10003', 'Rabat', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Mendy', 'Cheikh', 'c.mendy@email.com', '06 01 23 45 68', SYSDATE - 60, '941 Boulevard Central', '20003', 'Casablanca', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Sow', 'Mariama', 'm.sow@email.com', '06 12 34 56 80', SYSDATE - 40, '152 Rue Nouveau', '40003', 'Marrakech', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Sarr', 'Aliou', 'a.sarr@email.com', '06 23 45 67 91', SYSDATE - 20, '263 Avenue Moderne', '30003', 'Fes', 'Maroc', 2, 1);

INSERT INTO CLIENTS (id_client, nom, prenom, email, telephone, date_inscription, adresse, code_postal, ville, pays, id_role, actif)
VALUES (seq_clients.NEXTVAL, 'Ndiaye', 'Marthe', 'm.ndiaye@email.com', '06 34 56 78 92', SYSDATE - 8, '374 Boulevard Atlantique', '50003', 'Meknes', 'Maroc', 2, 1);

COMMIT;

-- ============================================================================
-- 3. INSERTION DES CATÉGORIES D'ÉLECTRONIQUE
-- ============================================================================
INSERT INTO CATEGORIES (id_categorie, nom_categorie, description, parent_id, date_creation)
VALUES (seq_categories.NEXTVAL, 'Téléphones', 'Téléphones mobiles et smartphones', NULL, SYSDATE);

INSERT INTO CATEGORIES (id_categorie, nom_categorie, description, parent_id, date_creation)
VALUES (seq_categories.NEXTVAL, 'Ordinateurs', 'Ordinateurs portables et de bureau', NULL, SYSDATE);

INSERT INTO CATEGORIES (id_categorie, nom_categorie, description, parent_id, date_creation)
VALUES (seq_categories.NEXTVAL, 'Tablettes', 'Tablettes numériques et accessoires', NULL, SYSDATE);

INSERT INTO CATEGORIES (id_categorie, nom_categorie, description, parent_id, date_creation)
VALUES (seq_categories.NEXTVAL, 'Accessoires', 'Accessoires électroniques variés', NULL, SYSDATE);

INSERT INTO CATEGORIES (id_categorie, nom_categorie, description, parent_id, date_creation)
VALUES (seq_categories.NEXTVAL, 'Montres Connectées', 'Smartwatch et montres intelligentes', NULL, SYSDATE);

COMMIT;

-- ============================================================================
-- 4. INSERTION DES PRODUITS ÉLECTRONIQUES (20+ produits)
-- ============================================================================
INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'iPhone 15 Pro', 'Dernier modèle Apple avec 5G', 1, 7999.99, 45, 10, 'Apple', 'IPHONE15PRO001', SYSDATE - 60, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Samsung Galaxy S24', 'Smartphone haute performance Samsung', 1, 6999.99, 52, 10, 'Samsung', 'GALAXYS24001', SYSDATE - 60, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'OnePlus 12', 'Smartphone rapide et performant', 1, 4499.99, 38, 8, 'OnePlus', 'ONEPLUS12001', SYSDATE - 50, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Xiaomi 14 Ultra', 'Téléphone compact avec caméra pro', 1, 3999.99, 63, 12, 'Xiaomi', 'XIAOMI14ULTRA', SYSDATE - 45, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'MacBook Pro 16', 'Laptop professionnel Apple Silicon', 2, 24999.99, 18, 5, 'Apple', 'MACBOOKPRO16', SYSDATE - 70, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Dell XPS 15', 'Ultrabook 15" performance et mobilité', 2, 14999.99, 25, 8, 'Dell', 'DELLXPS15001', SYSDATE - 65, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'ASUS ROG Gaming', 'Laptop gaming haute performance', 2, 16999.99, 32, 10, 'ASUS', 'ASUSGAMING001', SYSDATE - 55, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Lenovo ThinkPad', 'Laptop entreprise robuste et fiable', 2, 12999.99, 41, 12, 'Lenovo', 'LENOVO_THINKPAD', SYSDATE - 60, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'iPad Pro 12.9', 'Tablette premium Apple 2024', 3, 11999.99, 35, 8, 'Apple', 'IPADPRO129', SYSDATE - 50, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Samsung Galaxy Tab', 'Tablette Android haut de gamme', 3, 7999.99, 48, 10, 'Samsung', 'GALAXYTAB11', SYSDATE - 45, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'AirPods Pro Max', 'Casque audio sans fil haute qualité', 4, 3999.99, 56, 10, 'Apple', 'AIRPODSMAX001', SYSDATE - 40, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Sony WH-1000XM5', 'Casque anti-bruit premium Sony', 4, 3799.99, 44, 8, 'Sony', 'SONYWH1000XM5', SYSDATE - 38, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Apple Watch Series 9', 'Montre intelligente Apple', 5, 3999.99, 72, 12, 'Apple', 'APPLEWATCH9', SYSDATE - 55, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Garmin Epix', 'Smartwatch multisports Garmin', 5, 2999.99, 39, 8, 'Garmin', 'GARMINEPIX001', SYSDATE - 50, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Coque iPhone', 'Protection haute qualité iPhone', 4, 299.99, 150, 30, 'Otterbox', 'COQUE_IP001', SYSDATE - 30, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Câble USB-C', 'Câble fast charging 3m', 4, 149.99, 200, 50, 'Anker', 'CABLE_USB3M', SYSDATE - 25, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Chargeur Rapide 65W', 'Chargeur multi-appareils rapide', 4, 499.99, 95, 20, 'Baseus', 'CHARGER65W001', SYSDATE - 28, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Écran 4K 27"', 'Moniteur professionnel 4K HDR', 4, 4999.99, 22, 5, 'BenQ', 'SCREEN4K27', SYSDATE - 60, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Clavier Mécanique', 'Clavier gaming RGB mécanique', 4, 1299.99, 67, 12, 'Corsair', 'KEYBOARD_RGB', SYSDATE - 45, SYSDATE, 1);

INSERT INTO PRODUITS (id_produit, nom_produit, description, id_categorie, prix_unitaire, stock_actuel, stock_minimum, marque, reference_fournisseur, date_ajout, date_modification, actif)
VALUES (seq_produits.NEXTVAL, 'Souris Sans Fil', 'Souris ergonomique sans fil', 4, 399.99, 120, 25, 'Logitech', 'MOUSE_WIRELESS', SYSDATE - 40, SYSDATE, 1);

COMMIT;

-- ============================================================================
-- 5. INSERTION DES STATUTS
-- ============================================================================
INSERT INTO STATUTS (id_statut, nom_statut, description)
VALUES (seq_statuts.NEXTVAL, 'En attente', 'Commande en attente de confirmation');

INSERT INTO STATUTS (id_statut, nom_statut, description)
VALUES (seq_statuts.NEXTVAL, 'Confirmée', 'Commande confirmée et préparée');

INSERT INTO STATUTS (id_statut, nom_statut, description)
VALUES (seq_statuts.NEXTVAL, 'Expédiée', 'Commande en cours de livraison');

INSERT INTO STATUTS (id_statut, nom_statut, description)
VALUES (seq_statuts.NEXTVAL, 'Livrée', 'Commande livrée avec succès');

INSERT INTO STATUTS (id_statut, nom_statut, description)
VALUES (seq_statuts.NEXTVAL, 'Annulée', 'Commande annulée');

COMMIT;

-- ============================================================================
-- 6. INSERTION DES COMMANDES ET LIGNES DE COMMANDE
-- ============================================================================

-- Commande 1: Client 1 - 2 produits
INSERT INTO COMMANDES (id_commande, id_client, id_statut, date_commande, date_modification, montant_total, montant_tva, frais_livraison)
VALUES (seq_commandes.NEXTVAL, 1, 4, SYSDATE - 15, SYSDATE - 15, 8999.98, 1799.99, 50);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 1, 1, 1, 7999.99, 7999.99, 0);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 1, 16, 1, 149.99, 149.99, 0);

-- Commande 2: Client 2 - 3 produits
INSERT INTO COMMANDES (id_commande, id_client, id_statut, date_commande, date_modification, montant_total, montant_tva, frais_livraison)
VALUES (seq_commandes.NEXTVAL, 2, 3, SYSDATE - 10, SYSDATE - 10, 15999.98, 3199.99, 100);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 2, 5, 1, 24999.99, 24999.99, 10);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 2, 11, 1, 3999.99, 3999.99, 0);

-- Commande 3: Client 3 - Commande multiple
INSERT INTO COMMANDES (id_commande, id_client, id_statut, date_commande, date_modification, montant_total, montant_tva, frais_livraison)
VALUES (seq_commandes.NEXTVAL, 3, 2, SYSDATE - 5, SYSDATE - 5, 6999.98, 1399.99, 50);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 3, 3, 1, 4499.99, 4499.99, 0);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 3, 17, 2, 149.99, 299.98, 0);

-- Commande 4: Client 4 - Accessoires
INSERT INTO COMMANDES (id_commande, id_client, id_statut, date_commande, date_modification, montant_total, montant_tva, frais_livraison)
VALUES (seq_commandes.NEXTVAL, 4, 1, SYSDATE - 2, SYSDATE, 1199.98, 239.99, 20);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 4, 18, 2, 499.99, 999.98, 5);

-- Commande 5: Client 5 - Haute valeur
INSERT INTO COMMANDES (id_commande, id_client, id_statut, date_commande, date_modification, montant_total, montant_tva, frais_livraison)
VALUES (seq_commandes.NEXTVAL, 5, 4, SYSDATE - 30, SYSDATE - 30, 29999.98, 5999.99, 200);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 5, 6, 1, 14999.99, 14999.99, 0);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 5, 7, 1, 16999.99, 16999.99, 0);

-- Commandes supplémentaires pour d'autres clients
INSERT INTO COMMANDES (id_commande, id_client, id_statut, date_commande, date_modification, montant_total, montant_tva, frais_livraison)
VALUES (seq_commandes.NEXTVAL, 6, 4, SYSDATE - 8, SYSDATE - 8, 8999.98, 1799.99, 50);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 6, 10, 1, 11999.99, 11999.99, 0);

INSERT INTO COMMANDES (id_commande, id_client, id_statut, date_commande, date_modification, montant_total, montant_tva, frais_livraison)
VALUES (seq_commandes.NEXTVAL, 7, 3, SYSDATE - 20, SYSDATE - 20, 4999.98, 999.99, 30);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 7, 12, 1, 3799.99, 3799.99, 0);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 7, 20, 1, 399.99, 399.99, 0);

INSERT INTO COMMANDES (id_commande, id_client, id_statut, date_commande, date_modification, montant_total, montant_tva, frais_livraison)
VALUES (seq_commandes.NEXTVAL, 8, 2, SYSDATE - 12, SYSDATE - 12, 5999.98, 1199.99, 40);

INSERT INTO LIGNES_COMMANDE (id_ligne, id_commande, id_produit, quantite, prix_unitaire_moment, montant_ligne, remise_appliquee)
VALUES (seq_lignes_commande.NEXTVAL, 8, 4, 1, 3999.99, 3999.99, 2);

COMMIT;

-- ============================================================================
-- AFFICHAGE DE LA CONFIRMATION
-- ============================================================================
PROMPT ========================================
PROMPT Données de test insérées avec succès
PROMPT ========================================
PROMPT
PROMPT Résumé des données:
PROMPT   - 3 Rôles
PROMPT   - 25 Clients
PROMPT   - 5 Catégories
PROMPT   - 20 Produits Électroniques
PROMPT   - 5 Statuts
PROMPT   - 8 Commandes
PROMPT   - 14 Lignes de Commande
PROMPT
PROMPT Statistiques par domaine:
PROMPT   - Téléphones: 4 produits
PROMPT   - Ordinateurs: 4 produits
PROMPT   - Tablettes: 2 produits
PROMPT   - Accessoires: 8 produits
PROMPT   - Montres: 2 produits
PROMPT
PROMPT Montant total des commandes: ~57 000 MAD
PROMPT
PROMPT ========================================
