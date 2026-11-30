SELECT p.parcours_id, p.libelle, pa.code_patient,
       e.ordre, tr.libelle AS type_rendez_vous,
       tr.duree_minutes, e.delai_min_precedent_minutes, e.delai_max_precedent_minutes
FROM parcours p
JOIN patient pa ON pa.patient_id = p.patient_id
JOIN etape e ON e.parcours_id = p.parcours_id
JOIN type_rendez_vous tr ON tr.type_rdv_id = e.type_rdv_id
ORDER BY p.parcours_id, e.ordre;

SELECT tr.libelle, pr.code_praticien, pr.nom_affiche, sp.nom AS specialite
FROM type_rendez_vous tr
JOIN type_rdv_specialite trs ON trs.type_rdv_id = tr.type_rdv_id
JOIN specialite sp ON sp.specialite_id = trs.specialite_id
JOIN praticien_specialite ps ON ps.specialite_id = sp.specialite_id
JOIN praticien pr ON pr.praticien_id = ps.praticien_id
WHERE tr.type_rdv_id = 2
ORDER BY pr.nom_affiche;

SELECT pl.nom AS planning, pa.code_patient, e.ordre,
       tr.libelle AS type_rdv, pr.nom_affiche AS praticien,
       s.nom AS salle, rdv.debut, rdv.fin, rdv.statut
FROM rendez_vous rdv
JOIN planning pl ON pl.planning_id = rdv.planning_id
JOIN etape e ON e.etape_id = rdv.etape_id
JOIN parcours pc ON pc.parcours_id = e.parcours_id
JOIN patient pa ON pa.patient_id = pc.patient_id
JOIN type_rendez_vous tr ON tr.type_rdv_id = e.type_rdv_id
JOIN praticien pr ON pr.praticien_id = rdv.praticien_id
JOIN salle s ON s.salle_id = rdv.salle_id
WHERE rdv.planning_id = 1
ORDER BY rdv.debut;

SELECT rdv.rendez_vous_id, tr.libelle, eq.nom, rde.quantite
FROM rendez_vous_equipement rde
JOIN rendez_vous rdv ON rdv.rendez_vous_id = rde.rendez_vous_id
JOIN etape e ON e.etape_id = rdv.etape_id
JOIN type_rendez_vous tr ON tr.type_rdv_id = e.type_rdv_id
JOIN equipement eq ON eq.equipement_id = rde.equipement_id
ORDER BY rdv.rendez_vous_id;

SELECT e.etape_id, pa.code_patient, pc.libelle, e.ordre, tr.libelle
FROM etape e
JOIN parcours pc ON pc.parcours_id = e.parcours_id
JOIN patient pa ON pa.patient_id = pc.patient_id
JOIN type_rendez_vous tr ON tr.type_rdv_id = e.type_rdv_id
WHERE NOT EXISTS (
    SELECT 1 FROM rendez_vous rdv
    WHERE rdv.etape_id = e.etape_id AND rdv.planning_id = 1
)
ORDER BY pc.parcours_id, e.ordre;
