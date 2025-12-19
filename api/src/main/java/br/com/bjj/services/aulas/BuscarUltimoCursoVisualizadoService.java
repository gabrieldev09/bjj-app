package br.com.bjj.services.aulas;

import br.com.bjj.repositories.RegistroVisualizacaoAulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class BuscarUltimoCursoVisualizadoService {

    private final RegistroVisualizacaoAulaRepository registroVisualizacaoAulaRepository;

    public record Resultado(boolean encontrado, Curso curso) {}
    public record Curso(String id, String nome, String urlImagemCapa) {}

    public Resultado buscar(String uid) {
        var resultadoConsulta = registroVisualizacaoAulaRepository.buscarUltimosRegistroVisualizacaoUsuario(uid, PageRequest.of(0, 1));

        if (resultadoConsulta.isEmpty()) {
            return new Resultado(false, null);
        }

        var aula = resultadoConsulta.get(0).getAula();
        var curso = aula.getModulo().getCurso();

        var cursoRecord = new Curso(
                curso.getId(),
                curso.getNome(),
                curso.getUrlImagemCapa()
        );

        return new Resultado(true, cursoRecord);
    }
}
