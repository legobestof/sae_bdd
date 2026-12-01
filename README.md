# Base de données - Planification de parcours de soins

## Fichiers
- `01_schema.sql` : création du schéma PostgreSQL.
- `02_donnees_test.sql` : données de démonstration.
- `03_requetes_utiles.sql` : requêtes de test.
- `MLD.md` : modèle logique de données.
- `MCD.mmd` : diagramme conceptuel Mermaid.
- `UML.puml` : diagramme UML PlantUML.
- `DICTIONNAIRE_DONNEES.md` : description des tables et attributs.

## Installation
Dans `psql`, choisir la base puis exécuter :
```sql
\i 'C:/chemin/vers/01_schema.sql'
\i 'C:/chemin/vers/02_donnees_test.sql'
```
Vérifier les tables avec `\dt`, puis lancer les requêtes de `03_requetes_utiles.sql`.

## Remarques de conception
- Les patients sont identifiés par UUID pseudonymisé. Aucun nom, prénom ou date de naissance n'est stocké.
- Un seul parcours par patient.
- La table PLANNING est supprimée : date et horaires sont dans RENDEZ_VOUS.
- Un rendez-vous peut référencer zéro ou un équipement. Pour plusieurs équipements, une table de liaison sera nécessaire.
- La spécialité du praticien est un VARCHAR comparé au libellé de COMPETENCE.
- Les conflits de disponibilité, chevauchements et compatibilités détaillées doivent être validés par le solveur ou des triggers SQL. Les requêtes d'exemple montrent la détection de conflits praticien/salle.
- `TYPE_RDV.besoins` est descriptif ; les catégories d'équipements sont structurées dans `TYPE_RDV_EQUIPEMENT`.
