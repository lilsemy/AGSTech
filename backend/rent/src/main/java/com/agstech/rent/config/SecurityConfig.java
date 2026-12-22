package com.agstech.rent.config;

import com.agstech.rent.repository.CustomerRepository;
import com.agstech.rent.repository.EmployeeRepository;
import com.agstech.rent.service.SessionService;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.List;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http, SessionService sessionService, CustomerRepository customerRepository, EmployeeRepository employeeRepository) throws Exception {
        http
                // CORS über corsConfigurationSource() – beantwortet auch Preflight-Requests (OPTIONS) ohne Token
                .cors(Customizer.withDefaults())
                // CSRF deaktivieren, da wir eine stateless REST-API für Flutter bauen
                .csrf(csrf -> csrf.disable())
                // Session-Management auf stateless setzen
                .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                // Berechtigungen für Endpunkte festlegen
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/api/auth/**").permitAll() // Register & Login öffentlich erlauben
                        .requestMatchers("/api/vehicles/**").permitAll() // Hack, später ändern
                        .requestMatchers("/api/equipments/**").permitAll() // Wir hacken einfach nochmal hihi
                        .requestMatchers("/api/employee/**").hasRole("EMPLOYEE")
                        .requestMatchers("/error").permitAll()
                        .anyRequest().authenticated() // Alles andere erfordert Authentifizierung
                )
                .exceptionHandling(ex -> ex.authenticationEntryPoint((request, response, authException) -> {
                    response.setStatus(401);
                    response.setContentType("application/json");
                    response.getWriter().write("{\"error\": \"NOT_LOGGED_IN\"}");
                }))
                .addFilterBefore(new TokenAuthenticationFilter(sessionService, customerRepository, employeeRepository),
                        UsernamePasswordAuthenticationFilter.class
                );

        return http.build();
    }

    // Erlaubt Flutter Web (läuft auf localhost mit wechselndem Port) Requests mit Authorization-Header
    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOriginPatterns(List.of("http://localhost:*", "http://127.0.0.1:*"));
        config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(List.of("Authorization", "Content-Type"));

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/api/**", config);
        return source;
    }
}
