package br.com.bjj.rest.cursos;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.cursos.BuscarCursosService;
import br.com.bjj.services.destaques.BuscarDestaquesService;
import lombok.AllArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/cursos")
@AllArgsConstructor
public class GetCursosResource {

    public final BuscarCursosService buscarCursosService;

    @GetMapping(path = "", produces = MediaType.APPLICATION_JSON_VALUE)
    public BuscarCursosService.Resultado buscar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado
            ) {
        return buscarCursosService.buscar(usuarioAutenticado.getUid());
    }

}
