package br.com.bjj.rest.favoritos;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.favoritos.VerificarSeAulaFavoritadaService;
import lombok.AllArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping(path = "/favoritos")
@AllArgsConstructor
public class GetFavoritoResource {

    private final VerificarSeAulaFavoritadaService verificarSeAulaFavoritadaService;

    @GetMapping(
            path = "/{idAula}/favorito",
            produces = "application/json"
    )
    public VerificarSeAulaFavoritadaService.Resultado marcar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable String idAula
    ) {
        return verificarSeAulaFavoritadaService.verificar(usuarioAutenticado.getUid(), idAula);
    }

}
