package br.com.bjj.services.aula_dia;

import br.com.bjj.models.Aula;
import br.com.bjj.models.AulaDia;
import br.com.bjj.models.Categoria;
import br.com.bjj.repositories.AulaDiaRepository;
import br.com.bjj.repositories.AulaRepository;
import lombok.AllArgsConstructor;
import lombok.extern.java.Log;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;

@Service
@AllArgsConstructor
@Log
public class CriarAgendaEnvioAulaDiaSemanaService {

    private final AulaDiaRepository aulaDiaRepository;
    private final AulaRepository aulaRepository;

    public void criar() {
        var hoje = LocalDate.now();
        log.info("Criando agenda de aulas para a semana a partir de: " + hoje);
        // Calcula o domingo da semana atual (semana começando no domingo)
        var domingo = hoje.with(TemporalAdjusters.previousOrSame(DayOfWeek.SUNDAY));

        // A sexta-feira imediatamente após o domingo (sexta da mesma semana)
        var sexta = domingo.plusDays(5);

        var aulasPassagens = aulaRepository.buscarHabilitadasPorIdCategoriaOrderByRandom(Categoria.ID_PASSAGENS, PageRequest.of(0, 6));
        var aulasRaspagens = aulaRepository.buscarHabilitadasPorIdCategoriaOrderByRandom(Categoria.ID_RASPAGENS, PageRequest.of(0, 6));
        var aulasFinalizacoes = aulaRepository.buscarHabilitadasPorIdCategoriaOrderByRandom(Categoria.ID_FINALIZACOES, PageRequest.of(0, 6));

        var dataReferencia = domingo;
        var index = 0;
        while (dataReferencia.isBefore(sexta)) {

            var passagem = index < aulasPassagens.size() ? aulasPassagens.get(index) : null;
            var raspagem = index < aulasRaspagens.size() ? aulasRaspagens.get(index) : null;
            var finalizacao = index < aulasFinalizacoes.size() ? aulasFinalizacoes.get(index) : null;

            if (passagem == null) {
                continue;
            }

            if (raspagem == null) {
                continue;
            }

            if (finalizacao == null) {
                continue;
            }

            log.info("Criando agenda de aula dia: " + dataReferencia);
            _registrarAulaDia(dataReferencia, passagem, raspagem, finalizacao);
            dataReferencia = dataReferencia.plusDays(1);
        }
        log.info("Agenda de aulas criada com sucesso para a semana de " + hoje + " até " + sexta);
    }

    private void _registrarAulaDia(LocalDate data, Aula passagem, Aula raspagem, Aula finalizacao) {
        var idManha = AulaDia.Id.builder()
                .data(data)
                .periodo(AulaDia.PeriodoDia.MANHA)
                .build();

        if (aulaDiaRepository.findById(idManha).isEmpty()) {
            var aulaDiaManha = new AulaDia();
            aulaDiaManha.setId(idManha);
            aulaDiaManha.setEnviada(false);
            aulaDiaManha.setAula(passagem);
            aulaDiaRepository.save(aulaDiaManha);
        } else {
            log.info("AulaDia já existe para o período da manhã: " + idManha);
        }

        var idTarde = AulaDia.Id.builder()
                .data(data)
                .periodo(AulaDia.PeriodoDia.TARDE)
                .build();

        if (aulaDiaRepository.findById(idTarde).isEmpty()) {
            var aulaDiaTarde = new AulaDia();
            aulaDiaTarde.setId(idTarde);
            aulaDiaTarde.setEnviada(false);
            aulaDiaTarde.setAula(raspagem);
            aulaDiaRepository.save(aulaDiaTarde);
        } else {
            log.info("AulaDia já existe para o período da tarde: " + idTarde);
        }

        var idNoite = AulaDia.Id.builder()
                .data(data)
                .periodo(AulaDia.PeriodoDia.NOITE)
                .build();

        if (aulaDiaRepository.findById(idNoite).isEmpty()) {
            var aulaDiaNoite = new AulaDia();
            aulaDiaNoite.setId(idNoite);
            aulaDiaNoite.setEnviada(false);
            aulaDiaNoite.setAula(finalizacao);
            aulaDiaRepository.save(aulaDiaNoite);
        } else {
            log.info("AulaDia já existe para o período da noite: " + idNoite);
        }
    }

}
