-- ============================================================================
-- PROJET : AFRICA BUSINESS SARL
-- LIVRABLE 3 : IMPLEMENTATION DE LA BASE DE DONNEES
-- SGBD cible : MySQL 8.0.16 ou version ulterieure
-- Contenu : creation de la base, 13 tables, contraintes, donnees de test,
--           et 10 requetes de gestion demandees dans le cahier des charges.
--
-- IMPORTANT :
--   1. Executer tout le fichier dans MySQL Workbench ou phpMyAdmin.
--   2. Ce script ne supprime pas une base existante.
--   3. Les donnees de test sont inserees avec des identifiants fixes.
--   4. Les montants sont exprimes dans la devise utilisee par l'entreprise.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS africa_business_sarl
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE africa_business_sarl;

-- ============================================================================
-- PARTIE 1 : CREATION DES TABLES
-- ============================================================================

CREATE TABLE IF NOT EXISTS EMPLOYE (
    idEmploye       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nom             VARCHAR(100) NOT NULL,
    prenoms         VARCHAR(100) NOT NULL,
    telephone       VARCHAR(20),
    adresse         VARCHAR(255),
    fonction        VARCHAR(80) NOT NULL,
    dateCreation    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS UTILISATEUR (
    idUtilisateur  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    login          VARCHAR(80) NOT NULL UNIQUE,
    motDePasseHash VARCHAR(255) NOT NULL,
    statut         ENUM('ACTIF', 'INACTIF', 'BLOQUE') NOT NULL DEFAULT 'ACTIF',
    idEmploye      INT UNSIGNED NOT NULL UNIQUE,
    CONSTRAINT fk_utilisateur_employe
        FOREIGN KEY (idEmploye) REFERENCES EMPLOYE(idEmploye)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS CLIENT (
    idClient    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nom         VARCHAR(100) NOT NULL,
    prenoms     VARCHAR(100),
    telephone   VARCHAR(20),
    adresse     VARCHAR(255),
    dateCreation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_client_nom (nom)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS FOURNISSEUR (
    idFournisseur INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nom           VARCHAR(150) NOT NULL,
    telephone     VARCHAR(20),
    adresse       VARCHAR(255),
    email         VARCHAR(150),
    dateCreation  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_fournisseur_nom (nom)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS PRODUIT (
    idProduit    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    reference    VARCHAR(50) NOT NULL UNIQUE,
    designation  VARCHAR(150) NOT NULL,
    description  TEXT,
    prixUnitaire DECIMAL(12,2) NOT NULL,
    CONSTRAINT chk_produit_prix CHECK (prixUnitaire >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS STOCK (
    idStock            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    quantiteDisponible INT UNSIGNED NOT NULL DEFAULT 0,
    idProduit          INT UNSIGNED NOT NULL UNIQUE,
    CONSTRAINT fk_stock_produit
        FOREIGN KEY (idProduit) REFERENCES PRODUIT(idProduit)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_stock_quantite CHECK (quantiteDisponible >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS MOUVEMENT_STOCK (
    idMouvement   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dateMouvement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    typeMouvement ENUM('ENTREE', 'SORTIE', 'AJUSTEMENT') NOT NULL,
    quantite      INT UNSIGNED NOT NULL,
    motif         VARCHAR(255),
    idProduit     INT UNSIGNED NOT NULL,
    CONSTRAINT fk_mouvement_produit
        FOREIGN KEY (idProduit) REFERENCES PRODUIT(idProduit)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_mouvement_quantite CHECK (quantite > 0),
    INDEX idx_mouvement_date (dateMouvement)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS VENTE (
    idVente      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dateVente    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    montantTotal DECIMAL(12,2) NOT NULL DEFAULT 0,
    statut       ENUM('EN_COURS', 'VALIDEE', 'ANNULEE') NOT NULL DEFAULT 'VALIDEE',
    idClient     INT UNSIGNED NOT NULL,
    idEmploye    INT UNSIGNED NOT NULL,
    CONSTRAINT fk_vente_client
        FOREIGN KEY (idClient) REFERENCES CLIENT(idClient)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_vente_employe
        FOREIGN KEY (idEmploye) REFERENCES EMPLOYE(idEmploye)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_vente_montant CHECK (montantTotal >= 0),
    INDEX idx_vente_date (dateVente),
    INDEX idx_vente_client (idClient),
    INDEX idx_vente_employe (idEmploye)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS LIGNE_VENTE (
    idLigneVente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    quantite     INT UNSIGNED NOT NULL,
    prixUnitaire DECIMAL(12,2) NOT NULL,
    idVente      INT UNSIGNED NOT NULL,
    idProduit    INT UNSIGNED NOT NULL,
    CONSTRAINT fk_lignevente_vente
        FOREIGN KEY (idVente) REFERENCES VENTE(idVente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lignevente_produit
        FOREIGN KEY (idProduit) REFERENCES PRODUIT(idProduit)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_lignevente_quantite CHECK (quantite > 0),
    CONSTRAINT chk_lignevente_prix CHECK (prixUnitaire >= 0),
    INDEX idx_lignevente_produit (idProduit),
    INDEX idx_lignevente_vente_produit (idVente, idProduit)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS FACTURE (
    idFacture        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    referenceFacture VARCHAR(50) NOT NULL UNIQUE,
    dateFacture      DATE NOT NULL,
    montantTotal     DECIMAL(12,2) NOT NULL,
    statutReglement  ENUM('NON_PAYEE', 'PARTIELLEMENT_PAYEE', 'PAYEE') NOT NULL DEFAULT 'NON_PAYEE',
    idVente          INT UNSIGNED NOT NULL UNIQUE,
    CONSTRAINT fk_facture_vente
        FOREIGN KEY (idVente) REFERENCES VENTE(idVente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_facture_montant CHECK (montantTotal >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS PAIEMENT (
    idPaiement   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    datePaiement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    montant      DECIMAL(12,2) NOT NULL,
    modePaiement ENUM('ESPECES', 'MOBILE_MONEY', 'VIREMENT', 'CHEQUE', 'CARTE', 'AUTRE') NOT NULL,
    idFacture    INT UNSIGNED NOT NULL,
    CONSTRAINT fk_paiement_facture
        FOREIGN KEY (idFacture) REFERENCES FACTURE(idFacture)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_paiement_montant CHECK (montant > 0),
    INDEX idx_paiement_date (datePaiement),
    INDEX idx_paiement_facture (idFacture)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS COMMANDE_FOURNISSEUR (
    idCommande    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dateCommande  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    statut        ENUM('BROUILLON', 'ENVOYEE', 'PARTIELLEMENT_RECUE', 'RECUE', 'ANNULEE') NOT NULL DEFAULT 'BROUILLON',
    montantTotal  DECIMAL(12,2) NOT NULL DEFAULT 0,
    idFournisseur INT UNSIGNED NOT NULL,
    idEmploye     INT UNSIGNED NOT NULL,
    CONSTRAINT fk_commande_fournisseur
        FOREIGN KEY (idFournisseur) REFERENCES FOURNISSEUR(idFournisseur)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_commande_employe
        FOREIGN KEY (idEmploye) REFERENCES EMPLOYE(idEmploye)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_commande_montant CHECK (montantTotal >= 0),
    INDEX idx_commande_date (dateCommande)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS LIGNE_COMMANDE (
    idLigneCommande  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    quantiteCommandee INT UNSIGNED NOT NULL,
    prixUnitaire      DECIMAL(12,2) NOT NULL,
    idCommande        INT UNSIGNED NOT NULL,
    idProduit         INT UNSIGNED NOT NULL,
    CONSTRAINT fk_lignecommande_commande
        FOREIGN KEY (idCommande) REFERENCES COMMANDE_FOURNISSEUR(idCommande)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lignecommande_produit
        FOREIGN KEY (idProduit) REFERENCES PRODUIT(idProduit)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_lignecommande_quantite CHECK (quantiteCommandee > 0),
    CONSTRAINT chk_lignecommande_prix CHECK (prixUnitaire >= 0),
    INDEX idx_lignecommande_produit (idProduit)
) ENGINE=InnoDB;

-- ============================================================================
-- PARTIE 2 : INSERTION DES DONNEES DE TEST
-- Les clauses ON DUPLICATE KEY UPDATE rendent cette partie reutilisable.
-- ============================================================================

INSERT INTO EMPLOYE (idEmploye, nom, prenoms, telephone, adresse, fonction) VALUES
(1, 'ADJOVI', 'Paul', '97000001', 'Cotonou', 'Commercial'),
(2, 'HOUNKPE', 'Marie', '97000002', 'Abomey-Calavi', 'Commerciale'),
(3, 'DOSSOU', 'Jean', '97000003', 'Porto-Novo', 'Responsable achats')
ON DUPLICATE KEY UPDATE nom=VALUES(nom), prenoms=VALUES(prenoms),
telephone=VALUES(telephone), adresse=VALUES(adresse), fonction=VALUES(fonction);

INSERT INTO UTILISATEUR (idUtilisateur, login, motDePasseHash, statut, idEmploye) VALUES
(1, 'paul.adjovi', '$2y$10$EXEMPLE_HASH_A_REMPLACER', 'ACTIF', 1),
(2, 'marie.hounkpe', '$2y$10$EXEMPLE_HASH_A_REMPLACER', 'ACTIF', 2),
(3, 'jean.dossou', '$2y$10$EXEMPLE_HASH_A_REMPLACER', 'ACTIF', 3)
ON DUPLICATE KEY UPDATE login=VALUES(login), statut=VALUES(statut), idEmploye=VALUES(idEmploye);

INSERT INTO CLIENT (idClient, nom, prenoms, telephone, adresse) VALUES
(1, 'AGOSSOU', 'Michel', '96000001', 'Cotonou'),
(2, 'GBAGUIDI', 'Estelle', '96000002', 'Abomey-Calavi'),
(3, 'SOGLO', 'Armand', '96000003', 'Porto-Novo'),
(4, 'ASSOGBA', 'Clarisse', '96000004', 'Bohicon')
ON DUPLICATE KEY UPDATE nom=VALUES(nom), prenoms=VALUES(prenoms),
telephone=VALUES(telephone), adresse=VALUES(adresse);

INSERT INTO FOURNISSEUR (idFournisseur, nom, telephone, adresse, email) VALUES
(1, 'TECH DISTRIBUTION', '95000001', 'Cotonou', 'contact@techdistribution.example'),
(2, 'BUREAU PLUS', '95000002', 'Porto-Novo', 'contact@bure plus.example'),
(3, 'INFO SERVICES', '95000003', 'Abomey-Calavi', 'contact@infoservices.example')
ON DUPLICATE KEY UPDATE nom=VALUES(nom), telephone=VALUES(telephone),
adresse=VALUES(adresse), email=VALUES(email);

INSERT INTO PRODUIT (idProduit, reference, designation, description, prixUnitaire) VALUES
(1, 'ORD-001', 'Ordinateur portable', 'Ordinateur portable pour usage professionnel', 450000.00),
(2, 'SOU-001', 'Souris optique', 'Souris USB optique', 5000.00),
(3, 'CLA-001', 'Clavier USB', 'Clavier USB AZERTY', 12000.00),
(4, 'IMP-001', 'Imprimante laser', 'Imprimante laser monochrome', 80000.00),
(5, 'OND-001', 'Onduleur', 'Onduleur de protection', 25000.00),
(6, 'RAM-001', 'Memoire RAM 8 Go', 'Barrette memoire RAM 8 Go', 18000.00)
ON DUPLICATE KEY UPDATE designation=VALUES(designation),
description=VALUES(description), prixUnitaire=VALUES(prixUnitaire);

INSERT INTO STOCK (idStock, quantiteDisponible, idProduit) VALUES
(1, 18, 1), (2, 95, 2), (3, 42, 3),
(4, 12, 4), (5, 30, 5), (6, 20, 6)
ON DUPLICATE KEY UPDATE quantiteDisponible=VALUES(quantiteDisponible),
idProduit=VALUES(idProduit);

INSERT INTO MOUVEMENT_STOCK
(idMouvement, dateMouvement, typeMouvement, quantite, motif, idProduit) VALUES
(1, '2026-10-28 09:00:00', 'ENTREE', 20, 'Reception initiale', 1),
(2, '2026-10-28 09:10:00', 'ENTREE', 100, 'Reception initiale', 2),
(3, '2026-11-01 10:00:00', 'SORTIE', 2, 'Vente numero 1', 1),
(4, '2026-11-01 10:05:00', 'SORTIE', 3, 'Vente numero 1', 2)
ON DUPLICATE KEY UPDATE dateMouvement=VALUES(dateMouvement),
typeMouvement=VALUES(typeMouvement), quantite=VALUES(quantite),
motif=VALUES(motif), idProduit=VALUES(idProduit);

INSERT INTO VENTE (idVente, dateVente, montantTotal, statut, idClient, idEmploye) VALUES
(1, '2026-11-01 10:00:00', 915000.00, 'VALIDEE', 1, 1),
(2, '2026-11-05 11:30:00', 475000.00, 'VALIDEE', 2, 2),
(3, '2026-11-15 14:00:00', 25000.00, 'VALIDEE', 1, 1),
(4, '2026-11-20 09:45:00', 104000.00, 'VALIDEE', 3, 3),
(5, '2026-11-25 16:20:00', 35000.00, 'VALIDEE', 2, 2)
ON DUPLICATE KEY UPDATE dateVente=VALUES(dateVente),
montantTotal=VALUES(montantTotal), statut=VALUES(statut),
idClient=VALUES(idClient), idEmploye=VALUES(idEmploye);

INSERT INTO LIGNE_VENTE
(idLigneVente, quantite, prixUnitaire, idVente, idProduit) VALUES
(1, 2, 450000.00, 1, 1),
(2, 3, 5000.00, 1, 2),
(3, 1, 450000.00, 2, 1),
(4, 1, 25000.00, 2, 5),
(5, 2, 5000.00, 3, 2),
(6, 1, 15000.00, 3, 3),
(7, 1, 80000.00, 4, 4),
(8, 2, 12000.00, 4, 3),
(9, 1, 25000.00, 5, 5),
(10, 2, 5000.00, 5, 2)
ON DUPLICATE KEY UPDATE quantite=VALUES(quantite),
prixUnitaire=VALUES(prixUnitaire), idVente=VALUES(idVente), idProduit=VALUES(idProduit);

INSERT INTO FACTURE
(idFacture, referenceFacture, dateFacture, montantTotal, statutReglement, idVente) VALUES
(1, 'FAC-2026-001', '2026-11-01', 915000.00, 'PARTIELLEMENT_PAYEE', 1),
(2, 'FAC-2026-002', '2026-11-05', 475000.00, 'NON_PAYEE', 2),
(3, 'FAC-2026-003', '2026-11-15', 25000.00, 'PAYEE', 3),
(4, 'FAC-2026-004', '2026-11-20', 104000.00, 'PAYEE', 4),
(5, 'FAC-2026-005', '2026-11-25', 35000.00, 'NON_PAYEE', 5)
ON DUPLICATE KEY UPDATE referenceFacture=VALUES(referenceFacture),
dateFacture=VALUES(dateFacture), montantTotal=VALUES(montantTotal),
statutReglement=VALUES(statutReglement), idVente=VALUES(idVente);

INSERT INTO PAIEMENT (idPaiement, datePaiement, montant, modePaiement, idFacture) VALUES
(1, '2026-11-02 10:00:00', 500000.00, 'VIREMENT', 1),
(2, '2026-11-16 09:00:00', 25000.00, 'ESPECES', 3),
(3, '2026-11-21 11:00:00', 104000.00, 'MOBILE_MONEY', 4)
ON DUPLICATE KEY UPDATE datePaiement=VALUES(datePaiement),
montant=VALUES(montant), modePaiement=VALUES(modePaiement), idFacture=VALUES(idFacture);

INSERT INTO COMMANDE_FOURNISSEUR
(idCommande, dateCommande, statut, montantTotal, idFournisseur, idEmploye) VALUES
(1, '2026-10-25 08:30:00', 'RECUE', 950000.00, 1, 3),
(2, '2026-11-10 10:00:00', 'ENVOYEE', 300000.00, 2, 3)
ON DUPLICATE KEY UPDATE dateCommande=VALUES(dateCommande), statut=VALUES(statut),
montantTotal=VALUES(montantTotal), idFournisseur=VALUES(idFournisseur),
idEmploye=VALUES(idEmploye);

INSERT INTO LIGNE_COMMANDE
(idLigneCommande, quantiteCommandee, prixUnitaire, idCommande, idProduit) VALUES
(1, 2, 400000.00, 1, 1),
(2, 30, 3000.00, 1, 2),
(3, 5, 20000.00, 2, 5),
(4, 5, 40000.00, 2, 4)
ON DUPLICATE KEY UPDATE quantiteCommandee=VALUES(quantiteCommandee),
prixUnitaire=VALUES(prixUnitaire), idCommande=VALUES(idCommande), idProduit=VALUES(idProduit);

-- ============================================================================
-- PARTIE 3 : VERIFICATION RAPIDE DES DONNEES
-- ============================================================================

SELECT 'EMPLOYE' AS table_verifiee, COUNT(*) AS nombre_enregistrements FROM EMPLOYE
UNION ALL SELECT 'CLIENT', COUNT(*) FROM CLIENT
UNION ALL SELECT 'FOURNISSEUR', COUNT(*) FROM FOURNISSEUR
UNION ALL SELECT 'PRODUIT', COUNT(*) FROM PRODUIT
UNION ALL SELECT 'STOCK', COUNT(*) FROM STOCK
UNION ALL SELECT 'VENTE', COUNT(*) FROM VENTE
UNION ALL SELECT 'LIGNE_VENTE', COUNT(*) FROM LIGNE_VENTE
UNION ALL SELECT 'FACTURE', COUNT(*) FROM FACTURE
UNION ALL SELECT 'PAIEMENT', COUNT(*) FROM PAIEMENT
UNION ALL SELECT 'COMMANDE_FOURNISSEUR', COUNT(*) FROM COMMANDE_FOURNISSEUR
UNION ALL SELECT 'LIGNE_COMMANDE', COUNT(*) FROM LIGNE_COMMANDE;

-- ============================================================================
-- PARTIE 4 : LES 10 REQUETES DE GESTION
-- ============================================================================

-- REQUETE 1 : Top 5 des produits les plus vendus (quantites vendues).
SELECT
    p.idProduit,
    p.reference,
    p.designation,
    SUM(lv.quantite) AS quantiteTotaleVendue
FROM PRODUIT p
INNER JOIN LIGNE_VENTE lv ON lv.idProduit = p.idProduit
INNER JOIN VENTE v ON v.idVente = lv.idVente
WHERE v.statut = 'VALIDEE'
GROUP BY p.idProduit, p.reference, p.designation
ORDER BY quantiteTotaleVendue DESC
LIMIT 5;

-- REQUETE 2 : Clients ayant effectue moins de 3 achats (y compris zero achat).
SELECT
    c.idClient,
    c.nom,
    c.prenoms,
    COUNT(v.idVente) AS nombreAchats
FROM CLIENT c
LEFT JOIN VENTE v
    ON v.idClient = c.idClient
   AND v.statut = 'VALIDEE'
GROUP BY c.idClient, c.nom, c.prenoms
HAVING COUNT(v.idVente) < 3
ORDER BY nombreAchats ASC, c.nom ASC;

-- REQUETE 3 : Nombre de ventes et montant total des ventes par commercial.
SELECT
    e.idEmploye,
    e.nom,
    e.prenoms,
    COUNT(v.idVente) AS nombreVentes,
    COALESCE(SUM(v.montantTotal), 0) AS montantTotalVentes
FROM EMPLOYE e
LEFT JOIN VENTE v
    ON v.idEmploye = e.idEmploye
   AND v.statut = 'VALIDEE'
GROUP BY e.idEmploye, e.nom, e.prenoms
ORDER BY montantTotalVentes DESC;

-- REQUETE 4 : Liste des fournisseurs.
SELECT
    idFournisseur,
    nom,
    telephone,
    adresse,
    email
FROM FOURNISSEUR
ORDER BY nom;

-- REQUETE 5 : Produits qui n'ont jamais ete vendus.
SELECT
    p.idProduit,
    p.reference,
    p.designation,
    p.prixUnitaire
FROM PRODUIT p
WHERE NOT EXISTS (
    SELECT 1
    FROM LIGNE_VENTE lv
    INNER JOIN VENTE v ON v.idVente = lv.idVente
    WHERE lv.idProduit = p.idProduit
      AND v.statut = 'VALIDEE'
)
ORDER BY p.designation;

-- REQUETE 6 : Factures non payees ou partiellement payees.
-- Le solde est calcule a partir des paiements enregistres.
SELECT
    f.idFacture,
    f.referenceFacture,
    f.dateFacture,
    c.nom AS nomClient,
    f.montantTotal,
    COALESCE(SUM(p.montant), 0) AS montantPaye,
    f.montantTotal - COALESCE(SUM(p.montant), 0) AS resteAPayer,
    CASE
        WHEN COALESCE(SUM(p.montant), 0) = 0 THEN 'NON PAYEE'
        ELSE 'PARTIELLEMENT PAYEE'
    END AS situation
FROM FACTURE f
INNER JOIN VENTE v ON v.idVente = f.idVente
INNER JOIN CLIENT c ON c.idClient = v.idClient
LEFT JOIN PAIEMENT p ON p.idFacture = f.idFacture
GROUP BY f.idFacture, f.referenceFacture, f.dateFacture, c.nom, f.montantTotal
HAVING resteAPayer > 0
ORDER BY f.dateFacture;

-- REQUETE 7 : Montant total des paiements recus.
SELECT
    COALESCE(SUM(montant), 0) AS totalPaiementsRecus
FROM PAIEMENT;

-- REQUETE 8 : Ventes effectuees entre deux dates.
-- Modifier les deux valeurs ci-dessous selon la periode souhaitee.
SET @date_debut = '2026-11-01 00:00:00';
SET @date_fin   = '2026-11-30 23:59:59';

SELECT
    v.idVente,
    v.dateVente,
    CONCAT(c.nom, ' ', COALESCE(c.prenoms, '')) AS client,
    CONCAT(e.nom, ' ', e.prenoms) AS commercial,
    v.montantTotal,
    v.statut
FROM VENTE v
INNER JOIN CLIENT c ON c.idClient = v.idClient
INNER JOIN EMPLOYE e ON e.idEmploye = v.idEmploye
WHERE v.dateVente BETWEEN @date_debut AND @date_fin
ORDER BY v.dateVente;

-- REQUETE 9 : Meilleur client selon le montant total de ses achats.
SELECT
    c.idClient,
    c.nom,
    c.prenoms,
    COUNT(v.idVente) AS nombreAchats,
    SUM(v.montantTotal) AS montantTotalAchats
FROM CLIENT c
INNER JOIN VENTE v ON v.idClient = c.idClient
WHERE v.statut = 'VALIDEE'
GROUP BY c.idClient, c.nom, c.prenoms
ORDER BY montantTotalAchats DESC
LIMIT 1;

-- REQUETE 10 : Chiffre d'affaires (revenu des ventes) par commercial.
SELECT
    e.idEmploye,
    e.nom,
    e.prenoms,
    COALESCE(SUM(v.montantTotal), 0) AS chiffreAffaires
FROM EMPLOYE e
LEFT JOIN VENTE v
    ON v.idEmploye = e.idEmploye
   AND v.statut = 'VALIDEE'
GROUP BY e.idEmploye, e.nom, e.prenoms
ORDER BY chiffreAffaires DESC;

-- ============================================================================
-- FIN DU SCRIPT
-- ============================================================================
