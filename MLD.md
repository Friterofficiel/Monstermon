# Étape 3 : Modèle Logique de Données (MLD)

Ce document détaille la structure relationnelle de la base de données.

## 1. Tables de référence (Noyau)

*   **TYPE_ELEMENTAIRE** (**#code_type**, libelle)
*   **ESPECE** (**#id_espece**, nom_espece, pv_base, attaque_base, degats_min, *#id_type*, *#id_evolution_vers*)
    *   *id_type* : FK vers TYPE_ELEMENTAIRE
    *   *id_evolution_vers* : FK vers ESPECE (réflexive)
*   **DRESSEUR** (**#id_dresseur**, prenom, nom, argent, niveau, *#id_coach*)
    *   *id_coach* : FK vers DRESSEUR (réflexive)
*   **MONSTER** (**#id_monster**, nom, pv, puissance, niveau, xp, poids, taille, date_obtention, mode_obtention, *#id_dresseur*, *#id_espece*)
    *   *id_dresseur* : FK vers DRESSEUR
    *   *id_espece* : FK vers ESPECE

## 2. Monde et Compétition

*   **ARENE** (**#id_arene**, nom, localisation, capacite, taille, notoriete)
*   **EVENEMENT** (**#id_event**, nom, date_debut, date_fin, cout_inscription, places_max, *#id_arene*)
    *   *id_arene* : FK vers ARENE
*   **COMBAT** (**#id_combat**, type_combat, date_debut, date_fin, *#id_event*, *#id_arene*, *#id_winner*)
    *   *id_event* : FK vers EVENEMENT (nullable si combat libre)
    *   *id_arene* : FK vers ARENE
    *   *id_winner* : FK vers MONSTER
*   **PARTICIPATION** (**#id_monster, #id_combat**, role, xp_gagne, etat_final)
    *   Table de liaison Combat-Monster (N:N)
*   **TOUR** (**#id_tour**, numero_tour, action, degats_infliges, degats_subis, *#id_combat*, *#id_monster_actif*)
    *   *id_combat* : FK vers COMBAT
    *   *id_monster_actif* : FK vers MONSTER

## 3. Quêtes et Progression

*   **QUETE** (**#id_quete**, nom, type_quete, date_debut, date_fin)
*   **MISSION** (**#id_mission**, nom, ordre, difficulte, xp_recompense, argent_recompense, *#id_quete*)
    *   *id_quete* : FK vers QUETE
*   **PROGRESSION_MISSION** (**#id_monster, #id_mission**, statut, progression, date_debut, date_fin)
    *   Table de liaison Mission-Monster (N:N)

## 4. Économie et Inventaire

*   **OBJET** (**#id_objet**, nom, categorie, description, est_evolution)
*   **INVENTAIRE** (**#id_dresseur, #id_objet**, quantite)
*   **TYPE_EQUIPEMENT** (**#id_type_equip**, nom)
*   **EQUIPEMENT** (**#id_equip**, nom, bonus_pv, bonus_degats, rarete, *#id_arene*, * #id_type_equip*)
    *   *id_arene* : FK vers ARENE (chaque équipement est propre à une arène)
    *   *id_type_equip* : FK vers TYPE_EQUIPEMENT
*   **PORTE_EQUIPEMENT** (**#id_monster, #id_equip**, date_equipement, date_desequipement)
*   **MAGASIN** (**#id_magasin**, nom, localisation, delai_reappro)
*   **VENTE** (**#id_vente**, date_vente, total, *#id_magasin*, *#id_dresseur*)
*   **LIGNE_VENTE** (**#id_ligne**, *#id_vente*, item_id, item_type, quantite, prix_unitaire)
    *   *item_type* : Enum ('OBJET', 'EQUIPEMENT', 'ESPECE')
*   **STOCK** (**#id_magasin**, item_id, item_type, quantite)
    *   *item_type* : Enum ('OBJET', 'EQUIPEMENT', 'ESPECE')
