package br.com.bjj.services.cursos;

import br.com.bjj.models.CursoUsuario;
import br.com.bjj.repositories.AulaRepository;
import br.com.bjj.repositories.CursoUsuarioRepository;
import br.com.bjj.repositories.RegistroConclusaoAulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class BuscarCursosUsuarioService {

    public record Resultado(
            List<Curso> todos,
            List<Curso> arquivados,
            List<Curso> baixados
    ) {}

    public record Curso(String id, String nome, int totalAulas, int progresso, boolean baixar, boolean arquivado, String urlImagemCapa) {}

    private final CursoUsuarioRepository cursoUsuarioRepository;
    private final AulaRepository aulaRepository;
    private final RegistroConclusaoAulaRepository aulaConcluidaRepository;

    public Resultado buscar(String uid) {
        var cursosUsuario = cursoUsuarioRepository.buscarCursosUsuarioJoinFetchCursoOrdenadosPorNome(uid);
        var records = _criarRecords(cursosUsuario);
        var todos = records;
        var baixados = records.stream()
                .filter(Curso::baixar)
                .toList();
        var arquivados = records.stream()
                .filter(curso -> curso.arquivado)
                .toList();

        return new Resultado(todos, arquivados, baixados);
    }

    private List<Curso> _criarRecords(List<CursoUsuario> cursosUsuario) {
        return cursosUsuario.stream()
                .map(this::_criarRecord)
                .toList();
    }

    private Curso _criarRecord(br.com.bjj.models.CursoUsuario cursoUsuario) {
        var curso = cursoUsuario.getCurso();
        var totalAulas = _buscarTotalAulas(curso);
        var progresso = _buscarProgresso(totalAulas, cursoUsuario.getId().getIdUsuario(), curso);
        return new Curso(
                curso.getId(),
                curso.getNome(),
                totalAulas,
                progresso,
                cursoUsuario.isBaixar(),
                cursoUsuario.isArquivado(),
                curso.getUrlImagemCapa()
        );
    }

    private int _buscarTotalAulas(br.com.bjj.models.Curso curso) {
        return aulaRepository.contarTotalAulasCurso(curso.getId());
    }

    private int _buscarProgresso(int totalAulas, String uid, br.com.bjj.models.Curso curso) {
        var totalAulasConcluidas = aulaConcluidaRepository.contarTotalAulasConcluidasCurso(curso.getId(), uid);

        if (totalAulas == 0) {
            return 0; // Evita divisão por zero
        }

        return (int) ((double) totalAulasConcluidas / totalAulas * 100);
    }
}
