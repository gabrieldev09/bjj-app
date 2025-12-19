package br.com.bjj.rest.favoritos;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.favoritos.BuscarFavoritosService;
import lombok.AllArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/favoritos")
@AllArgsConstructor
public class GetFavoritosResource {

    private final BuscarFavoritosService buscarFavoritosService;

    @GetMapping(produces = "application/json")
    public BuscarFavoritosService.Resultado buscar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado
            ) {
        return buscarFavoritosService.buscarFavoritos(usuarioAutenticado.getUid());
    }

}
