package br.com.bjj.rest.aulas;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.aulas.VerificarSeAulaFoiConcluidaService;
import br.com.bjj.services.favoritos.VerificarSeAulaFavoritadaService;
import lombok.AllArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/aulas")
@AllArgsConstructor
public class GetConcluidaResource {

    private final VerificarSeAulaFoiConcluidaService verificarSeAulaFoiConcluidaService;

    @GetMapping(
            path = "/{idAula}/concluida",
            produces = "application/json"
    )
    public VerificarSeAulaFoiConcluidaService.Resultado marcar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable String idAula
    ) {
        return verificarSeAulaFoiConcluidaService.verificar(usuarioAutenticado.getUid(), idAula);
    }

}
