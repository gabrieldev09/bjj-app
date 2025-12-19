package br.com.bjj.services;

import br.com.bjj.repositories.UsuarioRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@AllArgsConstructor
public class ExcluirContaService {

    private final UsuarioRepository usuarioRepository;
    private final ExcluirContaFirebaseAuthService excluirContaFirebaseAuthService;

    public record Resultado(boolean sucesso) {}

    public Resultado excluir(String uid, String motivo) {
        return _apagarDadosUsuario(uid, motivo);
    }

    private Resultado _apagarDadosUsuario(String uid, String motivo) {
        var usuario = usuarioRepository.findById(uid).orElseThrow();
        usuario.setDataHoraAtualizacao(LocalDateTime.now());
        usuario.setNome("Excluído");
        usuario.setEmail(uid + "@excluido.com");
        usuario.setFcmToken(null);
        usuario.setUrlFoto(null);
        usuario.setMotivoExclusaoConta(motivo);

        var sucesso = excluirContaFirebaseAuthService.excluir(uid);

        if (!sucesso) {
            return new Resultado(false);
        }

        usuarioRepository.save(usuario);

        return new Resultado(true);
    }

}
