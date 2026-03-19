-- audit.sql
-- Étape 5 : Audit et statistiques (Version École - TIC-DAT3)

USE monstermon;

-- 1) Obtenez la liste des monsters capturés, classée par date de capture (du plus récent au plus ancien).
-- J'utilise l'opérateur SELECT pour extraire les colonnes de la table MONSTER. J'applique une condition WHERE sur mode_obtention pour ne garder que les 'Capture'. Enfin, j'utilise ORDER BY sur date_obtention avec le mot-clé DESC pour trier du plus récent au plus ancien.
SELECT nom, date_obtention, mode_obtention
FROM MONSTER
WHERE mode_obtention = 'Capture'
ORDER BY date_obtention DESC;

-- 2) Calculez le nombre de monsters par type, avec deux colonnes nommées respectivement “Type” et “Nombre”.
-- J'utilise l'opérateur SELECT associé à la fonction d'agrégation COUNT(*) renommée 'Nombre'. Je fais des jointures (JOIN) entre MONSTER, ESPECE et TYPE_ELEMENTAIRE pour récupérer le libelle du type (renommé 'Type'). J'utilise GROUP BY pour regrouper les résultats par type.
SELECT t.libelle AS 'Type', COUNT(m.id_monster) AS 'Nombre'
FROM MONSTER m
JOIN ESPECE e ON m.id_espece = e.id_espece
JOIN TYPE_ELEMENTAIRE t ON e.code_type = t.code_type
GROUP BY t.libelle;

-- 3) Pour chaque monster, affichez le nom et le prénom de son dresseur dans un seul champ nommé “dresseur”. Si un monster n'est associé à aucun dresseur, indiquez “aucun” dans ce champ.
-- J'utilise l'opérateur SELECT et la fonction IFNULL associée à CONCAT pour fusionner le prénom et le nom du dresseur. Si le résultat de la jointure externe (LEFT JOIN) avec la table DRESSEUR est nul (pas de dresseur), j'affiche la chaîne 'aucun'.
SELECT m.nom AS monster_nom, IFNULL(CONCAT(d.prenom, ' ', d.nom), 'aucun') AS 'dresseur'
FROM MONSTER m
LEFT JOIN DRESSEUR d ON m.id_dresseur = d.id_dresseur;

-- 4) Dressez la liste des ventes, en mentionnant le magasin concerné, le nom du produit vendu, le dresseur avec son nom et prénom, le prix et la date de vente, classée par date de vente décroissante.
-- J'utilise SELECT en joignant VENTE, LIGNE_VENTE, MAGASIN et DRESSEUR. J'affiche le nom du magasin, l'ID de l'item (produit), le nom complet du dresseur, le prix unitaire et la date. Je trie par date de vente DESC.
SELECT mag.nom AS magasin, lv.item_id AS produit_id, CONCAT(d.prenom, ' ', d.nom) AS dresseur, lv.prix_unitaire AS prix, v.date_vente
FROM VENTE v
JOIN LIGNE_VENTE lv ON v.id_vente = lv.id_vente
JOIN MAGASIN mag ON v.id_magasin = mag.id_magasin
JOIN DRESSEUR d ON v.id_dresseur = d.id_dresseur
ORDER BY v.date_vente DESC;

-- 5) Calculez le chiffre d'affaires total par magasin, avec une colonne “Magasin” et une autre nommée “CA”. Veillez à afficher tous les magasins, même ceux sans ventes.
-- J'utilise SELECT et la fonction SUM sur la colonne total de la table VENTE. J'utilise un LEFT JOIN à partir de la table MAGASIN pour garantir que tous les magasins apparaissent. J'utilise GROUP BY sur le nom du magasin.
SELECT m.nom AS 'Magasin', IFNULL(SUM(v.total), 0) AS 'CA'
FROM MAGASIN m
LEFT JOIN VENTE v ON m.id_magasin = v.id_magasin
GROUP BY m.nom;

-- 6) Obtenez la liste des espèces ayant au moins 4 monsters.
-- J'utilise SELECT pour lister les noms d'espèces. Je compte les monstres par espèce via une jointure et j'utilise la clause HAVING associée à COUNT(*) pour filtrer uniquement les groupes dont le nombre est supérieur ou égal à 4.
SELECT e.nom_espece, COUNT(m.id_monster) AS nb_monsters
FROM ESPECE e
JOIN MONSTER m ON e.id_espece = m.id_espece
GROUP BY e.nom_espece
HAVING nb_monsters >= 4;

-- 7) Identifiez les dresseurs ayant effectué ou non des quêtes, avec un minimum de 2 missions. Incluez également la date à laquelle chaque quête a été effectuée.
-- J'utilise SELECT pour afficher les dresseurs et les dates. En joignant DRESSEUR, MONSTER et PROGRESSION_MISSION, j'agrège les résultats et utilise HAVING COUNT(pm.id_mission) >= 2. Le tri se fait via ORDER BY DESC sur la date de début.
SELECT CONCAT(d.prenom, ' ', d.nom) AS dresseur, q.nom AS quete, pm.date_debut
FROM DRESSEUR d
JOIN MONSTER m ON d.id_dresseur = d.id_dresseur
JOIN PROGRESSION_MISSION pm ON m.id_monster = pm.id_monster
JOIN MISSION mi ON pm.id_mission = mi.id_mission
JOIN QUETE q ON mi.id_quete = q.id_quete
GROUP BY d.id_dresseur, q.id_quete, pm.date_debut
HAVING COUNT(pm.id_mission) >= 2
ORDER BY pm.date_debut DESC;

-- 8) Dressez la liste des dresseurs possédant plus de 3 monsters capturés de type air, qui ont remporté au moins 3 combats.
-- J'utilise SELECT en filtrant les monstres de type 'flying' ('air') via les jointures. Je joins également la table COMBAT via id_winner pour compter les victoires. J'applique HAVING pour les deux conditions (nb monstres > 3 et nb victoires >= 3).
SELECT CONCAT(d.prenom, ' ', d.nom) AS dresseur
FROM DRESSEUR d
JOIN MONSTER m ON d.id_dresseur = d.id_dresseur
JOIN ESPECE e ON m.id_espece = e.id_espece
JOIN TYPE_ELEMENTAIRE t ON e.code_type = t.code_type
WHERE m.mode_obtention = 'Capture' AND t.code_type = 'flying'
GROUP BY d.id_dresseur
HAVING COUNT(DISTINCT m.id_monster) > 3 
   AND (SELECT COUNT(*) FROM COMBAT c WHERE c.id_winner IN (SELECT id_monster FROM MONSTER WHERE id_dresseur = d.id_dresseur)) >= 3;
