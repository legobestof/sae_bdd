-- Étapes d'un parcours
SELECT e.id_etape,e.ordre,tr.duree_minutes,tr.besoins,c.libelle AS competence
FROM etape e JOIN type_rdv tr USING (id_type_rdv)
JOIN competence c USING (id_competence)
WHERE e.id_parcours=1 ORDER BY e.ordre;

-- Rendez-vous d'une date
SELECT rv.*,p.specialite,s.type AS type_salle,s.capacite,eq.categorie
FROM rendez_vous rv JOIN praticien p USING (id_praticien)
JOIN salle s USING (id_salle)
LEFT JOIN equipement eq USING (id_equipement)
WHERE rv.date_rdv=DATE '2026-12-01' ORDER BY rv.heure_debut;

-- Salles compatibles avec un type de rendez-vous
SELECT s.* FROM type_rdv_salle x JOIN salle s USING (id_salle)
WHERE x.id_type_rdv=2;

-- Équipements correspondant aux catégories requises
SELECT e.* FROM type_rdv_equipement x JOIN equipement e USING (categorie)
WHERE x.id_type_rdv=2;

-- Praticiens dont la spécialité correspond à la compétence requise
SELECT p.* FROM praticien p JOIN type_rdv tr
 ON lower(p.specialite)=lower((SELECT c.libelle FROM competence c WHERE c.id_competence=tr.id_competence))
WHERE tr.id_type_rdv=1;

-- Conflits de rendez-vous pour un même praticien
SELECT a.id_rdv,b.id_rdv,a.id_praticien FROM rendez_vous a
JOIN rendez_vous b ON a.id_rdv<b.id_rdv AND a.id_praticien=b.id_praticien
AND a.date_rdv=b.date_rdv AND a.heure_debut<b.heure_fin AND b.heure_debut<a.heure_fin;

-- Conflits de rendez-vous pour une même salle
SELECT a.id_rdv,b.id_rdv,a.id_salle FROM rendez_vous a
JOIN rendez_vous b ON a.id_rdv<b.id_rdv AND a.id_salle=b.id_salle
AND a.date_rdv=b.date_rdv AND a.heure_debut<b.heure_fin AND b.heure_debut<a.heure_fin;
