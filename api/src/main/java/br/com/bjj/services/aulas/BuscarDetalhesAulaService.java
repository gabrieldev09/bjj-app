package br.com.bjj.services.aulas;

import br.com.bjj.models.Favorito;
import br.com.bjj.models.ReacaoAula;
import br.com.bjj.models.RegistroConclusaoAula;
import br.com.bjj.repositories.*;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class BuscarDetalhesAulaService {

    public record DetalhesAula(
            String id,
            String nome,
            String descricao,
            String urlImagemCapa,
            String urlVideo,
            int duracaoEmSegundos,
            Curso curso,
            List<Categoria> categorias,
            boolean concluida,
            boolean favorita,
            ReacaoAula.TipoReacao reacao
    ) {}

    public record Curso(String id, String nome) {}
    public record Categoria(String id, String nome) {}

    private AulaRepository aulaRepository;
    private FavoritoRepository favoritoRepository;
    private CategoriaAulaRepository categoriaAulaRepository;
    private RegistroConclusaoAulaRepository registroConclusaoAulaRepository;
    private ReacaoAulaRepository reacaoAulaRepository;

    public DetalhesAula buscarDetalhesAula(String uid, String idAula) {
        var aula = aulaRepository.findById(idAula).orElseThrow();
        var categoriasAula = categoriaAulaRepository.buscarCategoriasPorIdAula(idAula);

        var recordsCategorias = categoriasAula.stream()
                .map(categoria -> new Categoria(categoria.getId(), categoria.getNome()))
                .toList();

        var curso = aula.getModulo().getCurso();

        return new DetalhesAula(
                aula.getId(),
                aula.getNome(),
                aula.getDescricao(),
                aula.getUrlImagemCapa(),
                aula.getUrlVideo(),
                aula.getDuracaoEmSegundos(),
                new Curso(curso.getId(), curso.getNome()),
                recordsCategorias,
                _isConcluida(uid, idAula),
                _isFavorita(uid, idAula),
                _buscarReacao(uid, idAula)
        );
    }

    private boolean _isFavorita(String uid, String idAula) {
        var favorito = favoritoRepository.findById(Favorito.Id.builder()
                .idUsuario(uid)
                .idAula(idAula)
                .build());
        return favorito.isPresent();
    }

    private boolean _isConcluida(String uid, String idAula) {
        var registro = registroConclusaoAulaRepository.findById(RegistroConclusaoAula.Id.builder()
                .idUsuario(uid)
                .idAula(idAula)
                .build());
        return registro.isPresent();
    }

    private ReacaoAula.TipoReacao _buscarReacao(String uid, String idAula) {
        var reacao = reacaoAulaRepository.findById(ReacaoAula.Id.builder()
                .idUsuario(uid)
                .idAula(idAula)
                .build());
        return reacao.map(ReacaoAula::getTipo).orElse(null);
    }

}
