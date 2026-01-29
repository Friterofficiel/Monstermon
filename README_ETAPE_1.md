# Étape 1 : Recherche et analyse


## Conventions

- **Clés techniques** : identifiants numériques (`id_*`) pour les entités principales.
- **Noms** : en base, on utilisera plutôt du `snake_case`. Dans ce document, on garde une notation claire, proche du métier.
- **Professeur** : un dresseur devient professeur lorsque son niveau atteint 100. Un dresseur peut choisir (ou non) un professeur, et ne peut en avoir **qu’un seul**.
- **Niveaux (incohérence du sujet)** : le texte mentionne “niveau 1 à 10” pour les monsters, mais donne aussi un exemple “niveau 22”. On conserve donc `niveau` comme entier, et la contrainte exacte sera fixée lors de l’implémentation (ou en se basant sur la consigne officielle la plus récente).
- **Combats** :
  - Il peut y avoir des combats *liés à un événement d’arène*.
  - Il peut aussi y avoir des combats “libres” **hors événement**.
  - **Contrainte du sujet** : les combats entre monsters ne donnent pas lieu à des événements mais doivent être comptabilisés → on modélise **toujours** `Combat` indépendamment.
- **Équipements** :
  - **Contrainte du sujet** : un équipement est **unique à une arène** (un équipement A ne peut pas être à la fois dans l’arène A et B).
  - Les restrictions se font par espèce / type d’équipement.

## Entités et attributs

### 1) Entité : Dresseur

**Justification** : joueur/personnage qui possède des monsters, participe aux achats/ventes, combats, quêtes, événements, et peut devenir professeur.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_dresseur` | Identifiant unique du dresseur. |
| `prenom` | Affichage / identité. |
| `nom` | Affichage / identité. |
| `argent` | Permet d’acheter/vendre, payer une inscription, recevoir des gains. |
| `niveau` | Progression du dresseur (1 → 200) et condition du statut de professeur (≥ 100). |
| `id_professeur` (nullable) | Mentor choisi (relation d’auto-référence), unique par dresseur. |

**Remarque** : `est_professeur` peut être **dérivé** de `niveau >= 100` (évite la redondance). Si le CSV fournit `isteacher`, il est importable mais idéalement non stocké (ou recalculé).

### 2) Entité : Type élémentaire

**Justification** : le type (feu/eau/terre/air) impacte combat et certaines quêtes.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_type` | Identifiant unique du type. |
| `code_type` | Code stable (`fire`, `water`, `earth`, `air`) utile côté applicatif. |
| `libelle` | Libellé humain (“Feu”, “Eau”…). |
| `description` | Aide à documenter le rôle du type. |

### 3) Entité : Espèce

**Justification** : une espèce définit un “gabarit” commun (stats de base, type), utilisé par les instances de monsters et par les évolutions.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_espece` | Identifiant unique de l’espèce. |
| `nom_espece` | Nom (ex. “Lumiflore”). |
| `id_type` | Type élémentaire de l’espèce. |
| `pv_base` | Points de vie de base (référence pour équilibrage/évolution). |
| `attaque_base` | Points d’attaque de base (sujet). |
| `degats_min` | Dégâts minimums de base (sujet). |

### 4) Entité : Règle d’évolution (Évolution)

**Justification** : formalise la transition d’une espèce vers une autre à partir d’un niveau (et potentiellement d’autres conditions).

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_evolution` | Identifiant unique de la règle. |
| `id_espece_source` | Espèce avant évolution. |
| `id_espece_cible` | Espèce après évolution. |
| `niveau_requis` | Seuil de niveau déclenchant l’évolution. |

### 5) Entité : Monster (instance)

**Justification** : créature jouable; elle appartient à un dresseur, participe aux combats, progresse (xp/niveau), équipe des objets, effectue des missions.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_monster` | Identifiant unique du monster. |
| `nom` | Nom affiché du monster. |
| `id_dresseur` | Propriétaire (chaque monster appartient à un dresseur). |
| `id_espece` | Espèce actuelle (peut changer lors d’une évolution). |
| `pv` | Points de vie (1 → 500) au moment courant / snapshot gameplay. |
| `puissance` | Points de puissance (1 → 500). |
| `niveau` | Niveau du monster (1 → 10 d’après le sujet). |
| `xp` | Points d’expérience (varie selon monster). |
| `poids` | Caractéristique de l’instance. |
| `taille` | Caractéristique de l’instance. |
| `date_obtention` | Quand le monster a été acquis (capture/achat). |
| `mode_obtention` | “CAPTURE” / “ACHAT” (utile pour audit et stats). |

**Note CSV** : les champs `specie` et `specie-type` dans `monsters.csv` sont **redondants** avec `id_espece → id_type`. Ils sont typiquement une source de dépendances transitives si on les garde en dur.

### 6) Entité : Arène

**Justification** : lieu des événements; influence les coûts; accueille des spectateurs.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_arene` | Identifiant unique. |
| `nom` | Nom de l’arène. |
| `localisation` | Impacte le coût d’inscription (sujet). |
| `capacite_spectateurs` | Capacité max de spectateurs (sujet). |
| `taille` | Entre dans le calcul des coûts / notoriété. |
| `notoriete` | Entre dans le calcul des coûts. |

### 7) Entité : Événement d’arène

**Justification** : cadre organisé de combats, avec coût d’inscription et limites de places.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_evenement` | Identifiant unique. |
| `id_arene` | Arène organisatrice. |
| `nom` | Nom de l’événement. |
| `date_debut` | Début de l’événement. |
| `date_fin` | Fin de l’événement. |
| `cout_inscription` | Prix à payer (peut être calculé mais stockable). |
| `places_max` | Nombre de places disponibles (participants). |

### 8) Entité : Inscription à un événement

**Justification** : un dresseur “paie” et réserve une place; on doit tracer la participation.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_inscription` | Identifiant unique. |
| `id_evenement` | Événement concerné. |
| `id_dresseur` | Dresseur inscrit. |
| `date_inscription` | Audit. |
| `montant_paye` | Historisation si le coût varie. |
| `statut` | Inscrit / annulé / validé. |

### 9) Entité : Combat

**Justification** : un combat existe **même hors événement**; il doit être comptabilisé et permet des gains d’XP.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_combat` | Identifiant unique. |
| `type_combat` | “EVENEMENT” / “LIBRE” (permet la contrainte du sujet). |
| `id_evenement` (nullable) | Si le combat est rattaché à un événement. |
| `id_arene` (nullable) | Où se déroule le combat (si connu). |
| `date_debut` | Début du combat. |
| `date_fin` | Fin du combat. |
| `id_monster_vainqueur` (nullable) | Résultat, si combat terminé. |

### 10) Entité : Participation à un combat

**Justification** : un combat oppose des monsters; on doit lister les participants et les gains (XP, etc.).

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_combat` | Référence du combat. |
| `id_monster` | Monster participant. |
| `role` | “A” / “B” (ou équipe) pour distinguer les camps. |
| `xp_gagne` | XP attribuée après combat. |
| `etat_final` | “GAGNE” / “PERDU” / “FUITE” / “KO”… |

### 11) Entité : Tour de combat / Action

**Justification** : le combat se déroule en tours; chaque action (“attaquer”, “défendre”, “fuir”) doit pouvoir être tracée (stats, replays, équilibrage).

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_tour` | Identifiant unique du tour/action. |
| `id_combat` | Combat concerné. |
| `numero_tour` | Ordre des tours dans le combat. |
| `id_monster_actif` | Monster qui joue. |
| `action` | “ATTAQUER” / “DEFENDRE” / “FUIR”. |
| `degats_infliges` | Pour stats et résolution du combat. |
| `degats_subis` | Pour stats. |

### 12) Entité : Quête

**Justification** : donne un cadre de progression (permanente ou ponctuelle) et des récompenses via missions.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_quete` | Identifiant unique. |
| `nom` | Nom de la quête. |
| `type_quete` | “PERMANENTE” / “PONCTUELLE” (sujet). |
| `date_debut` | Début de disponibilité (utile pour ponctuelle). |
| `date_fin` (nullable) | Fin de disponibilité (ponctuelle). |

### 13) Entité : Mission

**Justification** : une quête est composée de missions; c’est la granularité de progression d’un monster.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_mission` | Identifiant unique. |
| `id_quete` | Quête parente. |
| `nom` | Libellé de mission. |
| `ordre` | Ordre dans la quête (chaîne de missions). |
| `difficulte` | Pour équilibrage/affichage. |
| `xp_recompense` | Récompense d’XP (sujet). |
| `argent_recompense` | Récompense monétaire. |
| `id_objet_recompense` (nullable) | Certaines quêtes/missions peuvent donner des objets (ex. objets d’évolution). |
| `quantite_objet_recompense` (nullable) | Quantité d’objet attribuée. |

### 14) Entité : Progression de mission (monster ↔ mission)

**Justification** : suit l’avancement d’un monster dans les missions.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_monster` | Monster concerné. |
| `id_mission` | Mission concernée. |
| `statut` | En cours / terminé. |
| `progression` | Valeur numérique de progression (si objectif quantifié). |
| `date_debut` | Quand le monster a commencé. |
| `date_fin` (nullable) | Quand il a fini. |

### 15) Entité : Magasin

**Justification** : vend/rachète monsters et équipements; le stock dépend de la localisation/rareté/réapprovisionnement.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_magasin` | Identifiant unique. |
| `nom` | Nom du magasin. |
| `localisation` | Influence stock/prix/réassort. |
| `delai_reapprovisionnement` | Délai (heures/jours) entre réassorts. |

### 15bis) Entité : Objet (item)

**Justification** : le sujet précise que les magasins vendent des **objets** (en plus des équipements et monsters) et que certaines quêtes peuvent donner des **objets d’évolution**.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_objet` | Identifiant unique. |
| `nom` | Nom affiché. |
| `categorie` | Ex. consommable / évolution / quête. |
| `description` | Documentation de l’effet. |
| `est_objet_evolution` | Distingue les objets utilisés pour déclencher/autoriser une évolution. |

### 15ter) Entité : Inventaire dresseur (dresseur ↔ objet)

**Justification** : un dresseur peut posséder des objets (gagnés via missions ou achetés).

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_dresseur` | Dresseur propriétaire. |
| `id_objet` | Objet possédé. |
| `quantite` | Quantité détenue. |

### 16) Entité : Équipement

**Justification** : objet équipable apportant des bonus (PV/dégâts), avec restrictions par espèce/type.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_equipement` | Identifiant unique. |
| `nom` | Nom affiché. |
| `bonus_pv` | Bonus de points de vie. |
| `bonus_degats` | Bonus de dégâts. |
| `rarete` | Commun/rare/légendaire (sujet évoque rareté). |
| `id_arene` | **Contrainte** : équipement unique à une arène (donc rattaché à une seule). |

### 17) Entité : Type d’équipement

**Justification** : permet de gérer les “restrictions et préférences” des espèces sans lister chaque équipement un par un (plus stable).

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_type_equipement` | Identifiant unique. |
| `nom` | Ex: “Armure”, “Griffe”, “Amulette”… |

### 18) Entité : Compatibilité espèce ↔ type d’équipement

**Justification** : formalise ce qu’une espèce peut équiper (règles de compatibilité).

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_espece` | Espèce concernée. |
| `id_type_equipement` | Type d’équipement autorisé. |

### 19) Entité : Équipement porté (monster ↔ équipement)

**Justification** : savoir quel monster porte quel équipement et à quel moment.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_monster` | Monster concerné. |
| `id_equipement` | Équipement porté. |
| `date_equipement` | Historisation (quand équipé). |
| `date_desequipement` (nullable) | Historisation (quand retiré). |

### 20) Entité : Vente / transaction

**Justification** : un monster peut être obtenu par achat, et le jeu gère des achats/ventes (magasin ↔ dresseur). La vente doit être tracée.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_vente` | Identifiant unique. |
| `id_magasin` | Magasin concerné. |
| `id_dresseur` | Acheteur / vendeur. |
| `sens` | “ACHAT” (dresseur achète) / “VENTE” (dresseur revend). |
| `date_vente` | Audit. |
| `montant_total` | Total payé/reçu. |

### 21) Entité : Ligne de vente

**Justification** : une vente peut contenir plusieurs éléments (équipement(s), monster(s)).

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_vente` | Vente parente. |
| `numero_ligne` | Ordre de ligne. |
| `type_article` | “OBJET” / “EQUIPEMENT” / “MONSTER”. |
| `id_objet` (nullable) | Si la ligne porte sur un objet. |
| `id_equipement` (nullable) | Si la ligne porte sur un équipement. |
| `id_espece` (nullable) | Si la ligne porte sur un monster “à générer” d’une espèce. |
| `quantite` | Quantité (monsters souvent 1). |
| `prix_unitaire` | Pour calcul du total. |

### 22) Entité : Stock magasin

**Justification** : stock limité, variant selon localisation/rareté/réapprovisionnement.

| Attribut | Utilité / nécessité |
| :--- | :--- |
| `id_magasin` | Magasin. |
| `type_article` | “OBJET” / “EQUIPEMENT” / “MONSTER”. |
| `id_objet` (nullable) | Si stock d’objet. |
| `id_equipement` (nullable) | Si stock d’équipement. |
| `id_espece` (nullable) | Si stock de monsters (par espèce). |
| `quantite_disponible` | Limitation de stock. |
| `date_dernier_reassort` | Suivi du réassort. |

## Dépendances fonctionnelles (DF) — préparation normalisation

Les DF ci-dessous sont exprimées dans une logique “future relation (MLD)” : une **clé** doit déterminer les autres attributs.

### Dresseur

- Clé : `id_dresseur`
- DF : `id_dresseur → prenom, nom, argent, niveau, id_professeur`
- DF métier (dérivée) : `niveau ≥ 100 ⇒ est_professeur = TRUE` (attribut calculé, donc idéalement **non stocké**)

### Type élémentaire

- Clé : `id_type` (ou `code_type` si on le rend unique)
- DF : `id_type → code_type, libelle, description`
- DF alternative : `code_type → id_type, libelle, description`

### Espèce

- Clé : `id_espece`
- DF : `id_espece → nom_espece, id_type, pv_base, attaque_base, degats_min`
- DF alternative si `nom_espece` unique : `nom_espece → id_espece, id_type, pv_base, attaque_base, degats_min`

### Règle d’évolution

- Clé : `id_evolution`
- DF : `id_evolution → id_espece_source, id_espece_cible, niveau_requis`
- DF métier (si une seule évolution par espèce) : `id_espece_source → id_espece_cible, niveau_requis`
  - Si plusieurs chemins d’évolution : clé composée `(id_espece_source, niveau_requis)`.

### Monster (instance)

- Clé : `id_monster`
- DF : `id_monster → nom, id_dresseur, id_espece, pv, puissance, niveau, xp, poids, taille, date_obtention, mode_obtention`
- Dépendance transitive à éviter (si on stocke `type` en plus) :
  - `id_monster → id_espece` et `id_espece → id_type` donc `id_monster → id_type` (transitive) ⇒ ne pas dupliquer `type` dans `Monster`.

### Arène

- Clé : `id_arene`
- DF : `id_arene → nom, localisation, capacite_spectateurs, taille, notoriete`

### Événement

- Clé : `id_evenement`
- DF : `id_evenement → id_arene, nom, date_debut, date_fin, cout_inscription, places_max`

### Inscription événement

- Clé : `id_inscription` (ou composée `(id_evenement, id_dresseur)` si on interdit une double inscription)
- DF : `id_inscription → id_evenement, id_dresseur, date_inscription, montant_paye, statut`
- DF alternative (si clé composée) : `(id_evenement, id_dresseur) → date_inscription, montant_paye, statut`

### Combat

- Clé : `id_combat`
- DF : `id_combat → type_combat, id_evenement, id_arene, date_debut, date_fin, id_monster_vainqueur`

### Participation combat

- Clé composée : `(id_combat, id_monster)`
- DF : `(id_combat, id_monster) → role, xp_gagne, etat_final`

### Tour/Action de combat

- Clé possible : `(id_combat, numero_tour)` (si un seul “événement” par tour)
- DF : `(id_combat, numero_tour) → id_monster_actif, action, degats_infliges, degats_subis`

### Quête

- Clé : `id_quete`
- DF : `id_quete → nom, type_quete, date_debut, date_fin`

### Mission

- Clé : `id_mission`
- DF : `id_mission → id_quete, nom, ordre, difficulte, xp_recompense, argent_recompense, id_objet_recompense, quantite_objet_recompense`
- DF alternative si `(id_quete, ordre)` unique : `(id_quete, ordre) → id_mission, nom, difficulte, xp_recompense, argent_recompense`

### Progression mission

- Clé composée : `(id_monster, id_mission)`
- DF : `(id_monster, id_mission) → statut, progression, date_debut, date_fin`

### Magasin

- Clé : `id_magasin`
- DF : `id_magasin → nom, localisation, delai_reapprovisionnement`

### Objet

- Clé : `id_objet`
- DF : `id_objet → nom, categorie, description, est_objet_evolution`

### Inventaire dresseur

- Clé composée : `(id_dresseur, id_objet)`
- DF : `(id_dresseur, id_objet) → quantite`

### Équipement

- Clé : `id_equipement`
- DF : `id_equipement → nom, bonus_pv, bonus_degats, rarete, id_arene`
- Contrainte métier : `id_equipement` appartient à **une seule** arène (portée par `id_arene`).

### Type d’équipement

- Clé : `id_type_equipement`
- DF : `id_type_equipement → nom`

### Compatibilité espèce ↔ type d’équipement

- Clé composée : `(id_espece, id_type_equipement)`
- DF : (aucun attribut non-clé supplémentaire)

### Équipement porté

- Clé possible : `(id_monster, id_equipement, date_equipement)` (si historisation)
- DF : `(id_monster, id_equipement, date_equipement) → date_desequipement`

### Vente

- Clé : `id_vente`
- DF : `id_vente → id_magasin, id_dresseur, sens, date_vente, montant_total`

### Ligne de vente

- Clé composée : `(id_vente, numero_ligne)`
- DF : `(id_vente, numero_ligne) → type_article, id_objet, id_equipement, id_espece, quantite, prix_unitaire`

### Stock magasin

- Clé composée : `(id_magasin, type_article, id_objet, id_equipement, id_espece)` (selon l’article)
- DF : `(clé) → quantite_disponible, date_dernier_reassort`

## Normalisation (rappel rapide)

- **1NF** : attributs atomiques (pas de listes dans une colonne; ex. équipements portés ⇒ table d’association).
- **2NF** : sur les tables à clé composée, aucun attribut non-clé ne dépend d’une partie de la clé (ex. `LigneVente` dépend de `(id_vente, numero_ligne)`).
- **3NF** : pas de dépendances transitives (ex. ne pas stocker `type` dans `Monster` si `Monster → Espèce → Type`).
