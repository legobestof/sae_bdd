package fr.univ.soins.back.config;

import fr.univ.soins.back.entity.*;
import fr.univ.soins.back.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class DataInitializer implements CommandLineRunner {

    private final UtilisateurRepository users;
    private final PatientRepository patients;
    private final PraticienRepository praticiens;
    private final PasswordEncoder encoder;

    @Override
    public void run(String... args) {
        if (users.count() > 0) return;

        creer("admin", "admin123", Role.ADMIN, null, null);
        creer("planif", "planif123", Role.PLANIFICATEUR, null, null);
        creer("dr1", "dr123", Role.PRATICIEN, null, praticiens.save(new Praticien()));
        creer("pat1", "pat123", Role.PATIENT, patients.save(new Patient()), null);
    }

    private void creer(String login, String mdp, Role role, Patient p, Praticien d) {
        Utilisateur u = new Utilisateur();
        u.setLogin(login);
        u.setMotDePasseHash(encoder.encode(mdp));
        u.setRole(role);
        u.setPatient(p);
        u.setPraticien(d);
        users.save(u);
    }
}