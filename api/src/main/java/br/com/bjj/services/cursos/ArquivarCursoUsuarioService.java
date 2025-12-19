package br.com.bjj.services.cursos;

import br.com.bjj.models.CursoUsuario;
import br.com.bjj.repositories.CursoUsuarioRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@AllArgsConstructor
public class ArquivarCursoUsuarioService {

    private CursoUsuarioRepository cursoUsuarioRepository;

    public void arquivar(String uid, String idCurso, boolean arquivado) {
        var id = CursoUsuario.Id.builder()
                .idUsuario(uid)
                .idCurso(idCurso)
                .build();

        var resultadoConsulta = cursoUsuarioRepository.findById(id);

        if (resultadoConsulta.isEmpty()) {
            return;
        }

        var cursoUsuario = resultadoConsulta.get();
        cursoUsuario.setArquivado(arquivado);
        cursoUsuarioRepository.save(cursoUsuario);
    }

}
