package br.com.bjj.services.cursos;

import br.com.bjj.models.CursoUsuario;
import br.com.bjj.repositories.CursoUsuarioRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class MarcarCursoParaBaixarService {

    private CursoUsuarioRepository cursoUsuarioRepository;

    public void marcar(String uid, String idCurso, boolean baixar) {
        var id = CursoUsuario.Id.builder()
                .idUsuario(uid)
                .idCurso(idCurso)
                .build();

        var resultadoConsulta = cursoUsuarioRepository.findById(id);

        if (resultadoConsulta.isEmpty()) {
            return;
        }

        var cursoUsuario = resultadoConsulta.get();
        cursoUsuario.setBaixar(baixar);
        cursoUsuarioRepository.save(cursoUsuario);
    }

}
