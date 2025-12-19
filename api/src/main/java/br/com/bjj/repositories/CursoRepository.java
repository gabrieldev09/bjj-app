package br.com.bjj.repositories;

import br.com.bjj.models.Curso;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface CursoRepository extends JpaRepository<Curso, String> {

    @Query("SELECT c FROM Curso c WHERE c.habilitado = true ORDER BY c.nome")
    List<Curso> buscarOrdenadosPorNome();

}
