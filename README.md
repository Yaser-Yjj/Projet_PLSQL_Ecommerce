# Plateforme E-Commerce Oracle — Projet Fin de Module

## 📋 Vue d'ensemble du projet

Plateforme e-commerce complète développée en **Oracle PL/SQL** dans le domaine de l'**Électronique**. Le projet couvre la conception, l'implémentation et l'optimisation d'une base de données professionnelle avec architecture sécurisée, audit trail complet et gestion avancée des commandes.

### Caractéristiques principales
- ✅ **Modèle relationnel complet** avec 9 tables principales
- ✅ **Logique métier avancée** (3 procédures, 8 fonctions, 1 package)
- ✅ **Triggers intelligents** (validation, audit, traçabilité)
- ✅ **Gestion des rôles** (gestionnaire_stock, client_app)
- ✅ **Audit système** sur toutes les tables critiques
- ✅ **Optimisation BD** (indexes B-TREE, BITMAP, fonctionnels)
- ✅ **Données de test** réalistes (25+ clients, 20 produits, 8+ commandes)

---

## 🏗️ Architecture de la base de données

### Schéma entités-relations

```
┌─────────────────────────────────────────────────────────────┐
│                     ARCHITECTURE BD                         │
├─────────────────────────────────────────────────────────────┤
│
│  ROOLES ──┐
│          │ 1:N
│          └──> CLIENTS <──┐
│                  │       │
│                  │ 1:N   │
│                  │       └──> COMMANDES <──┬──> STATUTS
│                  │              │          │
│                  │              │          └──> LIGNES_COMMANDE ──> PRODUITS
│                  │              │ (Audit)                              │
│                  │              └──> AUDIT_LOG                        │
│                  │                                                     │
│                  └──────────────────────────────> ERROR_LOG    CATEGORIES
│
│  Tables transversales:
│  • ERROR_LOG: Journalisation des erreurs PL/SQL
│  • AUDIT_LOG: Trace complète des modifications
│
└─────────────────────────────────────────────────────────────┘
```

### Description des tables

| Table | Rôle | Enregistrements |
|-------|------|-----------------|
| **ROOLES** | Gestion des rôles (Admin, Client, Gestionnaire) | 3 |
| **CLIENTS** | Profil des clients e-commerce | 25+ |
| **CATEGORIES** | Catégories de produits électroniques | 5 |
| **PRODUITS** | Catalogue électronique complet | 20 |
| **STATUTS** | Statuts de commande (En attente, Confirmée, Expédiée, Livrée, Annulée) | 5 |
| **COMMANDES** | Commandes clients avec totaux calculés | 8+ |
| **LIGNES_COMMANDE** | Détail des articles par commande | 14+ |
| **ERROR_LOG** | Journalisation des exceptions PL/SQL | Dynamique |
| **AUDIT_LOG** | Trace des modifications (UPDATE/DELETE) | Dynamique |

### Contraintes d'intégrité

- **Clés primaires** : 1 par table (id_* AUTOINCREMENT)
- **Clés étrangères** : Liaisons parent-enfant avec ON DELETE CASCADE où approprié
- **Contraintes CHECK** :
  - Prix > 0, Stock >= 0
  - Email valide (LIKE %@%.%)
  - Remise entre 0-100%
- **Contraintes UNIQUE** :
  - Email clients, nom_role, reference_fournisseur

---

## 💼 Logique métier implémentée

### 📌 Procédures (3)

#### 1. **valider_commande(p_id_commande, p_id_statut_target)**
- Valide une commande et vérifie la disponibilité du stock
- Déduit automatiquement le stock
- Calcule le montant HT, TVA (20%), total TTC
- Exceptions gérées : `NO_DATA_FOUND`, `stock_insuffisant`, `commande_invalid`
- Logging complet dans ERROR_LOG avec SQLCODE/SQLERRM

**Scénario:**
```sql
EXEC pkg_gestion_commandes.valider_commande(1, 2);
-- Valide commande #1, passe au statut 2 (Confirmée)
-- Contrôle stock de chaque produit, lève exception si insuffisant
-- Mise à jour atomique ou ROLLBACK
```

#### 2. **annuler_commande(p_id_commande, p_raison_annulation)**
- Annule une commande et restaure 100% du stock
- Valide que la commande n'est pas déjà livrée
- Enregistre le motif d'annulation
- Passe au statut "Annulée"

**Validations:**
- ❌ Impossible d'annuler commande livrée (statut=4)
- ✅ Restauration complète du stock de tous les articles

#### 3. **reapprovisionner_produit(p_id_produit, p_quantite)**
- Ajoute du stock pour un produit
- Valide que quantité > 0
- Met à jour automatiquement date_modification

---

### 🧮 Fonctions (8)

#### 1. **calculer_total_commande(p_id_commande) → NUMBER**
Retourne le montant TTC d'une commande :
```
Montant HT = Σ(lignes.montant_ligne) + frais_livraison
TVA = Montant HT × 20%
Total TTC = Montant HT + TVA
```

#### 2. **calculer_remise(p_id_client, p_montant_panier, p_nombre_articles) → NUMBER**
**Moteur de remise intelligent :**

| Critère | Condition | Remise |
|---------|-----------|--------|
| **Fidélité** | +0.5% par commande antérieure | Max 5% |
| **Montant panier** | >5,000 MAD | +2% |
| | >10,000 MAD | +5% |
| **Quantité articles** | >5 articles | +1% |
| **Statut VIP** | Dépenses totales >50,000 MAD | **+10%** (remplace autres) |
| **Plafond global** | | 20% max |

**Exemple:**
```sql
-- Client avec 10 commandes antérieures, panier 12,000 MAD, 8 articles
-- Fidélité: 5% (capped), Montant: 5%, Quantité: 1% = 11% total
SELECT pkg_gestion_commandes.calculer_remise(101, 12000, 8); -- Retourne 11
```

#### 3. **disponibilite_produit(p_id_produit) → VARCHAR2**
Évalue le statut de disponibilité :

| Stock | Statut | Délai |
|-------|--------|-------|
| > 2× stock_min | ✅ En stock | 1-2 jours |
| > stock_min | ⚠️ Stock limité | 3-5 jours |
| > 0 | ⚠️ Stock faible | 7-10 jours |
| = 0 | ❌ Rupture | 2-3 semaines |

#### 4. **calculer_montant_ligne(p_quantite, p_prix, p_remise%) → NUMBER**
Calcule le montant d'une ligne après remise :
```
Montant Brut = Quantité × Prix Unitaire
Remise = Montant Brut × (Remise% / 100)
Montant Net = Montant Brut - Remise
```

#### 5-8. **Fonctions utilitaires**
- `creer_commande(p_id_client)` : Crée commande vierge
- `ajouter_ligne_commande(...)` : Ajoute article à panier
- `obtenir_statut_commande(p_id_commande)` : Récupère nom statut
- `nombre_commandes_client(...)` : Compte commandes par statut

---

### 🔔 Triggers (5)

#### 1. **trg_prevent_negative_stock** `BEFORE UPDATE PRODUITS`
- Empêche le stock de devenir négatif
- Lève `APPLICATION_ERROR -20010`
- Log dans ERROR_LOG

#### 2. **trg_audit_produits** `AFTER UPDATE/DELETE PRODUITS`
- Journalise modifications : nom_produit, prix, stock, actif
- Table AUDIT_LOG : ancienne_valeur → nouvelle_valeur
- User, date, contexte tracés

#### 3. **trg_update_date_modification_produits** `BEFORE UPDATE PRODUITS`
- Met à jour automatiquement date_modification = SYSDATE

#### 4. **trg_update_date_modification_commandes** `BEFORE UPDATE COMMANDES`
- Traçabilité technique automatique

#### 5. **trg_audit_commandes** `AFTER UPDATE/DELETE COMMANDES`
- Journalise id_statut, montant_total
- Audit complet des changements critiques

---

### 📦 Package: pkg_gestion_commandes

Regroupement centralisé de toutes les procédures/fonctions liées aux commandes :
- **Spécification** : Interface publique
- **Corps** : Implémentations

**Avantages :**
- Encapsulation logique
- Versioning unique
- Appel via `pkg_gestion_commandes.procedure_name(...)`
- Maintenance centralisée

---

## 🔐 Gestion des accès et audit

### Rôles définis

#### **gestionnaire_stock**
```sql
-- Privilèges
SELECT, UPDATE, DELETE sur PRODUITS
SELECT sur CATEGORIES, STATUTS
EXECUTE sur pkg_gestion_commandes
```
**Utilisateur test:** `user_gestionnaire / user_gestionnaire`

#### **client_app**
```sql
-- Privilèges
SELECT sur PRODUITS, CATEGORIES
SELECT, INSERT sur CLIENTS, COMMANDES, LIGNES_COMMANDE
SELECT sur vues (v_produits_details, v_statistiques_clients)
EXECUTE sur pkg_gestion_commandes
```
**Utilisateur test:** `user_client / user_client`

### Audit système activé

Tables auditées :
- ✅ **PRODUITS** : INSERT, UPDATE, DELETE
- ✅ **COMMANDES** : INSERT, UPDATE, DELETE
- ✅ **CLIENTS** : INSERT, UPDATE, DELETE
- ✅ **LIGNES_COMMANDE** : INSERT, DELETE
- ✅ **Connexions utilisateur** (CREATE SESSION)

**Consultation de l'audit :**
```sql
SELECT * FROM DBA_AUDIT_TRAIL
WHERE TIMESTAMP >= TRUNC(SYSDATE)
ORDER BY TIMESTAMP DESC;
```

---

## ⚡ Optimisation et performance

### Indexes créés (9)

| Index | Type | Colonne | Justification |
|-------|------|---------|---------------|
| `idx_clients_email_btree` | B-TREE | email | Recherches égalité, haute cardinalité |
| `idx_commandes_statut_bitmap` | BITMAP | id_statut | Basse cardinalité (5-10 valeurs), filtres fréquents |
| `idx_clients_actif_bitmap` | BITMAP | actif | Très basse cardinalité (2 valeurs) |
| `idx_produits_actif_bitmap` | BITMAP | actif | Filtre systématique produits actifs |
| `idx_clients_nom_upper` | FONCTIONNEL | UPPER(nom) | Recherches insensibles casse |
| `idx_clients_prenom_upper` | FONCTIONNEL | UPPER(prenom) | Prénom recherche |
| `idx_produits_nom_upper` | FONCTIONNEL | UPPER(nom_produit) | Moteur recherche |
| `idx_commandes_client_statut_date` | COMPOSITE | (client, statut, date) | Multi-critères |
| `idx_lignes_commande_composite` | COMPOSITE | (commande, produit) | Jointures |

### Vues optimisées (3)

1. **v_produits_details** (Simple JOIN)
   - Produits + Catégories
   - Accès simplifié aux détails

2. **v_statistiques_clients** (Complexe GROUP BY)
   - Nombre commandes, montants, moyennes
   - Agrégations par client

3. **mv_stats_ventes_mensuelles** (Matérialisée)
   - Statistiques mensuelles
   - Rafraîchissement ON DEMAND
   - Index BITMAP sur année/mois

### EXPLAIN PLAN

**Résultat démontré :**
- ✅ Sans index fonctionnel : FULL TABLE SCAN, coût ~100
- ✅ Avec index : INDEX RANGE SCAN, coût ~20-30
- ✅ **Réduction : 70-80% du coût d'exécution**

---

## 📊 Données de test

### Dataset fourni

- **25+ clients** avec noms/adresses réalistes (domaine marocain)
- **20 produits électroniques** :
  - 4 Téléphones (iPhone, Samsung, OnePlus, Xiaomi)
  - 4 Ordinateurs (MacBook, Dell, ASUS, Lenovo)
  - 2 Tablettes (iPad Pro, Samsung Galaxy Tab)
  - 8 Accessoires (casques, câbles, chargeurs, clavier, souris)
  - 2 Smartwatches (Apple, Garmin)
- **5 catégories** organisées
- **8+ commandes** avec lignes d'articles
- **Montant total** : ~57,000 MAD

### Instructions pour exécution

---

## 🚀 Guide d'exécution pas à pas

### Prérequis

- ✅ Oracle Database 19c ou supérieur
- ✅ SQL*Plus ou SQL Developer
- ✅ Accès DBA (pour créer tablespace/utilisateurs)
- ✅ Répertoire `scripts/` avec tous les fichiers .sql

### Étape 1 : Setup initial

```sql
-- Connexion en tant qu'administrateur
CONNECT sys/password@ORCL AS SYSDBA;

-- Créer tablespace et utilisateur admin_ecommerce
@scripts/00_setup.sql
```

**Résultat attendu :**
```
Tablespace: tbs_ecommerce (100 MB, auto-extend)
Utilisateur: admin_ecommerce avec UNLIMITED QUOTA
Privilèges système attribués
```

### Étape 2 : Schéma de base

```sql
-- Connexion en tant qu'admin_ecommerce
CONNECT admin_ecommerce/admin_ecommerce@ORCL;

-- Créer tables
@scripts/01_tables.sql
```

**Résultat :**
```
✓ 9 tables créées (ROOLES, CLIENTS, CATEGORIES, PRODUITS, etc.)
✓ Contraintes PK/FK/CHECK appliquées
✓ Index de clés étrangères créés
```

### Étape 3 : Séquences

```sql
@scripts/02_sequences.sql
```

**Résultat :**
```
✓ 9 séquences créées (seq_roles, seq_clients, ... seq_audit_log)
✓ Toutes avec: START WITH 1 INCREMENT BY 1 NOCACHE
```

### Étape 4 : Vues

```sql
@scripts/03_views.sql
```

**Résultat :**
```
✓ v_produits_details (Simple JOIN)
✓ v_statistiques_clients (GROUP BY)
✓ mv_stats_ventes_mensuelles (Matérialisée, ON DEMAND)
```

### Étape 5 : Indexes et synonymes

```sql
@scripts/04_indexes.sql
```

**Résultat :**
```
✓ 9 indexes (B-TREE, BITMAP, Fonctionnels)
✓ 5 synonymes (publics et privés)
✓ Statistiques DBMS_STATS actualisées
```

### Étape 6 : Procédures

```sql
@scripts/06_procedures.sql
```

**Résultat :**
```
✓ valider_commande (validation + stock)
✓ annuler_commande (annulation + restauration stock)
✓ reapprovisionner_produit (réapprovision)
✓ Exception handling complet
```

### Étape 7 : Fonctions

```sql
@scripts/07_functions.sql
```

**Résultat :**
```
✓ calculer_total_commande (montant TTC)
✓ calculer_remise (4 règles métier)
✓ disponibilite_produit (statut livraison)
✓ calculer_montant_ligne (ligne après remise)
```

### Étape 8 : Triggers

```sql
@scripts/08_triggers.sql
```

**Résultat :**
```
✓ trg_prevent_negative_stock
✓ trg_audit_produits
✓ trg_update_date_modification_produits
✓ trg_update_date_modification_commandes
✓ trg_audit_commandes
```

### Étape 9 : Package

```sql
@scripts/09_packages.sql
```

**Résultat :**
```
✓ pkg_gestion_commandes (spécification + corps)
✓ 3 procédures + 8 fonctions groupées
✓ Appel via pkg_gestion_commandes.function_name()
```

### Étape 10 : Utilisateurs et rôles

```sql
-- Connexion en tant que SYSDBA
CONNECT sys/password@ORCL AS SYSDBA;

@scripts/10_users_roles.sql
```

**Résultat :**
```
✓ Rôle gestionnaire_stock (SELECT, UPDATE, DELETE PRODUITS)
✓ Rôle client_app (SELECT, INSERT CLIENTS/COMMANDES)
✓ Utilisateurs: user_gestionnaire, user_client
✓ Audit système activé
```

### Étape 11 : Données de test

```sql
-- Connexion en tant qu'admin_ecommerce
CONNECT admin_ecommerce/admin_ecommerce@ORCL;

@scripts/11_data_test.sql
```

**Résultat :**
```
✓ 3 Rôles insérés
✓ 25 Clients réalistes
✓ 5 Catégories
✓ 20 Produits électroniques
✓ 5 Statuts de commande
✓ 8+ Commandes avec lignes
✓ Total: ~57,000 MAD
```

### Étape 12 : EXPLAIN PLAN (Optimisation)

```sql
@scripts/12_explain_plan.sql
```

**Résultat :**
```
Scénario 1: SANS index → FULL TABLE SCAN (coût ~100)
Scénario 2: AVEC index → INDEX RANGE SCAN (coût ~20)
Réduction: 70-80% ✓
```

---

## 🧪 Tests et démonstrations

### Test 1 : Création d'une commande

```sql
DECLARE
  v_cmd_id NUMBER;
BEGIN
  -- Créer commande vierge
  v_cmd_id := pkg_gestion_commandes.creer_commande(1);
  
  -- Ajouter articles
  pkg_gestion_commandes.ajouter_ligne_commande(v_cmd_id, 1, 1, 0);
  pkg_gestion_commandes.ajouter_ligne_commande(v_cmd_id, 5, 1, 2);
  
  -- Valider
  pkg_gestion_commandes.valider_commande(v_cmd_id, 2);
  
  -- Afficher montant total
  DBMS_OUTPUT.PUT_LINE('Commande #' || v_cmd_id || ' validée');
  DBMS_OUTPUT.PUT_LINE('Total: ' || pkg_gestion_commandes.calculer_total_commande(v_cmd_id) || ' MAD');
END;
/
```

### Test 2 : Calcul de remise

```sql
-- Client avec historique riche + panier important
SELECT pkg_gestion_commandes.calculer_remise(5, 12000, 8) AS remise
FROM DUAL;
-- Résultat: 11% (fidélité 5% + montant 5% + quantité 1%)
```

### Test 3 : Annulation de commande

```sql
EXEC pkg_gestion_commandes.annuler_commande(1, 'Client annulation volontaire');
```

### Test 4 : Vérification de l'audit

```sql
-- Voir les modifications tracées
SELECT * FROM AUDIT_LOG
WHERE nom_table = 'PRODUITS'
AND ROWNUM <= 10
ORDER BY date_action DESC;
```

---

## 📁 Structure du projet

```
Projet-EFM/
├── scripts/
│   ├── 00_setup.sql                 # Tablespace + utilisateur
│   ├── 01_tables.sql                # Schéma complet
│   ├── 02_sequences.sql             # Séquences (9)
│   ├── 03_views.sql                 # Vues (3)
│   ├── 04_indexes.sql               # Indexes (9) + synonymes (5)
│   ├── 06_procedures.sql            # Procédures (3)
│   ├── 07_functions.sql             # Fonctions (8)
│   ├── 08_triggers.sql              # Triggers (5)
│   ├── 09_packages.sql              # Package (1)
│   ├── 10_users_roles.sql           # Rôles + audit
│   ├── 11_data_test.sql             # Données (25+ clients, 20 produits)
│   ├── 12_explain_plan.sql          # EXPLAIN PLAN + optimisation
│   └── 99_drop_all.sql              # Nettoyage complet
├── docs/
│   ├── schema/
│   │   └── erd.png                  # Diagramme E-R
│   ├── rapport.pdf                  # Rapport technique (15-20 pages)
│   └── presentation.pptx            # Soutenance (20 slides)
└── README.md                         # Ce fichier

```

---

## 🔄 Ordre de création et suppression

### Création (ordre recommandé)
1. 00_setup.sql
2. 01_tables.sql
3. 02_sequences.sql
4. 03_views.sql
5. 04_indexes.sql
6. 06_procedures.sql
7. 07_functions.sql
8. 08_triggers.sql
9. 09_packages.sql
10. 10_users_roles.sql
11. 11_data_test.sql
12. 12_explain_plan.sql

### Suppression (ordre inverse)
```sql
@scripts/99_drop_all.sql
```

---

## 📞 Contacts et support

- **Équipe:** Yasser YJJOU - Achraf BENSLIMANE
- **Encadrant:** Prof. Yasser EL MADANI EL ALAMI
- **Module:** Bases de Données Avancées - CI1
- **Année:** 2025-2026

---

## 📝 Notes importantes

- Tous les codes générés doivent être **commentés et justifiés**
- Les commits Git doivent refléter la progression réelle (min. 3/semaine)
- Les exceptions doivent être **gérées correctement** (NO_DATA_FOUND, ZERO_DIVIDE, DUP_VAL_ON_INDEX)
- Les triggers doivent **maintenir l'audit trail** sur les tables critiques
- Les index doivent **démontrer une réduction >50%** du coût d'exécution
- L'utilisation d'outils IA (ChatGPT, Copilot) est **autorisée mais le code doit être compris et justifiable** en soutenance

---

**Version:** 2.0  
**Dernière mise à jour:** Mai 2026  
**Statut:** ✅ Complet et optimisé

---

*Plateforme E-Commerce Oracle © 2026 - Bases de Données Avancées*
