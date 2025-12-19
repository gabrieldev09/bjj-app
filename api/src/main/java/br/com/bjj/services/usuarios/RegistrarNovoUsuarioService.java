package br.com.bjj.services.usuarios;

import br.com.bjj.models.Usuario;
import br.com.bjj.repositories.UsuarioRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@AllArgsConstructor
public class RegistrarNovoUsuarioService {

    public record Dados(String idFirebase) {}

    private final UsuarioRepository usuarioRepository;


    public Usuario registrar(Dados dados) {

        var resultadoConsulta = usuarioRepository.findById(dados.idFirebase);

        if (resultadoConsulta.isPresent()) {
            return resultadoConsulta.get();
        }

        var usuario = new Usuario();
        usuario.setId(dados.idFirebase);
        usuario.setDataHoraCadastro(LocalDateTime.now());
        usuario.setDataHoraAtualizacao(usuario.getDataHoraCadastro());
        return usuarioRepository.save(usuario);

    }

}
