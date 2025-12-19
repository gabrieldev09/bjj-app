package br.com.bjj.rest.aulas;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.aulas.BuscarReacoesAulaService;
import br.com.bjj.services.aulas.VerificarSeAulaFoiConcluidaService;
import lombok.AllArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/aulas")
@AllArgsConstructor
public class GetReacaoAulaResource {

    private final BuscarReacoesAulaService buscarReacoesAulaService;

    @GetMapping(
            path = "/{idAula}/reacoes",
            produces = "application/json"
    )
    public BuscarReacoesAulaService.Resultado marcar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable String idAula
    ) {
        return buscarReacoesAulaService.buscar(usuarioAutenticado.getUid(), idAula);
    }

}
