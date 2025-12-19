package br.com.bjj.rest.favoritos;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.favoritos.MarcarFavoritoService;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/favoritos")
@AllArgsConstructor
public class PostFavoritoResource {

    private final MarcarFavoritoService marcarFavoritoService;

    @PostMapping(
            path = "/{idAula}/marcar/{favorito}",
            produces = "application/json"
    )
    public ResponseEntity<?> marcar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable String idAula,
            @PathVariable("favorito") boolean favorito
    ) {
        marcarFavoritoService.marcar(usuarioAutenticado.getUid(), idAula, favorito);
        return ResponseEntity.ok().build();
    }

}
