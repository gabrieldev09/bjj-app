package br.com.bjj.repositories;

import br.com.bjj.models.RegistroConclusaoAula;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

public interface RegistroConclusaoAulaRepository extends JpaRepository<RegistroConclusaoAula, RegistroConclusaoAula.Id> {

    @Query("SELECT COUNT(ac.id.idAula) FROM RegistroConclusaoAula ac WHERE ac.aula.modulo.curso.id = :idCurso AND ac.id.idUsuario = :uid")
    int contarTotalAulasConcluidasCurso(String idCurso, String uid);
}
