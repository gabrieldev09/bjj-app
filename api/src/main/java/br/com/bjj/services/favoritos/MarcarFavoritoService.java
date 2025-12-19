package br.com.bjj.services.favoritos;

import br.com.bjj.models.Favorito;
import br.com.bjj.repositories.FavoritoRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class MarcarFavoritoService {

    private final FavoritoRepository favoritoRepository;

    public void marcar(String uid, String idAula, boolean favorito) {
        var idFavorito = Favorito.Id.builder()
                .idUsuario(uid)
                .idAula(idAula)
                .build();

        var resultadoConsulta = favoritoRepository.findById(idFavorito);

        if (resultadoConsulta.isEmpty()) {

            if (favorito) {
                var favoritoNovo = new Favorito();
                favoritoNovo.setId(idFavorito);
                favoritoRepository.save(favoritoNovo);
                return;
            }

        } else {
            var favoritoExistente = resultadoConsulta.get();
            if (!favorito) {
                favoritoRepository.delete(favoritoExistente);
            }
        }
    }

}
