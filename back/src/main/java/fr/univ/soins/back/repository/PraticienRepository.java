package fr.univ.soins.back.repository;

import fr.univ.soins.back.entity.Praticien;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PraticienRepository extends JpaRepository<Praticien, Long> {}