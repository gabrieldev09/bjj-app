package br.com.bjj.services.cursos;

import br.com.bjj.repositories.*;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class BuscarCursoUsuarioService {

    public record CursoUsuario(
            String id,
            String nome,
            String descricao,
            boolean arquivado,
            String urlImagemCapa,
            List<Modulo> modulos
    ) {}

    public record Modulo(
            String id,
            String nome,
            List<Aula> aulas
    ) {}
    public record Aula(
            String id,
            String nome,
            String descricao,
            int duracaoEmSegundos,
            boolean concluida,
            boolean favorita,
            String urlImagemCapa,
            String urlVideo,
            int ordem
    ) {}

    private final CursoUsuarioRepository cursoUsuarioRepository;
    private final CursoRepository cursoRepository;
    private final ModuloRepository moduloRepository;
    private final AulaRepository aulaRepository;
    private final RegistroConclusaoAulaRepository aulaConcluidaRepository;
    private final FavoritoRepository favoritoRepository;

    public CursoUsuario buscar(String uid, String idCurso) {
        var idCursoUsuario = br.com.bjj.models.CursoUsuario.Id.builder()
                .idUsuario(uid)
                .idCurso(idCurso)
                .build();

        var cursoUsuario = cursoUsuarioRepository.findById(idCursoUsuario).orElseThrow();
        var modulos = moduloRepository.buscarHabilitadosPorIdCurso(cursoUsuario.getId().getIdCurso());
        var recordModulos = modulos.stream()
                .map(modulo -> _criarRecordModulo(uid, modulo))
                .toList();

        var curso = cursoRepository.findById(cursoUsuario.getId().getIdCurso())
                .orElseThrow();

        return new CursoUsuario(
                curso.getId(),
                curso.getNome(),
                curso.getDescricao(),
                cursoUsuario.isArquivado(),
                curso.getUrlImagemCapa(),
                recordModulos
        );
    }

    private Modulo _criarRecordModulo(String uid, br.com.bjj.models.Modulo modulo) {
        var aulasModulo = aulaRepository.buscarHabilitadasPorIdModulo(modulo.getId());
        var recordsAulas = aulasModulo.stream()
                .map(aula -> _criarRecordAula(uid, aula))
                .toList();
        return new Modulo(modulo.getId(), modulo.getNome(), recordsAulas);
    }

    private Aula _criarRecordAula(String uid, br.com.bjj.models.Aula aula) {
        var aulaConcluida = _isAulaConcluida(aula, uid);
        var aulaFavorita = _isAulaFavorita(uid, aula.getId());

        return new Aula(
                aula.getId(),
                aula.getNome(),
                aula.getDescricao(),
                aula.getDuracaoEmSegundos(),
                aulaConcluida,
                aulaFavorita,
                aula.getUrlImagemCapa(),
                aula.getUrlVideo(),
                aula.getOrdem()
        );
    }

    private boolean _isAulaFavorita(String uid, String idAula) {
        var favorito = br.com.bjj.models.Favorito.Id.builder()
                .idUsuario(uid)
                .idAula(idAula)
                .build();

        return favoritoRepository.findById(favorito).isPresent();
    }

    private boolean _isAulaConcluida(br.com.bjj.models.Aula aula, String uid) {
        var idAulaConcluida = br.com.bjj.models.RegistroConclusaoAula.Id.builder()
                .idAula(aula.getId())
                .idUsuario(uid)
                .build();

        return aulaConcluidaRepository.findById(idAulaConcluida).isPresent();
    }
}