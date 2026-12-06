INSERT INTO patient DEFAULT VALUES;
INSERT INTO patient DEFAULT VALUES;
INSERT INTO competence (libelle) VALUES ('Cardiologie'), ('Radiologie');
INSERT INTO type_rdv (duree_minutes, besoins, id_competence) VALUES
 (30, 'Consultation médicale', 1),
 (45, 'Examen nécessitant un appareil d''imagerie', 2);
INSERT INTO praticien DEFAULT VALUES;
INSERT INTO praticien DEFAULT VALUES;
INSERT INTO praticien_competence VALUES (1,1), (2,2);
INSERT INTO salle (type, capacite) VALUES ('Consultation', 2), ('Imagerie', 1);
INSERT INTO categorie_equipement (categorie) VALUES ('Echographie'), ('Scanner');
INSERT INTO equipement (categorie) VALUES ('Echographie'), ('Scanner');
INSERT INTO type_rdv_salle VALUES (1,1), (2,2);
INSERT INTO type_rdv_equipement VALUES (2,'Scanner');
INSERT INTO parcours (id_patient) SELECT id_patient FROM patient ORDER BY id_patient LIMIT 1;
INSERT INTO etape (id_parcours,id_type_rdv,ordre,delai_min_minutes,delai_max_minutes)
 VALUES (1,1,1,NULL,NULL), (1,2,2,30,240);
INSERT INTO disponibilite_patient (id_patient,debut,fin)
 SELECT id_patient,'2026-12-01 08:00','2026-12-01 18:00' FROM patient ORDER BY id_patient LIMIT 1;
INSERT INTO disponibilite_praticien (id_praticien,debut,fin) VALUES
 (1,'2026-12-01 08:00','2026-12-01 18:00'),(2,'2026-12-01 08:00','2026-12-01 18:00');
INSERT INTO disponibilite_salle (id_salle,debut,fin) VALUES
 (1,'2026-12-01 08:00','2026-12-01 18:00'),(2,'2026-12-01 08:00','2026-12-01 18:00');
INSERT INTO disponibilite_equipement (id_equipement,debut,fin) VALUES
 (1,'2026-12-01 08:00','2026-12-01 18:00'),(2,'2026-12-01 08:00','2026-12-01 18:00');

INSERT INTO planning (nom) VALUES ('Planning initial');

INSERT INTO rendez_vous
(id_planning, id_etape, id_praticien, id_salle, id_equipement, date_rdv, heure_debut, heure_fin)
VALUES
(1, 1, 1, 1, NULL, '2026-12-01', '09:00', '09:30'),
(1, 2, 2, 2, 2, '2026-12-01', '10:15', '11:00');

INSERT INTO utilisateur (login, mot_de_passe_hash, role, id_patient, id_praticien) VALUES
 ('admin',  crypt('admin123',  gen_salt('bf')), 'ADMIN',         NULL, NULL),
 ('planif', crypt('planif123', gen_salt('bf')), 'PLANIFICATEUR', NULL, NULL),
 ('dr1',    crypt('dr123',     gen_salt('bf')), 'PRATICIEN',     NULL, 1);

INSERT INTO utilisateur (login, mot_de_passe_hash, role, id_patient)
SELECT 'patient1', crypt('pat123', gen_salt('bf')), 'PATIENT', id_patient
FROM patient ORDER BY id_patient LIMIT 1;