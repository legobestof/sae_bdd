# Dictionnaire des données

| Table | Attributs | Rôle |
|---|---|---|
| PATIENT | id_patient UUID | Identifiant pseudonymisé ; aucune donnée nominative |
| PARCOURS | id_parcours, id_patient | Parcours unique d'un patient |
| COMPETENCE | id_competence, libelle | Référentiel des compétences |
| TYPE_RDV | id_type_rdv, duree_minutes, besoins, id_competence | Durée, besoins et compétence requise |
| ETAPE | id_etape, id_parcours, id_type_rdv, ordre, délais | Étape ordonnée du parcours |
| PRATICIEN | id_praticien |
| PRATICIEN_COMPETENCE | id_practicien , id_competence |
| UTILISATEUR | id_utilisateur, login, mot_de_passe_hash, role, id_patient nullable, id_praticien nullable | Compte d'authentification et rôle ; lié à un patient ou un praticien |
| SALLE | id_salle, type, capacite | Salle, type et capacité |
| CATEGORIE_EQUIPEMENT | categorie | Référentiel des catégories |
| EQUIPEMENT | id_equipement, categorie | Équipement physique et sa catégorie |
| TYPE_RDV_SALLE | id_type_rdv, id_salle | Compatibilité type de RDV / salle |
| TYPE_RDV_EQUIPEMENT | id_type_rdv, categorie | Catégories nécessaires à un type de RDV |

| DISPONIBILITE_* | id_disponibilite, ressource, debut, fin | Plages de disponibilité |
| RENDEZ_VOUS | id_rdv, id_etape, id_praticien, id_salle, id_equipement nullable, date_rdv, heures | Affectation planifiée |
