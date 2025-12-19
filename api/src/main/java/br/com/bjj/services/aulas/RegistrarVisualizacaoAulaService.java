package br.com.bjj.services.aulas;

import br.com.bjj.models.RegistroVisualizacaoAula;
import br.com.bjj.repositories.AulaRepository;
import br.com.bjj.repositories.RegistroVisualizacaoAulaRepository;
import br.com.bjj.repositories.UsuarioRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.UUID;

@Service
@AllArgsConstructor
public class RegistrarVisualizacaoAulaService {

    private final RegistroVisualizacaoAulaRepository registroVisualizacaoAulaRepository;
    private final UsuarioRepository usuarioRepository;
    private final AulaRepository aulaRepository;


    public void registrarVisualizacao(String uid, String idAula) {

        var usuario = usuarioRepository.findById(uid).orElseThrow();
        var aula = aulaRepository.findById(idAula).orElseThrow();

        var registro = new RegistroVisualizacaoAula();
        registro.setId(UUID.randomUUID().toString());
        registro.setDataHoraVisualizacao(LocalDateTime.now());
        registro.setAula(aula);
        registro.setUsuario(usuario);
        registroVisualizacaoAulaRepository.save(registro);
    }

}
