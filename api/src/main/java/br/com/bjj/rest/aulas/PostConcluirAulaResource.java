package br.com.bjj.rest.aulas;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.aulas.ConcluirAulaService;
import br.com.bjj.services.favoritos.MarcarFavoritoService;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/aulas")
@AllArgsConstructor
public class PostConcluirAulaResource {

    private final ConcluirAulaService concluirAulaService;

    @PostMapping(
            path = "/{idAula}/concluir/{concluida}",
            produces = "application/json"
    )
    public ResponseEntity<?> marcar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable String idAula,
            @PathVariable("concluida") boolean concluida
    ) {
        concluirAulaService.marcar(usuarioAutenticado.getUid(), idAula, concluida);
        return ResponseEntity.ok().build();
    }

}
