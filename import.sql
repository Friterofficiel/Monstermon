-- import.sql
-- Étape 4 : Peuplement de la base de données (Version Finale Robuste)

USE monstermon;

-- Désactiver les contraintes et le mode strict pour l'import massif
SET FOREIGN_KEY_CHECKS = 0;
SET sql_mode = '';

-- --- 1. PRÉPARATION DES TABLES ---
-- On utilise DELETE FROM au lieu de TRUNCATE car TRUNCATE est interdit sur les tables liées par FK,
-- même avec FOREIGN_KEY_CHECKS=0 dans certaines configurations.

DELETE FROM TYPE_ELEMENTAIRE;
INSERT INTO TYPE_ELEMENTAIRE (code_type, libelle) VALUES
('fire', 'Feu'),
('water', 'Eau'),
('ground', 'Terre'),
('flying', 'Vol/Air');

DELETE FROM TYPE_EQUIPEMENT;
INSERT INTO TYPE_EQUIPEMENT (nom) VALUES 
('Arme'), ('Armure'), ('Accessoire'), ('Relique');

DELETE FROM OBJET;
INSERT INTO OBJET (nom, categorie, description, est_evolution) VALUES
('Potion de Vie', 'Soin', 'Restaure 20 PV', FALSE),
('Super Potion', 'Soin', 'Restaure 50 PV', FALSE),
('Pierre Feu', 'Evolution', 'Permet d''évoluer certains monstres', TRUE),
('Baie Ceriz', 'Soin', 'Soigne la paralysie', FALSE);

DELETE FROM MAGASIN;
INSERT INTO MAGASIN (nom, localisation) VALUES
('Boutique de Bourg-Palette', 'Bourg-Palette'),
('Centre Commercial d''Argenta', 'Argenta'),
('Echoppes de Clémenti-Ville', 'Clémenti-Ville');

-- --- 2. IMPORT DES CSV ---
-- On utilise '\n' et on nettoie le '\r' manuellement pour garantir une compatibilité totale WSL/Windows.

-- ARENES
LOAD DATA LOCAL INFILE '/home/vlounes/Monstermon/group-1069750/fichiers/arenes.csv'
REPLACE INTO TABLE ARENE
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id_arene, nom, @visitor_max)
SET capacite = CAST(TRIM(REPLACE(@visitor_max, '\r', '')) AS UNSIGNED);

-- QUETES
LOAD DATA LOCAL INFILE '/home/vlounes/Monstermon/group-1069750/fichiers/quetes.csv'
REPLACE INTO TABLE QUETE
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id_quete, nom, @start_date, @end_date)
SET date_debut = NULLIF(TRIM(@start_date), 'null'),
    date_fin = NULLIF(TRIM(REPLACE(@end_date, '\r', '')), 'null');

-- DRESSEURS
LOAD DATA LOCAL INFILE '/home/vlounes/Monstermon/group-1069750/fichiers/dresseurs.csv'
REPLACE INTO TABLE DRESSEUR
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id_dresseur, prenom, nom, argent, niveau, @isteacher, @idteacher)
SET id_coach = NULLIF(TRIM(REPLACE(@idteacher, '\r', '')), 'null');

-- --- 3. MONSTRES & ESPECES ---

CREATE TEMPORARY TABLE IF NOT EXISTS temp_monsters (
    id INT,
    name VARCHAR(50),
    xp INT,
    health INT,
    weight FLOAT,
    size FLOAT,
    level INT,
    caught INT,
    caught_date VARCHAR(50),
    power INT,
    specie VARCHAR(50),
    specie_type VARCHAR(20)
);
DELETE FROM temp_monsters;

LOAD DATA LOCAL INFILE '/home/vlounes/Monstermon/group-1069750/fichiers/monsters.csv'
INTO TABLE temp_monsters
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id, name, xp, health, weight, size, level, caught, caught_date, power, specie, @specie_type)
SET specie_type = TRIM(REPLACE(@specie_type, '\r', ''));

-- Extraction des espèces uniques (Nom + Type)
DELETE FROM ESPECE;
INSERT IGNORE INTO ESPECE (nom_espece, code_type)
SELECT DISTINCT specie, specie_type FROM temp_monsters;

-- Insertion des monstres avec JOIN sur Nom ET Type pour éviter les doublons d'ID
-- (Exemple : Lumiflore peut être de type 'fire' ou 'flying', il faut le bon id_espece)
DELETE FROM MONSTER;
INSERT INTO MONSTER (id_monster, nom, pv, puissance, niveau, xp, poids, taille, date_obtention, mode_obtention, id_espece)
SELECT 
    tm.id, tm.name, tm.health, tm.power, tm.level, tm.xp, tm.weight, tm.size, 
    NULLIF(tm.caught_date, 'null'), 
    IF(tm.caught=1, 'Capture', 'Sauvage'),
    e.id_espece
FROM temp_monsters tm
JOIN ESPECE e ON tm.specie = e.nom_espece AND tm.specie_type = e.code_type;

-- --- 4. EQUIPEMENTS ---

CREATE TEMPORARY TABLE IF NOT EXISTS temp_equip (
    id INT,
    name VARCHAR(100),
    type VARCHAR(50),
    damage INT,
    health INT
);
DELETE FROM temp_equip;

LOAD DATA LOCAL INFILE '/home/vlounes/Monstermon/group-1069750/fichiers/equipements.csv'
INTO TABLE temp_equip
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id, name, type, damage, @health)
SET health = CAST(TRIM(REPLACE(@health, '\r', '')) AS UNSIGNED);

DELETE FROM EQUIPEMENT;
INSERT INTO EQUIPEMENT (id_equip, nom, bonus_pv, bonus_degats, id_type_equip)
SELECT 
    te.id, te.name, te.health, te.damage, 1 -- Type par défaut 'Arme'
FROM temp_equip te;

-- --- 5. GÉNÉRATION DE DONNÉES MÉTIER ---

-- Réactiver les contraintes
SET FOREIGN_KEY_CHECKS = 1;

-- Attribution aléatoire de certains monstres aux dresseurs
UPDATE MONSTER 
SET id_dresseur = (SELECT id_dresseur FROM DRESSEUR ORDER BY RAND() LIMIT 1) 
WHERE mode_obtention = 'Capture' AND id_monster % 3 = 0;

-- Simulation de quêtes et combats (on vide avec DELETE car liés par FK)
DELETE FROM PROGRESSION_MISSION;
DELETE FROM MISSION;
INSERT INTO MISSION (nom, id_quete)
SELECT CONCAT('Mission de ', nom), id_quete FROM QUETE LIMIT 100;

DELETE FROM PARTICIPATION;
DELETE FROM COMBAT;
INSERT INTO COMBAT (type_combat, id_arene)
SELECT 'Tournoi Régional', id_arene FROM ARENE LIMIT 30;
