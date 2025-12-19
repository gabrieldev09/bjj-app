package br.com.bjj.repositories;

import br.com.bjj.models.Modulo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface ModuloRepository extends JpaRepository<Modulo, String> {

    @Query("SELECT m FROM Modulo m WHERE m.curso.id = :idCurso AND m.habilitado = true ORDER BY m.ordem")
    List<Modulo> buscarHabilitadosPorIdCurso(String idCurso);

}
