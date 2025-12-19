package br.com.bjj.rest.aulas;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.aulas.RegistrarVisualizacaoAulaService;
import lombok.AllArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/aulas")
@AllArgsConstructor
public class PostRegistroVisualizacaoAulaResource {

    private final RegistrarVisualizacaoAulaService registrarVisualizacaoAulaService;

    @PostMapping("/{idAula}/visualizacao")
    public void registrarVisualizacao(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable("idAula") String idAula
            ) {
        registrarVisualizacaoAulaService.registrarVisualizacao(usuarioAutenticado.getUid(), idAula);
    }

}
