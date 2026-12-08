package fr.univ.soins.back.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "praticien")
@Getter @Setter @NoArgsConstructor
public class Praticien {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_praticien")
    private Long id;
}