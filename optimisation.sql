-- optimisation.sql
-- Étape 6 : Optimisations
-- Ce fichier propose 4 solutions pour accélérer et industrialiser l'accès aux données.

USE monstermon;

-- 1. INDEXATION AVANCÉE
-- Objectif : Optimiser les recherches textuelles sur les noms de monstres et d'espèces
-- qui sont les colonnes les plus filtrées dans une application de jeu.
CREATE INDEX idx_monster_name ON MONSTER(nom);
CREATE INDEX idx_espece_name ON ESPECE(nom_espece);


-- 2. VUE ANALYTIQUE (READ REPLICAS ORIENTED)
-- Objectif : Simplifier l'accès au classement mondial des dresseurs.
-- Évite de réécrire des jointures complexes pour les tableaux de bord.
CREATE OR REPLACE VIEW V_TOP_DRESSEURS AS
SELECT 
    d.id_dresseur,
    CONCAT(d.prenom, ' ', d.nom) AS nom_complet,
    d.niveau,
    d.argent,
    COUNT(m.id_monster) AS nb_monstres
FROM DRESSEUR d
LEFT JOIN MONSTER m ON d.id_dresseur = m.id_dresseur
GROUP BY d.id_dresseur, d.prenom, d.nom, d.niveau, d.argent
ORDER BY d.niveau DESC, d.argent DESC;


-- 3. PROCÉDURE STOCKÉE (INDUSTRIALISATION)
-- Objectif : Encapsuler la logique de capture d'un monstre par un dresseur.
-- Cela garantit l'intégrité des données en unifiant le mode d'obtention et la date.
DELIMITER //

CREATE PROCEDURE SP_CAPTURER_MONSTER(
    IN p_id_monster INT,
    IN p_id_dresseur INT
)
BEGIN
    UPDATE MONSTER 
    SET id_dresseur = p_id_dresseur,
        date_obtention = NOW(),
        mode_obtention = 'Capture'
    WHERE id_monster = p_id_monster;
END //

DELIMITER ;


-- 4. FONCTION UTILITAIRE (PERFORMANCE)
-- Objectif : Calculer rapidement la puissance totale d'une équipe de dresseur.
-- Permet d'effectuer des comparaisons de matchmaking sans rapatrier tous les monstres.
DELIMITER //

CREATE FUNCTION FN_TEAM_POWER(p_id_dresseur INT) 
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE total_p INT;
    SELECT SUM(puissance) INTO total_p 
    FROM MONSTER 
    WHERE id_dresseur = p_id_dresseur;
    RETURN IFNULL(total_p, 0);
END //

DELIMITER ;
