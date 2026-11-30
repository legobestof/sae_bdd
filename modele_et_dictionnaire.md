# Base de données PostgreSQL — SAÉ Parcours de soins ambulatoires

## 1. Présentation et périmètre

Cette base centralise les données nécessaires à la planification : patients pseudonymisés, praticiens, spécialités, salles, équipements, types de rendez-vous, parcours, étapes, disponibilités et plannings sauvegardés.

Elle suit le flux demandé dans les supports : le backend lit les données, prépare les objets transmis au solveur, récupère la solution puis l'enregistre. L'interface et le solveur ne se connectent pas directement à PostgreSQL.

Les données d'exemple sont synthétiques. Aucune donnée médicale réelle n'est utilisée.

## 2. MCD — Modèle conceptuel des données

### Entités et associations (cardinalités)

- PATIENT (0,N) — possède — PARCOURS (1,1) : un parcours appartient à un seul patient ; un patient peut avoir plusieurs parcours.
- PARCOURS (1,N) — contient — ETAPE (1,1) : une étape appartient à un seul parcours et possède un rang unique dans ce parcours.
- TYPE_RENDEZ_VOUS (0,N) — caractérise — ETAPE (1,1).
- PRATICIEN (0,N) — possède — SPECIALITE (0,N), via PRATICIEN_SPECIALITE.
- TYPE_RENDEZ_VOUS (0,N) — requiert — SPECIALITE (0,N), via TYPE_RDV_SPECIALITE.
- TYPE_RENDEZ_VOUS (0,N) — accepte — TYPE_SALLE (0,N), via TYPE_RDV_SALLE.
- SALLE (0,N) — contient — EQUIPEMENT (0,N), via SALLE_EQUIPEMENT.
- TYPE_RENDEZ_VOUS (0,N) — nécessite — EQUIPEMENT (0,N), via TYPE_RDV_EQUIPEMENT.
- PATIENT, PRATICIEN, SALLE et EQUIPEMENT possèdent chacun leurs propres créneaux de disponibilité.
- PLANNING (0,N) — contient — RENDEZ_VOUS (1,1).
- ETAPE (0,N) — est planifiée par — RENDEZ_VOUS (1,1) : une étape peut apparaître dans plusieurs versions de planning, mais une seule fois dans un même planning.
- PRATICIEN (0,N), SALLE (0,N) — sont affectés à — RENDEZ_VOUS (1,1).
- RENDEZ_VOUS (0,N) — mobilise — EQUIPEMENT (0,N), via RENDEZ_VOUS_EQUIPEMENT.

### Diagramme MCD (Mermaid)

```mermaid
erDiagram
    PATIENT ||--o{ PARCOURS : possede
    PARCOURS ||--|{ ETAPE : contient
    TYPE_RENDEZ_VOUS ||--o{ ETAPE : definit
    PRATICIEN ||--o{ PRATICIEN_SPECIALITE : associe
    SPECIALITE ||--o{ PRATICIEN_SPECIALITE : associe
    TYPE_RENDEZ_VOUS ||--o{ TYPE_RDV_SPECIALITE : exige
    SPECIALITE ||--o{ TYPE_RDV_SPECIALITE : rend_compatible
    TYPE_RENDEZ_VOUS ||--o{ TYPE_RDV_SALLE : accepte
    SALLE ||--o{ SALLE_EQUIPEMENT : contient
    EQUIPEMENT ||--o{ SALLE_EQUIPEMENT : equipe
    TYPE_RENDEZ_VOUS ||--o{ TYPE_RDV_EQUIPEMENT : necessite
    EQUIPEMENT ||--o{ TYPE_RDV_EQUIPEMENT : est_requis
    PLANNING ||--o{ RENDEZ_VOUS : contient
    ETAPE ||--o{ RENDEZ_VOUS : planifiee
    PRATICIEN ||--o{ RENDEZ_VOUS : affecte
    SALLE ||--o{ RENDEZ_VOUS : affectee
    RENDEZ_VOUS ||--o{ RENDEZ_VOUS_EQUIPEMENT : mobilise
    EQUIPEMENT ||--o{ RENDEZ_VOUS_EQUIPEMENT : utilise
    PATIENT ||--o{ DISPONIBILITE_PATIENT : declare
    PRATICIEN ||--o{ DISPONIBILITE_PRATICIEN : declare
    SALLE ||--o{ DISPONIBILITE_SALLE : declare
    EQUIPEMENT ||--o{ DISPONIBILITE_EQUIPEMENT : declare
```

## 3. MLD — Modèle logique relationnel

Notation : `#` = clé primaire ; `*` = clé étrangère.

- PATIENT(**#patient_id**, code_patient [U], actif, preferences, created_at)
- SPECIALITE(**#specialite_id**, nom [U], description)
- PRATICIEN(**#praticien_id**, code_praticien [U], nom_affiche, actif, capacite_jour)
- PRATICIEN_SPECIALITE(**#*praticien_id**, **#*specialite_id**, niveau)
- SALLE(**#salle_id**, code_salle [U], nom, type_salle, capacite, actif)
- EQUIPEMENT(**#equipement_id**, code_equipement [U], nom, categorie, quantite_totale, actif)
- SALLE_EQUIPEMENT(**#*salle_id**, **#*equipement_id**, quantite)
- TYPE_RENDEZ_VOUS(**#type_rdv_id**, code_type [U], libelle, duree_minutes, description, actif)
- TYPE_RDV_SPECIALITE(**#*type_rdv_id**, **#*specialite_id**)
- TYPE_RDV_SALLE(**#*type_rdv_id**, **#type_salle**)
- TYPE_RDV_EQUIPEMENT(**#*type_rdv_id**, **#*equipement_id**, quantite, obligatoire)
- DISPONIBILITE_PATIENT(**#disponibilite_id**, *patient_id*, debut, fin)
- DISPONIBILITE_PRATICIEN(**#disponibilite_id**, *praticien_id*, debut, fin)
- DISPONIBILITE_SALLE(**#disponibilite_id**, *salle_id*, debut, fin)
- DISPONIBILITE_EQUIPEMENT(**#disponibilite_id**, *equipement_id*, debut, fin, quantite_disponible)
- PARCOURS(**#parcours_id**, *patient_id*, libelle, date_creation, statut, description)
- ETAPE(**#etape_id**, *parcours_id*, *type_rdv_id*, ordre, delai_min_precedent_minutes, delai_max_precedent_minutes, commentaire)
- PLANNING(**#planning_id**, nom, date_generation, statut, score, methode, commentaire)
- RENDEZ_VOUS(**#rendez_vous_id**, *planning_id*, *etape_id*, *praticien_id*, *salle_id*, debut, fin, statut, commentaire)
- RENDEZ_VOUS_EQUIPEMENT(**#*rendez_vous_id**, **#*equipement_id**, quantite)

`[U]` signifie valeur unique. Les tables d'association utilisent une clé primaire composée des deux clés étrangères.

## 4. Dictionnaire de données

Les types ci-dessous sont ceux utilisés dans le script PostgreSQL (`BIGINT IDENTITY`, `VARCHAR`, `TEXT`, `BOOLEAN`, `SMALLINT`, `INTEGER`, `NUMERIC`, `TIMESTAMPTZ`).

| Table | Attribut | Type | Règle / signification |
|---|---|---|---|
| patient | patient_id | BIGINT | PK, identifiant technique |
| patient | code_patient | VARCHAR(30) | Obligatoire, unique, pseudonyme |
| patient | actif | BOOLEAN | Compte patient actif, défaut TRUE |
| patient | preferences | TEXT | Préférences utiles à l'optimisation, facultatif |
| patient | created_at | TIMESTAMPTZ | Date de création |
| specialite | specialite_id | BIGINT | PK |
| specialite | nom | VARCHAR(100) | Obligatoire, unique |
| specialite | description | TEXT | Description facultative |
| praticien | praticien_id | BIGINT | PK |
| praticien | code_praticien | VARCHAR(30) | Obligatoire, unique |
| praticien | nom_affiche | VARCHAR(120) | Nom fictif ou libellé affiché |
| praticien | actif | BOOLEAN | Défaut TRUE |
| praticien | capacite_jour | SMALLINT | Capacité indicative par jour, strictement positive si renseignée |
| praticien_specialite | praticien_id | BIGINT | PK partielle, FK vers praticien |
| praticien_specialite | specialite_id | BIGINT | PK partielle, FK vers specialite |
| praticien_specialite | niveau | VARCHAR(30) | Niveau/habilitation facultatif |
| salle | salle_id | BIGINT | PK |
| salle | code_salle | VARCHAR(30) | Obligatoire, unique |
| salle | nom | VARCHAR(100) | Libellé de la salle |
| salle | type_salle | VARCHAR(60) | Type utilisé pour les compatibilités |
| salle | capacite | SMALLINT | Capacité strictement positive |
| salle | actif | BOOLEAN | Défaut TRUE |
| equipement | equipement_id | BIGINT | PK |
| equipement | code_equipement | VARCHAR(30) | Obligatoire, unique |
| equipement | nom | VARCHAR(120) | Nom de l'équipement |
| equipement | categorie | VARCHAR(80) | Catégorie fonctionnelle |
| equipement | quantite_totale | SMALLINT | Nombre d'unités, > 0 |
| equipement | actif | BOOLEAN | Défaut TRUE |
| salle_equipement | salle_id | BIGINT | PK partielle, FK salle |
| salle_equipement | equipement_id | BIGINT | PK partielle, FK équipement |
| salle_equipement | quantite | SMALLINT | Quantité installée, > 0 |
| type_rendez_vous | type_rdv_id | BIGINT | PK |
| type_rendez_vous | code_type | VARCHAR(30) | Obligatoire, unique |
| type_rendez_vous | libelle | VARCHAR(120) | Libellé du rendez-vous |
| type_rendez_vous | duree_minutes | SMALLINT | Durée prévue, > 0 |
| type_rendez_vous | description | TEXT | Description facultative |
| type_rendez_vous | actif | BOOLEAN | Défaut TRUE |
| type_rdv_specialite | type_rdv_id | BIGINT | PK partielle, FK type de RDV |
| type_rdv_specialite | specialite_id | BIGINT | PK partielle, FK spécialité requise |
| type_rdv_salle | type_rdv_id | BIGINT | PK partielle, FK type de RDV |
| type_rdv_salle | type_salle | VARCHAR(60) | Type de salle compatible |
| type_rdv_equipement | type_rdv_id | BIGINT | PK partielle, FK type de RDV |
| type_rdv_equipement | equipement_id | BIGINT | PK partielle, FK équipement requis |
| type_rdv_equipement | quantite | SMALLINT | Quantité nécessaire, > 0 |
| type_rdv_equipement | obligatoire | BOOLEAN | Indique si l'équipement est obligatoire |
| disponibilite_patient | disponibilite_id | BIGINT | PK |
| disponibilite_patient | patient_id | BIGINT | FK patient |
| disponibilite_patient | debut / fin | TIMESTAMPTZ | Intervalle disponible, début < fin |
| disponibilite_praticien | disponibilite_id | BIGINT | PK |
| disponibilite_praticien | praticien_id | BIGINT | FK praticien |
| disponibilite_praticien | debut / fin | TIMESTAMPTZ | Intervalle disponible, début < fin |
| disponibilite_salle | disponibilite_id | BIGINT | PK |
| disponibilite_salle | salle_id | BIGINT | FK salle |
| disponibilite_salle | debut / fin | TIMESTAMPTZ | Intervalle disponible, début < fin |
| disponibilite_equipement | disponibilite_id | BIGINT | PK |
| disponibilite_equipement | equipement_id | BIGINT | FK équipement |
| disponibilite_equipement | debut / fin | TIMESTAMPTZ | Intervalle disponible, début < fin |
| disponibilite_equipement | quantite_disponible | SMALLINT | Nombre d'unités disponibles, > 0 |
| parcours | parcours_id | BIGINT | PK |
| parcours | patient_id | BIGINT | FK patient propriétaire du parcours |
| parcours | libelle | VARCHAR(150) | Nom du parcours |
| parcours | date_creation | TIMESTAMPTZ | Date de création |
| parcours | statut | VARCHAR(20) | A_PLANIFIER, PLANIFIE, EN_COURS, TERMINE ou ANNULE |
| parcours | description | TEXT | Description facultative |
| etape | etape_id | BIGINT | PK |
| etape | parcours_id | BIGINT | FK parcours |
| etape | type_rdv_id | BIGINT | FK type de rendez-vous |
| etape | ordre | SMALLINT | Rang > 0, unique par parcours |
| etape | delai_min_precedent_minutes | INTEGER | Délai minimal depuis l'étape précédente, en minutes |
| etape | delai_max_precedent_minutes | INTEGER | Délai maximal depuis l'étape précédente, en minutes |
| etape | commentaire | TEXT | Précision facultative |
| planning | planning_id | BIGINT | PK |
| planning | nom | VARCHAR(150) | Nom de la version de planning |
| planning | date_generation | TIMESTAMPTZ | Date de création/génération |
| planning | statut | VARCHAR(20) | BROUILLON, VALIDE, ARCHIVE ou SANS_SOLUTION |
| planning | score | NUMERIC(12,4) | Valeur objective calculée par le solveur |
| planning | methode | VARCHAR(80) | Solveur ou méthode utilisée |
| planning | commentaire | TEXT | Informations complémentaires |
| rendez_vous | rendez_vous_id | BIGINT | PK |
| rendez_vous | planning_id | BIGINT | FK planning |
| rendez_vous | etape_id | BIGINT | FK étape planifiée |
| rendez_vous | praticien_id | BIGINT | FK praticien affecté |
| rendez_vous | salle_id | BIGINT | FK salle affectée |
| rendez_vous | debut / fin | TIMESTAMPTZ | Créneau affecté, début < fin |
| rendez_vous | statut | VARCHAR(20) | PLANIFIE, CONFIRME, ANNULE ou REALISE |
| rendez_vous | commentaire | TEXT | Commentaire facultatif |
| rendez_vous_equipement | rendez_vous_id | BIGINT | PK partielle, FK rendez-vous |
| rendez_vous_equipement | equipement_id | BIGINT | PK partielle, FK équipement |
| rendez_vous_equipement | quantite | SMALLINT | Quantité mobilisée, > 0 |

## 5. MLD SQL et contraintes importantes

Le fichier `01_schema.sql` constitue la traduction physique du MLD. Il contient les clés primaires, clés étrangères, contraintes `NOT NULL`, `UNIQUE`, `CHECK`, les index et les règles anti-chevauchement.

- Une étape est unique par rang dans un parcours.
- Une étape ne peut être planifiée qu'une fois dans une même version de planning (`UNIQUE(planning_id, etape_id)`).
- Les horaires doivent respecter `debut < fin`.
- Les rendez-vous d'un même planning ne peuvent pas se chevaucher pour un même praticien ou une même salle : contraintes d'exclusion PostgreSQL.
- Les conflits d'équipements, les disponibilités, les compatibilités et les délais entre étapes doivent également être validés par le backend/solveur. Ils dépendent de plusieurs tables et ne sont pas tous garantis par une simple contrainte de ligne.

## 6. Fichiers fournis et ordre d'exécution

1. `01_schema.sql` : création des tables, relations, contraintes et index.
2. `02_seed.sql` : insertion de données fictives (5 patients, 3 praticiens, 2 salles, 4 équipements, spécialités, types de rendez-vous, parcours, étapes, disponibilités et planning d'exemple).
3. `03_requetes_test.sql` : exemples de requêtes de consultation et de contrôle.
4. `modele_et_dictionnaire.md` : MCD, MLD et dictionnaire de données.

Dans pgAdmin ou `psql`, créer d'abord une base (par exemple `sae_parcours_soins`), puis exécuter les scripts dans l'ordre.

Avec `psql` :

```bash
createdb sae_parcours_soins
psql -d sae_parcours_soins -f 01_schema.sql
psql -d sae_parcours_soins -f 02_seed.sql
psql -d sae_parcours_soins -f 03_requetes_test.sql
```

## 7. Points à confirmer avec l'équipe

- Les préférences patient sont pour le moment stockées sous forme de texte. Si le solveur doit les exploiter précisément (matin/après-midi, praticien préféré, jours exclus), il faudra les normaliser dans des tables dédiées.
- Le modèle autorise plusieurs parcours pour un patient et plusieurs versions de planning.
- Les compatibilités de praticiens passent par les spécialités. Si une habilitation très spécifique est nécessaire, elle pourra être ajoutée comme référentiel dédié.
- La capacité journalière du praticien et les quantités d'équipements sont stockées, mais leur consommation sur plusieurs rendez-vous doit être contrôlée par le solveur.
- Le guide initial mentionne la sauvegarde/recharge d'un planning ; cette version conserve les plannings et leurs rendez-vous affectés.
