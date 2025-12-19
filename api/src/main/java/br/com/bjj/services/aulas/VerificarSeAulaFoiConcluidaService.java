package br.com.bjj.services.aulas;

import br.com.bjj.models.RegistroConclusaoAula;
import br.com.bjj.repositories.RegistroConclusaoAulaRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class VerificarSeAulaFoiConcluidaService {

    private final RegistroConclusaoAulaRepository registroConclusaoAulaRepository;

    public record Resultado(boolean concluida) {}

    public Resultado verificar(String uid, String idAula) {
        var id = RegistroConclusaoAula.Id.builder()
                .idUsuario(uid)
                .idAula(idAula)
                .build();

        var concluida = registroConclusaoAulaRepository.findById(id).isPresent();

        return new Resultado(concluida);
    }

}
