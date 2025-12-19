package br.com.bjj.services.aulas;

import br.com.bjj.models.ReacaoAula;
import br.com.bjj.repositories.ReacaoAulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class BuscarReacoesAulaService {

    private final ReacaoAulaRepository reacaoAulaRepository;

    public record Resultado(ReacaoAula.TipoReacao reacao) {}

    public Resultado buscar(String uid, String idAula) {
        var id = ReacaoAula.Id
                .builder()
                .idUsuario(uid)
                .idAula(idAula)
                .build();

        var reacao = reacaoAulaRepository.findById(id);

        var r = reacao.map(ReacaoAula::getTipo).orElse(null);
        return new Resultado(r);

    }

}
