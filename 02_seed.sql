INSERT INTO patient (patient_id, code_patient, preferences) VALUES
(1, 'PAT-001', 'Préfère les rendez-vous le matin'),
(2, 'PAT-002', 'Éviter les rendez-vous le mercredi'),
(3, 'PAT-003', 'Préfère regrouper les rendez-vous sur une même journée'),
(4, 'PAT-004', NULL),
(5, 'PAT-005', 'Préfère un délai court entre les étapes')
ON CONFLICT (patient_id) DO NOTHING;

INSERT INTO specialite (specialite_id, nom, description) VALUES
(1, 'Médecine générale', 'Consultations médicales générales'),
(2, 'Radiologie', 'Examens et imagerie médicale'),
(3, 'Cardiologie', 'Consultations et examens cardiologiques')
ON CONFLICT (specialite_id) DO NOTHING;

INSERT INTO praticien (praticien_id, code_praticien, nom_affiche, capacite_jour) VALUES
(1, 'PRA-001', 'Dr. Martin', 12),
(2, 'PRA-002', 'Dr. Bernard', 10),
(3, 'PRA-003', 'Dr. Petit', 8)
ON CONFLICT (praticien_id) DO NOTHING;

INSERT INTO praticien_specialite (praticien_id, specialite_id) VALUES
(1, 1), (2, 2), (3, 1), (3, 3)
ON CONFLICT DO NOTHING;

INSERT INTO salle (salle_id, code_salle, nom, type_salle, capacite) VALUES
(1, 'SAL-001', 'Salle consultation 1', 'CONSULTATION', 2),
(2, 'SAL-002', 'Salle imagerie 1', 'IMAGERIE', 2)
ON CONFLICT (salle_id) DO NOTHING;

INSERT INTO equipement (equipement_id, code_equipement, nom, categorie, quantite_totale) VALUES
(1, 'EQU-001', 'Échographe', 'IMAGERIE', 1),
(2, 'EQU-002', 'Radiographie', 'IMAGERIE', 1),
(3, 'EQU-003', 'Électrocardiographe', 'CARDIOLOGIE', 2),
(4, 'EQU-004', 'Table d’examen', 'CONSULTATION', 2)
ON CONFLICT (equipement_id) DO NOTHING;

INSERT INTO salle_equipement (salle_id, equipement_id, quantite) VALUES
(1, 4, 1), (2, 1, 1), (2, 2, 1)
ON CONFLICT DO NOTHING;

INSERT INTO type_rendez_vous (type_rdv_id, code_type, libelle, duree_minutes, description) VALUES
(1, 'CONS-INIT', 'Consultation initiale', 30, 'Première consultation du parcours'),
(2, 'IMAG-ECHO', 'Examen d’imagerie', 45, 'Examen nécessitant un équipement d’imagerie'),
(3, 'CONS-SUIVI', 'Consultation de suivi', 20, 'Consultation de suivi du parcours'),
(4, 'CARDIO-ECG', 'Électrocardiogramme', 30, 'Examen cardiologique')
ON CONFLICT (type_rdv_id) DO NOTHING;

INSERT INTO type_rdv_specialite (type_rdv_id, specialite_id) VALUES
(1, 1), (2, 2), (3, 1), (3, 3), (4, 3)
ON CONFLICT DO NOTHING;

INSERT INTO type_rdv_salle (type_rdv_id, type_salle) VALUES
(1, 'CONSULTATION'), (2, 'IMAGERIE'), (3, 'CONSULTATION'), (4, 'CONSULTATION')
ON CONFLICT DO NOTHING;

INSERT INTO type_rdv_equipement (type_rdv_id, equipement_id, quantite, obligatoire) VALUES
(1, 4, 1, FALSE), (2, 1, 1, TRUE), (4, 3, 1, TRUE)
ON CONFLICT DO NOTHING;

INSERT INTO parcours (parcours_id, patient_id, libelle, statut, description) VALUES
(1, 1, 'Parcours de suivi général', 'A_PLANIFIER', 'Parcours fictif en trois étapes'),
(2, 2, 'Parcours imagerie', 'A_PLANIFIER', 'Parcours fictif avec examen d’imagerie'),
(3, 3, 'Parcours cardiologique', 'A_PLANIFIER', 'Parcours fictif cardiologique')
ON CONFLICT (parcours_id) DO NOTHING;

INSERT INTO etape (etape_id, parcours_id, type_rdv_id, ordre, delai_min_precedent_minutes, delai_max_precedent_minutes, commentaire) VALUES
(1, 1, 1, 1, NULL, NULL, 'Consultation initiale'),
(2, 1, 2, 2, 60, 10080, 'Imagerie après consultation'),
(3, 1, 3, 3, 60, 4320, 'Consultation de suivi'),
(4, 2, 1, 1, NULL, NULL, 'Consultation initiale'),
(5, 2, 2, 2, 0, 10080, 'Examen d’imagerie'),
(6, 3, 4, 1, NULL, NULL, 'Examen cardiologique'),
(7, 3, 3, 2, 30, 4320, 'Consultation de suivi')
ON CONFLICT (etape_id) DO NOTHING;

INSERT INTO disponibilite_patient (patient_id, debut, fin)
SELECT p.patient_id, d::date + TIME '08:00', d::date + TIME '17:00'
FROM patient p
CROSS JOIN generate_series(CURRENT_DATE, CURRENT_DATE + INTERVAL '4 days', INTERVAL '1 day') AS d
WHERE EXTRACT(ISODOW FROM d) < 6
AND NOT EXISTS (
    SELECT 1 FROM disponibilite_patient dp
    WHERE dp.patient_id = p.patient_id AND dp.debut::date = d::date
);

INSERT INTO disponibilite_praticien (praticien_id, debut, fin)
SELECT pr.praticien_id, d::date + TIME '08:00', d::date + TIME '17:00'
FROM praticien pr
CROSS JOIN generate_series(CURRENT_DATE, CURRENT_DATE + INTERVAL '4 days', INTERVAL '1 day') AS d
WHERE EXTRACT(ISODOW FROM d) < 6
AND NOT EXISTS (
    SELECT 1 FROM disponibilite_praticien dp
    WHERE dp.praticien_id = pr.praticien_id AND dp.debut::date = d::date
);

INSERT INTO disponibilite_salle (salle_id, debut, fin)
SELECT s.salle_id, d::date + TIME '08:00', d::date + TIME '17:00'
FROM salle s
CROSS JOIN generate_series(CURRENT_DATE, CURRENT_DATE + INTERVAL '4 days', INTERVAL '1 day') AS d
WHERE EXTRACT(ISODOW FROM d) < 6
AND NOT EXISTS (
    SELECT 1 FROM disponibilite_salle ds
    WHERE ds.salle_id = s.salle_id AND ds.debut::date = d::date
);

INSERT INTO disponibilite_equipement (equipement_id, debut, fin, quantite_disponible)
SELECT e.equipement_id, d::date + TIME '08:00', d::date + TIME '17:00', e.quantite_totale
FROM equipement e
CROSS JOIN generate_series(CURRENT_DATE, CURRENT_DATE + INTERVAL '4 days', INTERVAL '1 day') AS d
WHERE EXTRACT(ISODOW FROM d) < 6
AND NOT EXISTS (
    SELECT 1 FROM disponibilite_equipement de
    WHERE de.equipement_id = e.equipement_id AND de.debut::date = d::date
);

INSERT INTO planning (planning_id, nom, statut, methode, commentaire)
VALUES (1, 'Planning de démonstration', 'BROUILLON', 'Manuel', 'Exemple synthétique à adapter')
ON CONFLICT (planning_id) DO NOTHING;

INSERT INTO rendez_vous (planning_id, etape_id, praticien_id, salle_id, debut, fin)
SELECT 1, 1, 1, 1,
       (CURRENT_DATE + TIME '09:00')::timestamptz,
       (CURRENT_DATE + TIME '09:30')::timestamptz
WHERE EXTRACT(ISODOW FROM CURRENT_DATE) < 6
AND NOT EXISTS (SELECT 1 FROM rendez_vous WHERE planning_id = 1 AND etape_id = 1);

INSERT INTO rendez_vous (planning_id, etape_id, praticien_id, salle_id, debut, fin)
SELECT 1, 2, 2, 2,
       (CURRENT_DATE + TIME '10:30')::timestamptz,
       (CURRENT_DATE + TIME '11:15')::timestamptz
WHERE EXTRACT(ISODOW FROM CURRENT_DATE) < 6
AND NOT EXISTS (SELECT 1 FROM rendez_vous WHERE planning_id = 1 AND etape_id = 2);

SELECT setval(pg_get_serial_sequence('patient','patient_id'), COALESCE((SELECT MAX(patient_id) FROM patient), 1));
SELECT setval(pg_get_serial_sequence('specialite','specialite_id'), COALESCE((SELECT MAX(specialite_id) FROM specialite), 1));
SELECT setval(pg_get_serial_sequence('praticien','praticien_id'), COALESCE((SELECT MAX(praticien_id) FROM praticien), 1));
SELECT setval(pg_get_serial_sequence('salle','salle_id'), COALESCE((SELECT MAX(salle_id) FROM salle), 1));
SELECT setval(pg_get_serial_sequence('equipement','equipement_id'), COALESCE((SELECT MAX(equipement_id) FROM equipement), 1));
SELECT setval(pg_get_serial_sequence('type_rendez_vous','type_rdv_id'), COALESCE((SELECT MAX(type_rdv_id) FROM type_rendez_vous), 1));
SELECT setval(pg_get_serial_sequence('parcours','parcours_id'), COALESCE((SELECT MAX(parcours_id) FROM parcours), 1));
SELECT setval(pg_get_serial_sequence('etape','etape_id'), COALESCE((SELECT MAX(etape_id) FROM etape), 1));
SELECT setval(pg_get_serial_sequence('planning','planning_id'), COALESCE((SELECT MAX(planning_id) FROM planning), 1));
