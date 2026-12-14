package com.devopslab.javaapi;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.http.ResponseEntity;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.util.Map;

@RestController
public class HealthController {

    @GetMapping("/")
    public Map<String, String> home() {
        return Map.of("message", "Java API is running");
    }

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of("status", "healthy");
    }

    @GetMapping("/ready")
    public ResponseEntity<Map<String, String>> readiness() {

        String host = System.getenv()
            .getOrDefault("DB_HOST", "devops-mysql");

        String port = System.getenv()
            .getOrDefault("DB_PORT", "3306");

        String database = System.getenv("DB_NAME");
        String user = System.getenv("DB_USER");
        String password = System.getenv("DB_PASSWORD");

        String url = "jdbc:mysql://" + host + ":" + port
            + "/" + database
            + "?connectTimeout=5000&socketTimeout=5000";

        try (
            Connection connection =
                DriverManager.getConnection(url, user, password);

            Statement statement = connection.createStatement()
        ) {
            statement.executeQuery("SELECT 1");

            return ResponseEntity.ok(
                Map.of("status", "ready")
            );

        } catch (Exception error) {

            System.err.println(
                "Database readiness error: " + error.getMessage()
            );

            return ResponseEntity.status(503)
                .body(Map.of("status", "unavailable"));
        }
    }
}