package br.com.bjj.services.favoritos;

import br.com.bjj.models.Favorito;
import br.com.bjj.repositories.FavoritoRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class VerificarSeAulaFavoritadaService {

    private final FavoritoRepository favoritoRepository;

    public record Resultado(boolean favorito) {}

    public Resultado verificar(String uid, String idAula) {
        var idFavorito = Favorito.Id.builder()
                .idUsuario(uid)
                .idAula(idAula)
                .build();

        var favorito = favoritoRepository.findById(idFavorito).isPresent();

        return new Resultado(favorito);
    }

}
