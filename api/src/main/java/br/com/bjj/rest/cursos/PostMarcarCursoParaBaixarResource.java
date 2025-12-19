package br.com.bjj.rest.cursos;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.cursos.ArquivarCursoUsuarioService;
import br.com.bjj.services.cursos.MarcarCursoParaBaixarService;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RequestMapping(path = "/cursos")
@RestController
@AllArgsConstructor
public class PostMarcarCursoParaBaixarResource {

    private final MarcarCursoParaBaixarService marcarCursoParaBaixarService;

    @PostMapping(path = "/marcar_para_baixar/{idCurso}/{baixar}", produces = "application/json")
    public ResponseEntity<?> arquivar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable("idCurso") String idCurso,
            @PathVariable("baixar") boolean baixar
    ) {
        marcarCursoParaBaixarService.marcar(usuarioAutenticado.getUid(), idCurso, baixar);
        return ResponseEntity.ok().build();
    }
}
