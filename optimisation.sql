-- optimisation.sql
-- Étape 6 : Optimisation et automatisation (Version École - TIC-DAT3)

USE monstermon;

-- 1) Optimiser la lecture de la table monster afin d’accélérer la recherche des monsters.
-- On crée un index sur la colonne 'nom' car c'est la recherche textuelle la plus fréquente.
CREATE INDEX idx_monster_search ON MONSTER(nom);


-- 2) Obtenir la liste des monsters en affichant 10 lignes à la fois, avec la possibilité de commencer à afficher les résultats à partir du 5ème monster.
-- Utilisation de LIMIT (nombre de lignes) et OFFSET (décalage, ici 4 pour commencer au 5ème).
SELECT * 
FROM MONSTER 
ORDER BY id_monster 
LIMIT 10 OFFSET 4;


-- 3) Créer une vue SQL nommée StatistiqueQuete.
-- Elle liste pour chaque quête : nb participants, nb missions, date début, nature, récompense, et si terminée.
CREATE OR REPLACE VIEW StatistiqueQuete AS
SELECT 
    q.id_quete,
    q.nom AS nom_quete,
    COUNT(DISTINCT pm.id_monster) AS nombre_participants,
    (SELECT COUNT(*) FROM MISSION m WHERE m.id_quete = q.id_quete) AS nombre_missions,
    q.date_debut,
    IF(q.date_fin IS NULL, 'permanente', 'temporaire') AS nature_quete,
    (SELECT SUM(xp_recompense) FROM MISSION m WHERE m.id_quete = q.id_quete) AS recompense_totale_xp,
    IF(EXISTS (SELECT 1 FROM PROGRESSION_MISSION pm2 JOIN MISSION m2 ON pm2.id_mission = m2.id_mission WHERE m2.id_quete = q.id_quete AND pm2.statut = 'Terminée'), 'Oui', 'Non') AS terminee_par_au_moins_un
FROM QUETE q
LEFT JOIN MISSION mi ON q.id_quete = mi.id_quete
LEFT JOIN PROGRESSION_MISSION pm ON mi.id_mission = pm.id_mission
GROUP BY q.id_quete, q.nom, q.date_debut, q.date_fin;


-- 4) Élaborer une procédure stockée appelée MonsterType permettant d’obtenir la liste des monsters en précisant un “type”.
DELIMITER //

CREATE PROCEDURE MonsterType(IN p_type_name VARCHAR(50))
BEGIN
    SELECT m.*, t.libelle AS type_nom
    FROM MONSTER m
    JOIN ESPECE e ON m.id_espece = e.id_espece
    JOIN TYPE_ELEMENTAIRE t ON e.code_type = t.code_type
    WHERE t.libelle = p_type_name OR e.code_type = p_type_name;
END //

DELIMITER ;
