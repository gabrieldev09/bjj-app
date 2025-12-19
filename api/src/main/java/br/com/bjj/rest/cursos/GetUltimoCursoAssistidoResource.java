package br.com.bjj.rest.cursos;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.aulas.BuscarUltimoCursoVisualizadoService;
import lombok.AllArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/cursos")
@AllArgsConstructor
public class GetUltimoCursoAssistidoResource {

    private final BuscarUltimoCursoVisualizadoService buscarUltimoCursoVisualizadoService;

    @GetMapping(path = "/ultimo_visualizado", produces = MediaType.APPLICATION_JSON_VALUE)
    public BuscarUltimoCursoVisualizadoService.Resultado buscar(
            @AuthenticationPrincipal UsuarioAutenticado usuario
            ) {
        return buscarUltimoCursoVisualizadoService.buscar(usuario.getUid());
    }

}
