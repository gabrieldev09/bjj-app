package br.com.bjj.services.cursos;

import br.com.bjj.models.CursoUsuario;
import br.com.bjj.repositories.CursoRepository;
import br.com.bjj.repositories.CursoUsuarioRepository;
import br.com.bjj.repositories.UsuarioRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@AllArgsConstructor
public class MatricularUsuarioCursoService {

    private CursoUsuarioRepository cursoUsuarioRepository;

    public void matricular(String uid, String idCurso) {
        var id = CursoUsuario.Id.builder()
                .idUsuario(uid)
                .idCurso(idCurso)
                .build();

        var resultadoConsulta = cursoUsuarioRepository.findById(id);

        if (resultadoConsulta.isPresent()) {
            return;
        }

        var cursoUsuario = new CursoUsuario();
        cursoUsuario.setId(id);
        cursoUsuario.setArquivado(false);
        cursoUsuario.setBaixar(false);
        cursoUsuario.setDataHoraMatricula(LocalDateTime.now());
        cursoUsuarioRepository.save(cursoUsuario);
    }

}
