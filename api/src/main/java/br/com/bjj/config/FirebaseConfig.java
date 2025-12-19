package br.com.bjj.config;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.FirebaseMessaging;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

@Configuration
@Slf4j
public class FirebaseConfig {

    /**
     * Caminho do arquivo JSON de service-account:
     * ex.: /opt/keys/firebase-service-account.json  (absoluto)
     *       ./config/firebase.json                  (relativo)
     */
    @Value("${firebase.credential.resource-path}")
    private String credentialsFilePath;

    /**
     * Garante um único FirebaseApp ([DEFAULT]).
     */
    @Bean
    @Primary
    public FirebaseApp firebaseApp() throws IOException {

        List<FirebaseApp> apps = FirebaseApp.getApps();
        if (!apps.isEmpty()) {               // já inicializado?
            return apps.get(0);
        }

        Path path = Path.of(credentialsFilePath);
        try (InputStream in = Files.newInputStream(path)) {

            FirebaseOptions options = FirebaseOptions.builder()
                    .setCredentials(GoogleCredentials.fromStream(in))
                    .build();

            log.info("Inicializando FirebaseApp [DEFAULT] usando chave '{}'", path.toAbsolutePath());
            return FirebaseApp.initializeApp(options);
        }
    }

    /**
     * Torna FirebaseMessaging injetável.
     */
    @Bean
    public FirebaseMessaging firebaseMessaging(FirebaseApp app) {
        return FirebaseMessaging.getInstance(app);
    }
}