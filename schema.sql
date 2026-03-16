-- schema.sql
-- Étape 4 : Création de la base de données

DROP DATABASE IF EXISTS monstermon;
CREATE DATABASE monstermon;
USE monstermon;

-- --- 1. TABLES DE RÉFÉRENCE (INDÉPENDANTES) ---

CREATE TABLE TYPE_ELEMENTAIRE (
    code_type VARCHAR(10) PRIMARY KEY,
    libelle VARCHAR(50) NOT NULL
);

CREATE TABLE ARENE (
    id_arene INT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    localisation VARCHAR(100),
    capacite INT DEFAULT 0,
    taille ENUM('Petit', 'Moyen', 'Grand') DEFAULT 'Moyen',
    notoriete INT DEFAULT 0
);

CREATE TABLE QUETE (
    id_quete INT PRIMARY KEY,
    nom VARCHAR(150) NOT NULL,
    type_quete VARCHAR(50),
    date_debut DATETIME,
    date_fin DATETIME
);

CREATE TABLE OBJET (
    id_objet INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    categorie VARCHAR(50),
    description TEXT,
    est_evolution BOOLEAN DEFAULT FALSE
);

CREATE TABLE TYPE_EQUIPEMENT (
    id_type_equip INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE MAGASIN (
    id_magasin INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    localisation VARCHAR(100),
    delai_reappro INT DEFAULT 7 -- en jours
);

-- --- 2. TABLES AVEC DÉPENDANCES (FK) ---

CREATE TABLE ESPECE (
    id_espece INT AUTO_INCREMENT PRIMARY KEY,
    nom_espece VARCHAR(50) NOT NULL,
    pv_base INT DEFAULT 10,
    attaque_base INT DEFAULT 5,
    degats_min INT DEFAULT 1,
    code_type VARCHAR(10),
    id_evolution_vers INT NULL,
    FOREIGN KEY (code_type) REFERENCES TYPE_ELEMENTAIRE(code_type),
    FOREIGN KEY (id_evolution_vers) REFERENCES ESPECE(id_espece)
);

CREATE TABLE DRESSEUR (
    id_dresseur INT PRIMARY KEY,
    prenom VARCHAR(50) NOT NULL,
    nom VARCHAR(50) NOT NULL,
    argent FLOAT DEFAULT 0.0,
    niveau INT DEFAULT 1,
    id_coach INT NULL,
    FOREIGN KEY (id_coach) REFERENCES DRESSEUR(id_dresseur)
);

CREATE TABLE MONSTER (
    id_monster INT PRIMARY KEY,
    nom VARCHAR(50) NOT NULL,
    pv INT NOT NULL,
    puissance INT DEFAULT 0,
    niveau INT DEFAULT 1,
    xp INT DEFAULT 0,
    poids FLOAT,
    taille FLOAT,
    date_obtention DATETIME,
    mode_obtention VARCHAR(50),
    id_dresseur INT,
    id_espece INT,
    FOREIGN KEY (id_dresseur) REFERENCES DRESSEUR(id_dresseur) ON DELETE CASCADE,
    FOREIGN KEY (id_espece) REFERENCES ESPECE(id_espece)
);

CREATE TABLE EQUIPEMENT (
    id_equip INT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    bonus_pv INT DEFAULT 0,
    bonus_degats INT DEFAULT 0,
    rarete ENUM('Commun', 'Rare', 'Epic', 'Légendaire') DEFAULT 'Commun',
    id_arene INT NULL,
    id_type_equip INT,
    FOREIGN KEY (id_arene) REFERENCES ARENE(id_arene),
    FOREIGN KEY (id_type_equip) REFERENCES TYPE_EQUIPEMENT(id_type_equip)
);

CREATE TABLE EVENEMENT (
    id_event INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    date_debut DATETIME,
    date_fin DATETIME,
    cout_inscription FLOAT DEFAULT 0,
    places_max INT,
    id_arene INT,
    FOREIGN KEY (id_arene) REFERENCES ARENE(id_arene)
);

CREATE TABLE COMBAT (
    id_combat INT AUTO_INCREMENT PRIMARY KEY,
    type_combat VARCHAR(50),
    date_debut DATETIME,
    date_fin DATETIME,
    id_event INT NULL,
    id_arene INT,
    id_winner INT NULL,
    FOREIGN KEY (id_event) REFERENCES EVENEMENT(id_event),
    FOREIGN KEY (id_arene) REFERENCES ARENE(id_arene),
    FOREIGN KEY (id_winner) REFERENCES MONSTER(id_monster)
);

CREATE TABLE MISSION (
    id_mission INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(150) NOT NULL,
    ordre INT DEFAULT 1,
    difficulte INT DEFAULT 1,
    xp_recompense INT DEFAULT 0,
    argent_recompense FLOAT DEFAULT 0,
    id_quete INT,
    FOREIGN KEY (id_quete) REFERENCES QUETE(id_quete)
);

-- --- 3. TABLES DE LIAISON (N:N) ---

CREATE TABLE PARTICIPATION (
    id_monster INT,
    id_combat INT,
    role VARCHAR(50), -- Attaquant, Défenseur, etc.
    xp_gagne INT DEFAULT 0,
    etat_final VARCHAR(50), -- KO, OK, Blessé
    PRIMARY KEY (id_monster, id_combat),
    FOREIGN KEY (id_monster) REFERENCES MONSTER(id_monster),
    FOREIGN KEY (id_combat) REFERENCES COMBAT(id_combat)
);

CREATE TABLE TOUR (
    id_tour INT AUTO_INCREMENT PRIMARY KEY,
    numero_tour INT NOT NULL,
    action VARCHAR(100),
    degats_infliges INT DEFAULT 0,
    degats_subis INT DEFAULT 0,
    id_combat INT,
    id_monster_actif INT,
    FOREIGN KEY (id_combat) REFERENCES COMBAT(id_combat),
    FOREIGN KEY (id_monster_actif) REFERENCES MONSTER(id_monster)
);

CREATE TABLE PROGRESSION_MISSION (
    id_monster INT,
    id_mission INT,
    statut VARCHAR(20) DEFAULT 'En cours', -- En cours, Terminée, Échouée
    progression INT DEFAULT 0,
    date_debut DATETIME,
    date_fin DATETIME,
    PRIMARY KEY (id_monster, id_mission),
    FOREIGN KEY (id_monster) REFERENCES MONSTER(id_monster),
    FOREIGN KEY (id_mission) REFERENCES MISSION(id_mission)
);

CREATE TABLE INVENTAIRE (
    id_dresseur INT,
    id_objet INT,
    quantite INT DEFAULT 1,
    PRIMARY KEY (id_dresseur, id_objet),
    FOREIGN KEY (id_dresseur) REFERENCES DRESSEUR(id_dresseur),
    FOREIGN KEY (id_objet) REFERENCES OBJET(id_objet)
);

CREATE TABLE PORTE_EQUIPEMENT (
    id_monster INT,
    id_equip INT,
    date_equipement DATETIME DEFAULT CURRENT_TIMESTAMP,
    date_desequipement DATETIME NULL,
    PRIMARY KEY (id_monster, id_equip),
    FOREIGN KEY (id_monster) REFERENCES MONSTER(id_monster),
    FOREIGN KEY (id_equip) REFERENCES EQUIPEMENT(id_equip)
);

CREATE TABLE VENTE (
    id_vente INT AUTO_INCREMENT PRIMARY KEY,
    date_vente DATETIME DEFAULT CURRENT_TIMESTAMP,
    total FLOAT DEFAULT 0,
    id_magasin INT,
    id_dresseur INT,
    FOREIGN KEY (id_magasin) REFERENCES MAGASIN(id_magasin),
    FOREIGN KEY (id_dresseur) REFERENCES DRESSEUR(id_dresseur)
);

CREATE TABLE LIGNE_VENTE (
    id_ligne INT AUTO_INCREMENT PRIMARY KEY,
    id_vente INT,
    item_id INT, -- ID de l'objet, équipement ou espèce
    item_type ENUM('OBJET', 'EQUIPEMENT', 'ESPECE'),
    quantite INT DEFAULT 1,
    prix_unitaire FLOAT DEFAULT 0,
    FOREIGN KEY (id_vente) REFERENCES VENTE(id_vente)
);

CREATE TABLE STOCK (
    id_magasin INT,
    item_id INT,
    item_type ENUM('OBJET', 'EQUIPEMENT', 'ESPECE'),
    quantite INT DEFAULT 0,
    PRIMARY KEY (id_magasin, item_id, item_type),
    FOREIGN KEY (id_magasin) REFERENCES MAGASIN(id_magasin)
);

-- --- 4. INDEX ---
CREATE INDEX idx_monster_dresseur ON MONSTER(id_dresseur);
CREATE INDEX idx_combat_date ON COMBAT(date_debut);
CREATE INDEX idx_espece_type ON ESPECE(code_type);
