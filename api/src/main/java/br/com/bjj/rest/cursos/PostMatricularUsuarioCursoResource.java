package br.com.bjj.rest.cursos;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.cursos.MatricularUsuarioCursoService;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RequestMapping("/cursos")
@RestController
@AllArgsConstructor
public class PostMatricularUsuarioCursoResource {

    private final MatricularUsuarioCursoService matricularUsuarioCursoService;

    @PostMapping(path = "/{idCurso}/matricular", produces = "application/json")
    public ResponseEntity<?> matricular(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable("idCurso") String idCurso
            ) {
        matricularUsuarioCursoService.matricular(usuarioAutenticado.getUid(), idCurso);
        return ResponseEntity.ok().build();
    }

}
