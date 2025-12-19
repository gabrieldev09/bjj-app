package br.com.bjj.rest.cursos;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.cursos.BuscarCursosUsuarioService;
import lombok.AllArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/cursos")
@AllArgsConstructor
public class GetCursosUsuarioResource {

    private final BuscarCursosUsuarioService buscarCursosUsuarioService;

    @GetMapping(path = "/usuario")
    public BuscarCursosUsuarioService.Resultado buscar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado
            ) {
        return buscarCursosUsuarioService.buscar(usuarioAutenticado.getUid());
    }
}
