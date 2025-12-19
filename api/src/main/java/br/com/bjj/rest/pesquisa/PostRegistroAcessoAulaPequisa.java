package br.com.bjj.rest.pesquisa;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.pesquisa.RegistrarAcessoAulaPesquisaService;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/pesquisa")
@AllArgsConstructor
public class PostRegistroAcessoAulaPequisa {

    private final RegistrarAcessoAulaPesquisaService registrarAcessoAulaPesquisaService;

    @PostMapping(path = "/acesso/{idAula}", produces = "application/json")
    public ResponseEntity<?> registrarAcesso(
            @AuthenticationPrincipal UsuarioAutenticado usuarioAutenticado,
            @PathVariable("idAula") String idAula
    ) {
        registrarAcessoAulaPesquisaService.registrar(usuarioAutenticado.getUid(), idAula);
        return ResponseEntity.ok().build();
    }
}