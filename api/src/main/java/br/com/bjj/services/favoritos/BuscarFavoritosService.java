package br.com.bjj.services.favoritos;

import br.com.bjj.repositories.FavoritoRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class BuscarFavoritosService {

    public record Resultado(List<Aula> aulas) {}
    public record Aula(
            String id,
            String nome,
            String descricao,
            String urlImagem,
            int duracaoEmSegundos
    ) {}

    private final FavoritoRepository favoritoRepository;

    public Resultado buscarFavoritos(String uid) {
        var aulasFavoritas = favoritoRepository.buscarAulasFavoritas(uid);
        var records = aulasFavoritas.stream()
                .map(aula -> new Aula(
                        aula.getId(),
                        aula.getNome(),
                        aula.getDescricao(),
                        aula.getUrlImagemCapa(),
                        aula.getDuracaoEmSegundos()
                ))
                .toList();
        return new Resultado(records);
    }

}
