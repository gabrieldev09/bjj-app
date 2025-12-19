package br.com.bjj.services.agendados;

import br.com.bjj.services.aula_dia.CriarAgendaEnvioAulaDiaSemanaService;
import lombok.AllArgsConstructor;
import lombok.extern.java.Log;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
@Log
public class TodoDomingoAs03Service {

    private final CriarAgendaEnvioAulaDiaSemanaService criarAgendaEnvioAulaDiaMesService;

    // Cron: segundo, minuto, hora, dia do mês, mês, dia da semana
    @Scheduled(cron = "0 0 3 * * SUN", zone = "America/Sao_Paulo")
    public void executar() {
        log.info("Executando tarefa agendada - Domingo às 03:00 AM");
        criarAgendaEnvioAulaDiaMesService.criar();
    }

}
