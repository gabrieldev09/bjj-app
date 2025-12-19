package br.com.bjj.rest.usuarios;

import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.usuarios.RegistrarCadastroInicialUsuarioService;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/usuarios")
@AllArgsConstructor
public class PostCadastroInicialResource {

    public record Cadastro(String nome, String email) {}

    private final RegistrarCadastroInicialUsuarioService registrarCadastroInicialUsuarioService;

    @PostMapping(path = "/cadastro_inicial", consumes = "application/json")
    public ResponseEntity<?> registrar(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @RequestBody Cadastro dto
            ) {

        var dadosCadastro = new RegistrarCadastroInicialUsuarioService.Cadastro(dto.nome, dto.email);

        registrarCadastroInicialUsuarioService.registrar(usuario.getUid(), dadosCadastro);
        return ResponseEntity.ok().build();
    }

}