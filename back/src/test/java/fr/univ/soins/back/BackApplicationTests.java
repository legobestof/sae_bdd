package fr.univ.soins.back;

import fr.univ.soins.back.entity.Role;
import fr.univ.soins.back.entity.Utilisateur;
import fr.univ.soins.back.repository.UtilisateurRepository;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Import;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.List;
import java.util.Map;

import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@Import(BackApplicationTests.EndpointDeTest.class)
class BackApplicationTests {

    /** Endpoint présent uniquement pendant les tests : renvoie l'utilisateur connecté. */
    @TestConfiguration
    @RestController
    static class EndpointDeTest {
        @GetMapping("/test/moi")
        Map<String, Object> moi(Authentication auth) {
            List<String> roles = auth.getAuthorities().stream()
                    .map(GrantedAuthority::getAuthority)
                    .toList();
            return Map.of("login", auth.getName(), "roles", roles);
        }
    }

    @Autowired MockMvc mvc;
    @Autowired UtilisateurRepository utilisateurs;
    @Autowired PasswordEncoder encoder;
    @Autowired UserDetailsService userDetailsService;

    /** Construit l'en-tête "Authorization: Basic ..." */
    private static String basic(String login, String mdp) {
        String brut = login + ":" + mdp;
        return "Basic " + Base64.getEncoder().encodeToString(brut.getBytes(StandardCharsets.UTF_8));
    }

    @Test
    void contextLoads() {
    }

    // ------------------------------------------------------------------
    @Nested
    class Connexion {

        @ParameterizedTest(name = "{0} se connecte avec le rôle {2}")
        @CsvSource({
                "admin,  admin123,  ADMIN",
                "planif, planif123, PLANIFICATEUR",
                "dr1,    dr123,     PRATICIEN",
                "pat1,   pat123,    PATIENT"
        })
        void connexionReussiePourChaqueRole(String login, String mdp, String role) throws Exception {
            mvc.perform(get("/test/moi").header("Authorization", basic(login, mdp)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.login").value(login))
                    .andExpect(jsonPath("$.roles", hasItem("ROLE_" + role)))
                    .andExpect(jsonPath("$.roles[?(@ =~ /ROLE_.*/)]", hasSize(1)));
        }
        @Test
        void sansIdentifiants_renvoie401() throws Exception {
            mvc.perform(get("/test/moi"))
                    .andExpect(status().isUnauthorized())
                    .andExpect(header().exists("WWW-Authenticate"));
        }

        @Test
        void mauvaisMotDePasse_renvoie401() throws Exception {
            mvc.perform(get("/test/moi").header("Authorization", basic("admin", "mauvais")))
                    .andExpect(status().isUnauthorized());
        }

        @Test
        void loginInconnu_renvoie401() throws Exception {
            mvc.perform(get("/test/moi").header("Authorization", basic("fantome", "admin123")))
                    .andExpect(status().isUnauthorized());
        }

        @Test
        void motDePasseVide_renvoie401() throws Exception {
            mvc.perform(get("/test/moi").header("Authorization", basic("admin", "")))
                    .andExpect(status().isUnauthorized());
        }

        @Test
        void loginSensibleALaCasse() throws Exception {
            mvc.perform(get("/test/moi").header("Authorization", basic("ADMIN", "admin123")))
                    .andExpect(status().isUnauthorized());
        }

        @Test
        void motDePasseDUnAutreUtilisateur_refuse() throws Exception {
            mvc.perform(get("/test/moi").header("Authorization", basic("admin", "pat123")))
                    .andExpect(status().isUnauthorized());
        }

        @Test
        void enTeteMalForme_renvoie401() throws Exception {
            mvc.perform(get("/test/moi").header("Authorization", "Basic pas-du-base64!!"))
                    .andExpect(status().isUnauthorized());
        }

        @Test
        void routeQuelconqueProtegee() throws Exception {
            mvc.perform(get("/api/patients"))
                    .andExpect(status().isUnauthorized());
        }
    }

    // ------------------------------------------------------------------
    @Nested
    class SessionStateless {

        @Test
        void aucuneSessionNiCookieCree() throws Exception {
            MvcResult res = mvc.perform(get("/test/moi").header("Authorization", basic("admin", "admin123")))
                    .andExpect(status().isOk())
                    .andExpect(header().doesNotExist("Set-Cookie"))
                    .andReturn();

            assertThat(res.getRequest().getSession(false)).isNull();
        }

        @Test
        void chaqueRequeteDoitReenvoyerSesIdentifiants() throws Exception {
            mvc.perform(get("/test/moi").header("Authorization", basic("admin", "admin123")))
                    .andExpect(status().isOk());

            // Requête suivante sans en-tête : pas de session mémorisée -> 401
            mvc.perform(get("/test/moi"))
                    .andExpect(status().isUnauthorized());
        }
    }

    // ------------------------------------------------------------------
    @Nested
    class MotsDePasse {

        @Test
        void motsDePasseStockesHachesEnBCrypt() {
            Utilisateur admin = utilisateurs.findByLogin("admin").orElseThrow();

            assertThat(admin.getMotDePasseHash())
                    .isNotEqualTo("admin123")
                    .startsWith("$2"); // préfixe BCrypt
            assertThat(encoder.matches("admin123", admin.getMotDePasseHash())).isTrue();
            assertThat(encoder.matches("mauvais", admin.getMotDePasseHash())).isFalse();
        }

        @Test
        void deuxEncodagesDuMemeMotDePasseSontDifferents() {
            // Le sel BCrypt rend chaque hash unique
            assertThat(encoder.encode("abc")).isNotEqualTo(encoder.encode("abc"));
        }
    }

    // ------------------------------------------------------------------
    @Nested
    class ChargementUtilisateur {

        @Test
        void userDetailsServiceTrouveUtilisateurExistant() {
            UserDetails ud = userDetailsService.loadUserByUsername("dr1");

            assertThat(ud.getUsername()).isEqualTo("dr1");
            assertThat(ud.getAuthorities())
                    .extracting(GrantedAuthority::getAuthority)
                    .containsExactly("ROLE_PRATICIEN");
            assertThat(ud.isEnabled()).isTrue();
        }

        @Test
        void userDetailsServiceLeveExceptionSiInconnu() {
            assertThatThrownBy(() -> userDetailsService.loadUserByUsername("fantome"))
                    .isInstanceOf(UsernameNotFoundException.class)
                    .hasMessage("Identifiants incorrects");
        }
    }

    // ------------------------------------------------------------------
    @Nested
    class DonneesInitiales {

        @Test
        @Transactional
        void comptesDeDemoCreesAvecLesBonsLiens() {
            Utilisateur admin = utilisateurs.findByLogin("admin").orElseThrow();
            Utilisateur planif = utilisateurs.findByLogin("planif").orElseThrow();
            Utilisateur dr1 = utilisateurs.findByLogin("dr1").orElseThrow();
            Utilisateur pat1 = utilisateurs.findByLogin("pat1").orElseThrow();

            assertThat(admin.getRole()).isEqualTo(Role.ADMIN);
            assertThat(admin.getPatient()).isNull();
            assertThat(admin.getPraticien()).isNull();

            assertThat(planif.getRole()).isEqualTo(Role.PLANIFICATEUR);

            assertThat(dr1.getRole()).isEqualTo(Role.PRATICIEN);
            assertThat(dr1.getPraticien()).isNotNull();
            assertThat(dr1.getPatient()).isNull();

            assertThat(pat1.getRole()).isEqualTo(Role.PATIENT);
            assertThat(pat1.getPatient()).isNotNull();
            assertThat(pat1.getPraticien()).isNull();
        }
    }
}