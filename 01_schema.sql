CREATE EXTENSION IF NOT EXISTS pgcrypto;




CREATE TABLE patient (
 id_patient UUID PRIMARY KEY DEFAULT gen_random_uuid()
);
CREATE TABLE parcours (
 id_parcours BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 id_patient UUID NOT NULL UNIQUE REFERENCES patient(id_patient) ON DELETE CASCADE
);
CREATE TABLE competence (
 id_competence BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 libelle VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE type_rdv (
 id_type_rdv BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 duree_minutes INTEGER NOT NULL CHECK (duree_minutes > 0),
 besoins TEXT,
 id_competence BIGINT NOT NULL REFERENCES competence(id_competence)
);
CREATE TABLE etape (
 id_etape BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 id_parcours BIGINT NOT NULL REFERENCES parcours(id_parcours) ON DELETE CASCADE,
 id_type_rdv BIGINT NOT NULL REFERENCES type_rdv(id_type_rdv),
 ordre INTEGER NOT NULL CHECK (ordre > 0),
 delai_min_minutes INTEGER CHECK (delai_min_minutes IS NULL OR delai_min_minutes >= 0),
 delai_max_minutes INTEGER CHECK (delai_max_minutes IS NULL OR delai_max_minutes >= 0),
 UNIQUE (id_parcours, ordre),
 CHECK (delai_min_minutes IS NULL OR delai_max_minutes IS NULL OR delai_min_minutes <= delai_max_minutes)
);
CREATE TABLE praticien (
 id_praticien BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
);
CREATE TABLE salle (
 id_salle BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 type VARCHAR(100) NOT NULL,
 capacite INTEGER NOT NULL CHECK (capacite > 0)
);
CREATE TABLE categorie_equipement (
 categorie VARCHAR(100) PRIMARY KEY
);
CREATE TABLE equipement (
 id_equipement BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 categorie VARCHAR(100) NOT NULL REFERENCES categorie_equipement(categorie)
);
CREATE TABLE type_rdv_salle (
 id_type_rdv BIGINT REFERENCES type_rdv(id_type_rdv) ON DELETE CASCADE,
 id_salle BIGINT REFERENCES salle(id_salle) ON DELETE CASCADE,
 PRIMARY KEY (id_type_rdv, id_salle)
);
CREATE TABLE type_rdv_equipement (
 id_type_rdv BIGINT REFERENCES type_rdv(id_type_rdv) ON DELETE CASCADE,
 categorie VARCHAR(100) REFERENCES categorie_equipement(categorie),
 PRIMARY KEY (id_type_rdv, categorie)
);
CREATE TABLE disponibilite_patient (
 id_disponibilite BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 id_patient UUID NOT NULL REFERENCES patient(id_patient) ON DELETE CASCADE,
 debut TIMESTAMP NOT NULL, fin TIMESTAMP NOT NULL, CHECK (debut < fin)
);
CREATE TABLE disponibilite_praticien (
 id_disponibilite BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 id_praticien BIGINT NOT NULL REFERENCES praticien(id_praticien) ON DELETE CASCADE,
 debut TIMESTAMP NOT NULL, fin TIMESTAMP NOT NULL, CHECK (debut < fin)
);
CREATE TABLE disponibilite_salle (
 id_disponibilite BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 id_salle BIGINT NOT NULL REFERENCES salle(id_salle) ON DELETE CASCADE,
 debut TIMESTAMP NOT NULL, fin TIMESTAMP NOT NULL, CHECK (debut < fin)
);
CREATE TABLE disponibilite_equipement (
 id_disponibilite BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 id_equipement BIGINT NOT NULL REFERENCES equipement(id_equipement) ON DELETE CASCADE,
 debut TIMESTAMP NOT NULL, fin TIMESTAMP NOT NULL, CHECK (debut < fin)
);
CREATE TABLE planning (
    id_planning BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom VARCHAR(150) NOT NULL
);
CREATE TABLE rendez_vous (
 id_rdv BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 id_planning BIGINT NOT NULL REFERENCES planning(id_planning) ON DELETE CASCADE,
 id_etape BIGINT NOT NULL REFERENCES etape(id_etape) ON DELETE CASCADE,
 id_praticien BIGINT NOT NULL REFERENCES praticien(id_praticien),
 id_salle BIGINT NOT NULL REFERENCES salle(id_salle),
 id_equipement BIGINT REFERENCES equipement(id_equipement),
 date_rdv DATE NOT NULL,
 heure_debut TIME NOT NULL,
 heure_fin TIME NOT NULL,
 CHECK (heure_debut < heure_fin),
 UNIQUE (id_etape, id_planning)
);

CREATE TABLE praticien_competence (
 id_praticien BIGINT NOT NULL REFERENCES praticien(id_praticien) ON DELETE CASCADE,
 id_competence BIGINT NOT NULL REFERENCES competence(id_competence) ON DELETE CASCADE,
 PRIMARY KEY (id_praticien, id_competence)
);


CREATE TABLE utilisateur (
  id_utilisateur BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  login VARCHAR(100) NOT NULL UNIQUE,
  mot_de_passe_hash TEXT NOT NULL,
  role VARCHAR(20) NOT NULL
       CHECK (role IN ('PATIENT','PRATICIEN','PLANIFICATEUR','ADMIN')),
  id_patient   UUID   UNIQUE REFERENCES patient(id_patient)     ON DELETE CASCADE,
  id_praticien BIGINT UNIQUE REFERENCES praticien(id_praticien) ON DELETE CASCADE,
  CHECK (
    (role = 'PATIENT'   AND id_patient   IS NOT NULL AND id_praticien IS NULL) OR
    (role = 'PRATICIEN' AND id_praticien IS NOT NULL AND id_patient   IS NULL) OR
    (role IN ('PLANIFICATEUR','ADMIN') AND id_patient IS NULL AND id_praticien IS NULL)
  )
);



CREATE INDEX idx_etape_parcours ON etape(id_parcours);
CREATE INDEX idx_rdv_date ON rendez_vous(date_rdv);
CREATE INDEX idx_rdv_praticien_date ON rendez_vous(id_praticien, date_rdv);
CREATE INDEX idx_rdv_salle_date ON rendez_vous(id_salle, date_rdv);
CREATE INDEX idx_rdv_equipement_date ON rendez_vous(id_equipement, date_rdv);
