# Étape 1 : Recherche et analyse

Voici l'analyse des données basée strictement sur les fichiers fournis et la description du projet.

## 1. Entité : Monster
**Justification** : Élément central du jeu, utilisé pour les combats et l'aventure.
**Attributs (basés sur monster.csv)** :

| Attribut | Justification |
| :--- | :--- |
| `id` | Identifiant unique du monstre. |
| `name` | Nom du monstre. |
| `xp` | Points d'expérience. |
| `health` | Points de vie. |
| `weight` | Poids. |
| `size` | Taille. |
| `level` | Niveau actuel. |
| `caught` | Statut de capture (1 si capturé, 0 sinon). |
| `caught-date` | Date de la capture. |
| `power` | Puissance du monstre. |
| `specie` | Nom de l'espèce du monstre (ex: Lumiflore). |
| `specie-type` | Type élémentaire de l'espèce (ex: fire). |

## 2. Entité : Dresseur
**Justification** : Joueur ou personnage possédant des monstres.
**Attributs (basés sur dresseur.csv)** :

| Attribut | Justification |
| :--- | :--- |
| `id` | Identifiant unique. |
| `firstname` | Prénom. |
| `lastname` | Nom de famille. |
| `money` | Argent disponible. |
| `level` | Niveau du dresseur. |
| `isteacher` | Indique si le dresseur est un professeur. |
| `idteacher` | Identifiant du professeur (mentor) de ce dresseur. |

## 3. Entité : Arène
**Justification** : Lieu pour les événements et combats.
**Attributs (basés sur arenes.csv)** :

| Attribut | Justification |
| :--- | :--- |
| `id` | Identifiant unique. |
| `name` | Nom de l'arène. |
| `visitor-max` | Capacité maximale d'accueil. |

## 4. Entité : Quête
**Justification** : Activités pour gagner de l'expérience.
**Attributs (basés sur quetes.csv)** :

| Attribut | Justification |
| :--- | :--- |
| `id` | Identifiant unique. |
| `name` | Nom de la quête. |
| `start-date` | Date de début de la quête. |
| `end-date` | Date de fin (si applicable). |

## 5. Entité : Equipement
**Justification** : Objets pour améliorer les stats des monstres.
**Attributs (basés sur equipements.csv)** :

| Attribut | Justification |
| :--- | :--- |
| `id` | Identifiant unique. |
| `name` | Nom de l'équipement. |
| `type` | Type associé (restriction). |
| `damage` | Bonus de dégâts. |
| `health` | Bonus de vie. |
