package br.com.bjj.services.pesquisa;

import br.com.bjj.models.RegistroAcessoAulaPesquisa;
import br.com.bjj.repositories.AulaRepository;
import br.com.bjj.repositories.RegistroAcessoAulaPesquisaRepository;
import br.com.bjj.repositories.UsuarioRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.UUID;

@Service
@AllArgsConstructor
public class RegistrarAcessoAulaPesquisaService {


    private final RegistroAcessoAulaPesquisaRepository registroAcessoAulaPesquisaRepository;
    private final UsuarioRepository usuarioRepository;
    private final AulaRepository aulaRepository;

    public void registrar(String uid, String idAula) {
        var usuario = usuarioRepository.findById(uid).orElseThrow();
        var aula = aulaRepository.findById(idAula).orElseThrow();

        var registro = new RegistroAcessoAulaPesquisa();
        registro.setId(UUID.randomUUID().toString());
        registro.setAula(aula);
        registro.setUsuario(usuario);
        registro.setDataHoraAcesso(LocalDateTime.now());

        registroAcessoAulaPesquisaRepository.save(registro);
    }
}
