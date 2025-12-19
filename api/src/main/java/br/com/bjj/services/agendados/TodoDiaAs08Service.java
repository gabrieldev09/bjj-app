package br.com.bjj.services.agendados;

import br.com.bjj.services.aula_dia.EnviarNotificacaoAulaDiaService;
import lombok.AllArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class TodoDiaAs08Service {

    private final EnviarNotificacaoAulaDiaService enviarNotificacaoAulaDiaService;

    @Scheduled(cron = "0 0 8 * * *", zone = "America/Sao_Paulo")
    public void executar() {
        enviarNotificacaoAulaDiaService.enviar();
    }

}
