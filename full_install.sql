-- full_install.sql
-- TIC-DAT3 / Monstermon / Étape 4 : Création, initialisation, peuplement

-- --- PARTIE 1 : CRÉATION DU SCHÉMA (schema.sql) ---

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
    delai_reappro INT DEFAULT 7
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
    role VARCHAR(50),
    xp_gagne INT DEFAULT 0,
    etat_final VARCHAR(50),
    PRIMARY KEY (id_monster, id_combat),
    FOREIGN KEY (id_monster) REFERENCES MONSTER(id_monster),
    FOREIGN KEY (id_combat) REFERENCES COMBAT(id_combat)
);

CREATE TABLE TOUR (
    id_tour INT AUTO_INCREMENT PRIMARY KEY,
    id_combat INT,
    numero_tour INT,
    action VARCHAR(100),
    id_monster_actif INT,
    FOREIGN KEY (id_combat) REFERENCES COMBAT(id_combat),
    FOREIGN KEY (id_monster_actif) REFERENCES MONSTER(id_monster)
);

CREATE TABLE PROGRESSION_MISSION (
    id_monster INT,
    id_mission INT,
    statut VARCHAR(20) DEFAULT 'En cours',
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
    item_id INT,
    item_type ENUM('OBJET', 'EQUIPEMENT', 'ESPECE'),
    quantite INT DEFAULT 1,
    prix_unitaire FLOAT DEFAULT 0,
    FOREIGN KEY (id_vente) REFERENCES VENTE(id_vente)
);

-- --- PARTIE 2 : PEUPLEMENT ET GÉNÉRATION (import.sql) ---

SET FOREIGN_KEY_CHECKS = 0;
SET sql_mode = '';

-- Données Fixes
INSERT INTO TYPE_ELEMENTAIRE (code_type, libelle) VALUES ('fire', 'Feu'), ('water', 'Eau'), ('ground', 'Terre'), ('flying', 'Vol/Air');
INSERT INTO TYPE_EQUIPEMENT (nom) VALUES ('Arme'), ('Armure'), ('Accessoire'), ('Relique');
INSERT INTO OBJET (nom, categorie, est_evolution) VALUES ('Potion', 'Soin', FALSE), ('Pierre Feu', 'Evolution', TRUE);
INSERT INTO MAGASIN (nom, localisation) VALUES ('Boutique Bourg-Palette', 'Kanto'), ('Echoppe Argenta', 'Kanto');

-- Import CSV (Chemins absolus vers les fichiers fournis)
LOAD DATA LOCAL INFILE '/home/vlounes/Monstermon/group-1069750/fichiers/arenes.csv' REPLACE INTO TABLE ARENE FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n' IGNORE 1 LINES (id_arene, nom, @v_cap) SET capacite = CAST(TRIM(REPLACE(@v_cap, '\r', '')) AS UNSIGNED);
LOAD DATA LOCAL INFILE '/home/vlounes/Monstermon/group-1069750/fichiers/quetes.csv' REPLACE INTO TABLE QUETE FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n' IGNORE 1 LINES (id_quete, nom, @v_start, @v_end) SET date_debut = NULLIF(TRIM(@v_start), 'null'), date_fin = NULLIF(TRIM(REPLACE(@v_end, '\r', '')), 'null');
LOAD DATA LOCAL INFILE '/home/vlounes/Monstermon/group-1069750/fichiers/dresseurs.csv' REPLACE INTO TABLE DRESSEUR FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n' IGNORE 1 LINES (id_dresseur, prenom, nom, argent, niveau, @v_teach, @v_coach) SET id_coach = NULLIF(TRIM(REPLACE(@v_coach, '\r', '')), 'null');

-- Import Monstres et Espèces
CREATE TEMPORARY TABLE IF NOT EXISTS temp_m (id INT, name VARCHAR(50), xp INT, health INT, weight FLOAT, size FLOAT, level INT, caught INT, c_date VARCHAR(50), power INT, specie VARCHAR(50), s_type VARCHAR(20));
LOAD DATA LOCAL INFILE '/home/vlounes/Monstermon/group-1069750/fichiers/monsters.csv' INTO TABLE temp_m FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n' IGNORE 1 LINES (id, name, xp, health, weight, size, level, caught, c_date, power, specie, @v_stype) SET s_type = TRIM(REPLACE(@v_stype, '\r', ''));

INSERT IGNORE INTO ESPECE (nom_espece, code_type) SELECT DISTINCT specie, s_type FROM temp_m;
INSERT INTO MONSTER (id_monster, nom, pv, puissance, niveau, xp, poids, taille, date_obtention, mode_obtention, id_espece)
SELECT id, name, health, power, level, xp, weight, size, NULLIF(c_date, 'null'), IF(caught=1, 'Capture', 'Sauvage'), e.id_espece FROM temp_m tm JOIN ESPECE e ON tm.specie = e.nom_espece AND tm.s_type = e.code_type;

-- Génération de données additionnelles
INSERT INTO MISSION (nom, id_quete) SELECT CONCAT('Mission ', id_quete), id_quete FROM QUETE LIMIT 50;
UPDATE MONSTER SET id_dresseur = (SELECT id_dresseur FROM DRESSEUR ORDER BY RAND() LIMIT 1) WHERE mode_obtention = 'Capture' AND id_monster % 2 = 0;

SET FOREIGN_KEY_CHECKS = 1;

-- --- INDEX ---
CREATE INDEX idx_monster_dresseur ON MONSTER(id_dresseur);
CREATE INDEX idx_espece_type ON ESPECE(code_type);
