package br.com.bjj.services.cursos;

import br.com.bjj.models.CursoUsuario;
import br.com.bjj.repositories.CategoriaRepository;
import br.com.bjj.repositories.CursoRepository;
import br.com.bjj.repositories.CursoUsuarioRepository;
import br.com.bjj.repositories.RegistroVisualizacaoAulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class BuscarCursosService {

    public record Resultado(List<Curso> cursos) {}

    public record Curso(String id, String nome, String descricao, String urlImagemCapa, boolean matriculado) {}

    private final RegistroVisualizacaoAulaRepository registroVisualizacaoAulaRepository;
    private final CategoriaRepository categoriaRepository;
    private final CursoRepository cursoRepository;
    private final CursoUsuarioRepository cursoUsuarioRepository;

    public Resultado buscar(String uid) {
        var cursos = buscarCursos(uid);
        return new Resultado(cursos);
    }

    private List<Curso> buscarCursos(String uid) {
        var cursos = cursoRepository.buscarOrdenadosPorNome();
        return cursos.stream()
                .map(curso -> new Curso(
                        curso.getId(),
                        curso.getNome(),
                        curso.getDescricao(),
                        curso.getUrlImagemCapa(),
                        _isMatriculado(uid, curso.getId())
                ))
                .toList();
    }

    private boolean _isMatriculado(String uid, String idCurso) {
        var id = CursoUsuario.Id.builder()
                .idUsuario(uid)
                .idCurso(idCurso)
                .build();

        return cursoUsuarioRepository.findById(id).isPresent();
    }
}
