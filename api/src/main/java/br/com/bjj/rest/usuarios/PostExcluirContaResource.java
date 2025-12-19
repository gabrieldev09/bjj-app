package br.com.bjj.rest.usuarios;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.ExcluirContaService;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import lombok.AllArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/contas")
@AllArgsConstructor
public class PostExcluirContaResource {

    private static final Gson GSON = new GsonBuilder()
            .setPrettyPrinting()
            .create();

    private final ExcluirContaService excluirContaService;

    public record Form(String motivo, String descricao) {}

    @PostMapping(path = "/solicitar_exclusao", produces = "application/json")
    public ExcluirContaService.Resultado excluir(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @RequestBody Form solicitacao
            ) {
        var motivo = GSON.toJson(solicitacao);
        return excluirContaService.excluir(usuario.getUid(), motivo);
    }

}