package br.com.bjj.services.aula_dia;

import br.com.bjj.models.Aula;
import br.com.bjj.models.AulaDia;
import br.com.bjj.repositories.AulaDiaRepository;
import br.com.bjj.services.fcm.EnviarNotificacaoTopicoFcmService;
import lombok.AllArgsConstructor;
import lombok.extern.java.Log;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Map;
import java.util.Optional;

@Service
@AllArgsConstructor
@Log
public class EnviarNotificacaoAulaDiaService {

    private final AulaDiaRepository aulaDiaRepository;
    private final EnviarNotificacaoTopicoFcmService enviarNotificacaoTopicoFcmService;

    public void enviar() {
        var resultadoBuscaAulaCalendario = _buscarAulaCalendario();

        if (resultadoBuscaAulaCalendario.isEmpty()) {
            log.info("Nenhuma aula encontrada no calendário para enviar notificações.");
            return;
        }

        var aulaDia = resultadoBuscaAulaCalendario.get();

        if (aulaDia.isEnviada()) {
            log.info("Notificação já enviada para a aula do dia: " + aulaDia.getAula().getNome());
            return;
        }

        var aula = aulaDia.getAula();

        var notificacao = new EnviarNotificacaoTopicoFcmService.Notificacao(
                "geral",
                aula.getNome(),
                aula.getDescricao(),
                Map.of(
                        "tipo", "aulaDia",
                        "idAula", aula.getId()
                )
        );

        enviarNotificacaoTopicoFcmService.enviar(notificacao);

        log.info("Notificação enviada para a aula do dia: " + aula.getNome());
        aulaDia.setEnviada(true);
        aulaDiaRepository.save(aulaDia);
    }

    private Optional<AulaDia> _buscarAulaCalendario() {
        var periodo = _determinarPeriodoDia();
        var hoje = LocalDate.now();
        log.info("Buscando aula do dia para o período: " + periodo + " na data: " + hoje);

        var id = AulaDia.Id.builder()
                .data(hoje)
                .periodo(periodo)
                .build();

        return aulaDiaRepository.findById(id);
    }

    private AulaDia.PeriodoDia _determinarPeriodoDia() {
        var agora = LocalDateTime.now();

        if (agora.getHour() < 12) {
            return AulaDia.PeriodoDia.MANHA;
        } else if (agora.getHour() < 18) {
            return AulaDia.PeriodoDia.TARDE;
        } else {
            return AulaDia.PeriodoDia.NOITE;
        }
    }

}