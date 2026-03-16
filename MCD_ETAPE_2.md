# Étape 2 : Modélisation - Modèle Conceptuel de Données (MCD) - Vue Globale

Ce document présente la vue d'ensemble du Modèle Conceptuel de Données (MCD) pour le projet Monstermon. Conformément aux retours, ce modèle utilise un formalisme unique (Merise) pour représenter l'intégralité du système sans fragmentation.

## 1. Schéma Global MCD

```mermaid
erDiagram
    %% --- Entités ---
    DRESSEUR {
        string prenom
        string nom
        float argent
        int niveau
    }
    MONSTER {
        string nom
        int pv
        int puissance
        int niveau
        int xp
        float poids
        float taille
        datetime date_obtention
        string mode_obtention
    }
    ESPECE {
        string nom_espece
        int pv_base
        int attaque_base
        int degats_min
    }
    TYPE_ELEMENTAIRE {
        string code_type
        string libelle
    }
    ARENE {
        string nom
        string localisation
        int capacite_spectateurs
        string taille
        int notoriete
    }
    EVENEMENT {
        string nom
        datetime date_debut
        datetime date_fin
        float cout_inscription
        int places_max
    }
    COMBAT {
        string type_combat
        datetime date_debut
        datetime date_fin
    }
    TOUR {
        int numero_tour
        string action
        int degats_infliges
        int degats_subis
    }
    QUETE {
        string nom
        string type_quete
        datetime date_debut
        datetime date_fin
    }
    MISSION {
        string nom
        int ordre
        int difficulte
        int xp_recompense
        float argent_recompense
    }
    MAGASIN {
        string nom
        string localisation
        int delai_reapprovisionnement
    }
    OBJET {
        string nom
        string categorie
        string description
        boolean est_objet_evolution
    }
    EQUIPEMENT {
        string nom
        int bonus_pv
        int bonus_degats
        string rarete
    }
    TYPE_EQUIPEMENT {
        string nom
    }

    %% --- Associations et Cardinalités ---
    
    %% Cœur : Dresseur & Monster
    DRESSEUR ||--o{ MONSTER : "possede"
    DRESSEUR |o--o{ DRESSEUR : "coache"
    ESPECE ||--o{ MONSTER : "definit"
    TYPE_ELEMENTAIRE ||--o{ ESPECE : "caracterise"
    ESPECE |o--o| ESPECE : "evolue_en"

    %% Monde : Combat & Arène
    ARENE ||--|{ EVENEMENT : "abrite"
    EVENEMENT |o--o{ COMBAT : "organise"
    ARENE ||--o{ COMBAT : "accueille"
    COMBAT ||--|{ TOUR : "est detaille en"
    MONSTER ||--o{ TOUR : "agit dans"
    
    %% Relations N:N (Associations avec propriétés)
    MONSTER ||--o{ PARTICIPATION : "prend part"
    COMBAT ||--o{ PARTICIPATION : "regroupe"
    %% PARTICIPATION properties: role, xp_gagne, etat_final
    
    DRESSEUR ||--o{ INSCRIPTION : "effectue"
    EVENEMENT ||--o{ INSCRIPTION : "concerne"
    %% INSCRIPTION properties: date_inscription, montant_paye, statut

    %% Quêtes & Missions
    QUETE ||--|{ MISSION : "segmentee"
    MONSTER ||--o{ PROGRESSION : "realise"
    MISSION ||--o{ PROGRESSION : "objectif"
    %% PROGRESSION properties: statut, progression, date_debut, date_fin
    MISSION |o--o{ OBJET : "recompense"

    %% Économie & Inventaire
    DRESSEUR ||--o{ INVENTAIRE : "possede"
    OBJET ||--o{ INVENTAIRE : "stocke"
    %% INVENTAIRE properties: quantite

    MAGASIN ||--o{ VENTE : "realise"
    DRESSEUR ||--o{ VENTE : "conclut"
    VENTE ||--|{ LIGNE_VENTE : "detaille"
    LIGNE_VENTE }|--o| OBJET : "concerne_objet"
    LIGNE_VENTE }|--o| EQUIPEMENT : "concerne_equip"
    LIGNE_VENTE }|--o| ESPECE : "concerne_monst"

    MAGASIN ||--o{ STOCK : "detient"
    STOCK }|--o| OBJET : "ref_objet"
    STOCK }|--o| EQUIPEMENT : "ref_equip"
    STOCK }|--o| ESPECE : "ref_monst"

    %% Équipement & Arène (Contrainte forte)
    ARENE ||--o{ EQUIPEMENT : "possede_unique"
    TYPE_EQUIPEMENT ||--o{ EQUIPEMENT : "classifie"
    ESPECE }|--o{ TYPE_EQUIPEMENT : "utilise"
    MONSTER ||--o{ PORTE : "equippe"
    EQUIPEMENT ||--o{ PORTE : "est_porte"
    %% PORTE properties: date_equipement, date_desequipement
```

## 2. Formalisme Merise - Justification

*   **Entités** : Chaque concept est isolé avec ses attributs propres.
*   **Relations/Associations** : Pas de clés étrangères. Les relations sont portées par les liens du schéma.
*   **Cardinalités** :
    *   `1,1` (exprimé par `||--`) : L'entité participe obligatoirement et une seule fois.
    *   `0,n` (exprimé par `--o{`) : L'entité peut participer plusieurs fois ou pas du tout.
    *   `1,n` (exprimé par `--|{`) : L'entité participe au moins une fois.
*   **Indépendance** : Le modèle est conceptuel. Les identifiants (`id_*`) ne sont pas affichés car ils sont implicites en Merise MCD (chaque entité possède son identifiant).

## 3. Analyse des Relations Multiples (Associations)

Certaines relations Merise portent des propriétés (identifiées par des commentaires dans le schéma ci-dessus). Dans une implémentation MLD (Étape 3), ces relations deviendront des tables de liaison. 
Exemples : `PARTICIPATION`, `INSCRIPTION`, `PROGRESSION`, `INVENTAIRE`, `PORTE`.
