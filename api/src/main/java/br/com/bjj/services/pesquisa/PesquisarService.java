package br.com.bjj.services.pesquisa;

import br.com.bjj.repositories.AulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class PesquisarService {

    public record Resultado(List<Aula> aulas) {}
    public record Aula(
            String id,
            String nome,
            String descricao,
            String urlImagem,
            int duracaoEmSegundos
    ) {}

    private final AulaRepository aulaRepository;

    public Resultado buscar(String termo) {
        var aulas = aulaRepository.pesquisar(termo, PageRequest.of(0, 100));
        var resultado = aulas.stream()
                .map(aula -> new Aula(
                        aula.getId(),
                        aula.getNome(),
                        aula.getDescricao(),
                        aula.getUrlImagemCapa(),
                        aula.getDuracaoEmSegundos()
                ))
                .toList();
        return new Resultado(resultado);
    }
}