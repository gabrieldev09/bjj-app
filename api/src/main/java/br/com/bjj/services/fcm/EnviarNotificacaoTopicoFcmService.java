package br.com.bjj.services.fcm;

import com.google.firebase.messaging.*;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import javax.annotation.PostConstruct;
import java.util.Map;

@Service
@AllArgsConstructor
@Slf4j
public class EnviarNotificacaoTopicoFcmService {

    private final FirebaseMessaging fcm;   // injetado

    public record Notificacao(String topico,
                              String titulo,
                              String descricao,
                              Map<String, String> args) {}

//    @PostConstruct
//    public void enviarNotificacaoTeste() {
//        Notificacao notificacao = new Notificacao(
//                "geral",
//                "Raspagem Tesoura Clássica",
//                "Execução da raspagem tesoura com controle total de base e subida para pontuação.",
//                Map.of("tipo", "aulaDia", "idAula", "5a5d797e-4fdb-4219-8e51-f7aa3db0df4a")
//        );
//        enviar(notificacao);
//        log.info("Notificação de teste enviada com sucesso!");
//    }

    /** Envia e devolve o messageId gerado pelo FCM. */
    public String enviar(Notificacao n) {

        Notification visual = Notification.builder()
                .setTitle(n.titulo())
                .setBody(n.descricao())
                .build();

        Message.Builder builder = Message.builder()
                .setTopic(n.topico())                // só o nome, sem "/topics/"
                .setNotification(visual);

        if (n.args() != null && !n.args().isEmpty()) {
            builder.putAllData(n.args());
        }

        try {
            String id = fcm.send(builder.build());
            log.info("Push enviado (id={}, tópico={})", id, n.topico());
            return id;
        } catch (FirebaseMessagingException e) {
            log.error("Erro ao enviar para tópico {}", n.topico(), e);
            throw new IllegalStateException("FCM falhou", e);
        }
    }
}