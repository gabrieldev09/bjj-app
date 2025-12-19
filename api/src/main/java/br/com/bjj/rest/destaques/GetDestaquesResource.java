package br.com.bjj.rest.destaques;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.destaques.BuscarDestaquesService;
import lombok.AllArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/destaques")
@AllArgsConstructor
public class GetDestaquesResource {

    public final BuscarDestaquesService buscarDestaquesService;

    @GetMapping(path = "", produces = MediaType.APPLICATION_JSON_VALUE)
    public BuscarDestaquesService.Destaques buscar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado
            ) {
        return buscarDestaquesService.buscar(usuarioAutenticado.getUid());
    }

}
