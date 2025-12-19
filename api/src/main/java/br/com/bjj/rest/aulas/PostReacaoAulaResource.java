package br.com.bjj.rest.aulas;

import br.com.bjj.models.ReacaoAula;
import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.aulas.RegistrarReacaoAulaService;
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
public class PostReacaoAulaResource {

    private final RegistrarReacaoAulaService registrarReacaoAulaService;

    @PostMapping(path = "/{idAula}/reacoes/{reacao}", produces = "application/json")
    public ResponseEntity<?> registrarReacao(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable("idAula") String idAula,
            @PathVariable("reacao") ReacaoAula.TipoReacao reacao
            ) {
        var registro = new RegistrarReacaoAulaService.Registro(
                usuarioAutenticado.getUid(),
                idAula,
                reacao);
        registrarReacaoAulaService.registrar(registro);
        return ResponseEntity.ok().build();
    }

}
