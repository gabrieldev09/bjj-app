package br.com.bjj.services.aulas;

import br.com.bjj.models.ReacaoAula;
import br.com.bjj.repositories.ReacaoAulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@AllArgsConstructor
public class RegistrarReacaoAulaService {

    private final ReacaoAulaRepository reacaoAulaRepository;

    public record Registro(String uid, String idAula, ReacaoAula.TipoReacao reacao) {}


    public void registrar(Registro registro) {

        var id = ReacaoAula.Id.builder()
                .idUsuario(registro.uid)
                .idAula(registro.idAula())
                .build();

        var resultadoConsulta = reacaoAulaRepository.findById(id);

        ReacaoAula reacao;
        if (resultadoConsulta.isPresent()) {
            reacao = resultadoConsulta.get();
        } else {
            reacao = new ReacaoAula();
            reacao.setId(id);
        }
        reacao.setTipo(registro.reacao());
        reacao.setDataHoraReacao(LocalDateTime.now());
        reacaoAulaRepository.save(reacao);
    }
}
