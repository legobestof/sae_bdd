package fr.univ.soins.back.repository;

import fr.univ.soins.back.entity.Patient;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.UUID;

public interface PatientRepository extends JpaRepository<Patient, UUID> {}