package br.com.bjj.services.pesquisa;

import br.com.bjj.repositories.CategoriaRepository;
import br.com.bjj.repositories.RegistroAcessoAulaPesquisaRepository;
import br.com.bjj.repositories.RegistroVisualizacaoAulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class BuscarSugestoesPesquisaService {

    public record Resultado(PrincipaisPesquisas principaisPesquisas, PrincipaisCategorias principaisCategorias) {}

    public record PrincipaisPesquisas(List<Pesquisa> pesquisas) {}
    public record PrincipaisCategorias(List<Categoria> categorias) {}

    public record Categoria(String id, String nome) {}
    public record Pesquisa(String termo) {}

    private CategoriaRepository categoriaRepository;
    private RegistroAcessoAulaPesquisaRepository registroAcessoAulaPesquisaRepository;

    public Resultado buscar() {
        var categoriasMaisVisualizadas = categoriaRepository.buscarCategoriasComMaisVisualizacoes(PageRequest.of(0, 10));
        var aulasMaisPesquisadas = registroAcessoAulaPesquisaRepository.buscarMaisAcessadas(PageRequest.of(0, 5));

        var pesquisas = new PrincipaisPesquisas(aulasMaisPesquisadas.stream().map(it -> new Pesquisa(it.getNome())).toList());
        var categorias = new PrincipaisCategorias(categoriasMaisVisualizadas.stream().map(it -> new Categoria(it.getId(), it.getNome())).toList());

        return new Resultado(pesquisas, categorias);
    }

}
