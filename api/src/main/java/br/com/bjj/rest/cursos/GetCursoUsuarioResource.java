package br.com.bjj.rest.cursos;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.cursos.BuscarCursoUsuarioService;
import lombok.AllArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/cursos")
@AllArgsConstructor
public class GetCursoUsuarioResource {

    private final BuscarCursoUsuarioService buscarCursoUsuarioService;

    @GetMapping(
            path = "/{idCurso}/usuario"
    )
    public BuscarCursoUsuarioService.CursoUsuario buscar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable("idCurso") String idCurso
            ) {
        return buscarCursoUsuarioService.buscar(usuarioAutenticado.getUid(), idCurso);
    }
}
