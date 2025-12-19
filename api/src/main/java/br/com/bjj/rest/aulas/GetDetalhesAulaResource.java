package br.com.bjj.rest.aulas;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.aulas.BuscarDetalhesAulaService;
import lombok.AllArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/aulas")
@AllArgsConstructor
public class GetDetalhesAulaResource {

    private final BuscarDetalhesAulaService buscarDetalhesAulaService;

    @GetMapping("/{idAula}")
    public BuscarDetalhesAulaService.DetalhesAula buscar(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable("idAula") String idAula
            ) {
        return buscarDetalhesAulaService.buscarDetalhesAula(usuarioAutenticado.getUid(), idAula);
    }
}
