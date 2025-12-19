package br.com.bjj.services;

import br.com.bjj.models.Usuario;
import br.com.bjj.repositories.UsuarioRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
@AllArgsConstructor
public class RegistrarFcmTokenService {

    public record FcmToken(String token) {}

    private final UsuarioRepository usuarioRepository;

    public void registrar(FcmToken args, String uid) {
        
        Optional<Usuario> resultadoConsulta = usuarioRepository.findById(uid);
        
        if (resultadoConsulta.isEmpty()) {
            return;
        }
        
        Usuario usuario = resultadoConsulta.get();
        
        usuario.setFcmToken(args.token);
        
        usuarioRepository.save(usuario);        
    }
}