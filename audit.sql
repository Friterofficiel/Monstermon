-- audit.sql
-- Étape 5 : Maîtrise des requêtes SQL
-- Ce fichier contient 8 requêtes analytiques pour auditer la base Monstermon.

USE monstermon;

-- 1. Top 5 des dresseurs les plus riches ayant un niveau supérieur à 50
-- Logique : Filtrage (WHERE), Tri (ORDER BY) et Limitation (LIMIT)
SELECT prenom, nom, argent, niveau
FROM DRESSEUR
WHERE niveau > 50
ORDER BY argent DESC
LIMIT 5;

-- 2. Nombre de monstres par espèce, trié par popularité décroissante
-- Logique : Jointure (JOIN) entre MONSTER et ESPECE, Agrégation (COUNT) et Groupement (GROUP BY)
SELECT e.nom_espece, COUNT(m.id_monster) AS nombre_monstres
FROM ESPECE e
LEFT JOIN MONSTER m ON e.id_espece = m.id_espece
GROUP BY e.id_espece, e.nom_espece
ORDER BY nombre_monstres DESC;

-- 3. Puissance moyenne des monstres par type élémentaire
-- Logique : Multiples jointures (MONSTER -> ESPECE -> TYPE_ELEMENTAIRE) et Moyenne (AVG)
SELECT t.libelle, ROUND(AVG(m.puissance), 2) AS puissance_moyenne
FROM MONSTER m
JOIN ESPECE e ON m.id_espece = e.id_espece
JOIN TYPE_ELEMENTAIRE t ON e.code_type = t.code_type
GROUP BY t.code_type, t.libelle
ORDER BY puissance_moyenne DESC;

-- 4. Liste des dresseurs qui n'ont actuellement aucun monstre
-- Logique : Jointure externe (LEFT JOIN) et filtrage des valeurs nulles (IS NULL)
SELECT d.prenom, d.nom
FROM DRESSEUR d
LEFT JOIN MONSTER m ON d.id_dresseur = m.id_dresseur
WHERE m.id_monster IS NULL;

-- 5. Revenu total généré par chaque magasin
-- Logique : Jointure entre MAGASIN et VENTE, somme des totaux (SUM)
SELECT m.nom, SUM(v.total) AS chiffre_affaires
FROM MAGASIN m
JOIN VENTE v ON m.id_magasin = v.id_magasin
GROUP BY m.id_magasin, m.nom
ORDER BY chiffre_affaires DESC;

-- 6. Les 10 monstres les plus "lourds" et leur propriétaire
-- Logique : Jointure (JOIN) et tri sur une colonne numérique (poids)
SELECT m.nom AS nom_monstre, m.poids, d.prenom AS dresseur_prenom, d.nom AS dresseur_nom
FROM MONSTER m
JOIN DRESSEUR d ON m.id_dresseur = d.id_dresseur
ORDER BY m.poids DESC
LIMIT 10;

-- 7. Nombre de quêtes en cours (n'ayant pas de date de fin)
-- Logique : Comptage avec condition restrictive sur une date (IS NULL)
SELECT COUNT(*) AS quetes_en_cours
FROM QUETE
WHERE date_fin IS NULL;

-- 8. Équipement le plus fréquent dans les arènes (par type)
-- Logique : Jointure (EQUIPEMENT -> TYPE_EQUIPEMENT), groupement et comptage
SELECT te.nom AS type_equipement, COUNT(e.id_equip) AS total_unites
FROM EQUIPEMENT e
JOIN TYPE_EQUIPEMENT te ON e.id_type_equip = te.id_type_equip
GROUP BY te.id_type_equip, te.nom
ORDER BY total_unites DESC;
