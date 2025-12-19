package br.com.bjj.services.usuarios;

import br.com.bjj.repositories.UsuarioRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class RegistrarCadastroInicialUsuarioService {

    public record Cadastro(String nome, String email) {}

    private final UsuarioRepository usuarioRepository;

    public void registrar(String uid, Cadastro record) {
        var usuario = usuarioRepository.findById(uid).orElseThrow();

        usuario.setNome(record.nome);
        usuario.setEmail(record.email);

        usuarioRepository.save(usuario);
    }

}
