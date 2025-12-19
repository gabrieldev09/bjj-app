package br.com.bjj.services.destaques;

import br.com.bjj.models.Categoria;
import br.com.bjj.models.CursoUsuario;
import br.com.bjj.repositories.AulaRepository;
import br.com.bjj.repositories.CategoriaRepository;
import br.com.bjj.repositories.CursoRepository;
import br.com.bjj.repositories.CursoUsuarioRepository;
import br.com.bjj.repositories.RegistroVisualizacaoAulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class BuscarDestaquesService {

    public record GridDestaques(List<CategoriaDestaqueGrid> categorias) {}
    public record CategoriaDestaqueGrid(String id, String nome, List<AulaDestaqueGrid> aulas) {}
    public record AulaDestaqueGrid(String idAula, String titulo, String urlImagemCapa) {}
    public record DestaquesSlider(List<DestaqueSlider> destaques) {}
    public record DestaqueSlider(String idAula, String titulo, String descricao, String urlImagemCapa) {}

    public record Destaques(DestaquesSlider slider, GridDestaques grid, List<Curso> cursos) {}

    public record Curso(String id, String nome, String descricao, String urlImagemCapa, boolean matriculado) {}

    private final AulaRepository aulaRepository;
    private final RegistroVisualizacaoAulaRepository registroVisualizacaoAulaRepository;
    private final CategoriaRepository categoriaRepository;
    private final CursoRepository cursoRepository;
    private final CursoUsuarioRepository cursoUsuarioRepository;

    public Destaques buscar(String uid) {
        var slider = buscarDestaquesSlider();
        var idsAulasParaExcluir = slider.destaques.stream()
                .map(DestaqueSlider::idAula)
                .toList();
        var grid = buscarGrid(idsAulasParaExcluir);
        var cursos = buscarCursos(uid);
        return new Destaques(slider, grid, cursos);
    }

    private DestaquesSlider buscarDestaquesSlider() {
        var aulasMaisRecentes = aulaRepository.buscarAulasMaisRecentes(PageRequest.of(0, 10));
        var destaques = aulasMaisRecentes.stream()
                .map(aula -> new DestaqueSlider(
                        aula.getId(),
                        aula.getNome(),
                        aula.getDescricao(),
                        aula.getUrlImagemCapa()
                ))
                .toList();
        return new DestaquesSlider(destaques);
    }

    private GridDestaques buscarGrid(List<String> idsParaExcluir) {
        var categoriasRaiz = categoriaRepository.buscarCategoriasRaiz();
        var categoriasDestaque = categoriasRaiz.stream()
                .map(categoria -> new CategoriaDestaqueGrid(
                        categoria.getId(),
                        categoria.getNome(),
                        buscarListaAulasDestaqueCategoria(categoria, idsParaExcluir)
                ))
                .toList();
        return new GridDestaques(categoriasDestaque);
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

    private List<AulaDestaqueGrid> buscarListaAulasDestaqueCategoria(Categoria categoria, List<String> idsParaExcluir) {
        var resultado = registroVisualizacaoAulaRepository.findMostViewedByCategoryExcluding(categoria.getId(), idsParaExcluir, PageRequest.of(0, 6));

        return resultado.stream()
                .map(aula -> new AulaDestaqueGrid(
                        aula.getId(),
                        aula.getNome(),
                        aula.getUrlImagemCapa()
                ))
                .toList();
    }
}
