package br.com.bjj.services.aulas;

import br.com.bjj.models.RegistroConclusaoAula;
import br.com.bjj.repositories.RegistroConclusaoAulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class ConcluirAulaService {

    private final RegistroConclusaoAulaRepository registroConclusaoAulaRepository;

    public void marcar(String uid, String idAula, boolean concluida) {
        var id = RegistroConclusaoAula.Id.builder()
                .idUsuario(uid)
                .idAula(idAula)
                .build();

        var resultadoConsulta = registroConclusaoAulaRepository.findById(id);

        if (resultadoConsulta.isEmpty()) {

            if (concluida) {
                var registro = new RegistroConclusaoAula();
                registro.setId(id);
                registroConclusaoAulaRepository.save(registro);
                return;
            }

        } else {
            var registroExistente = resultadoConsulta.get();
            if (!concluida) {
                registroConclusaoAulaRepository.delete(registroExistente);
            }
        }
    }

}
