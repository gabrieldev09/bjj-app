package br.com.bjj.repositories;

import br.com.bjj.models.Categoria;
import br.com.bjj.models.CategoriaAula;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface CategoriaAulaRepository extends JpaRepository<CategoriaAula, CategoriaAula.Id> {

    @Query("SELECT c FROM CategoriaAula ca JOIN ca.categoria c WHERE ca.aula.id = :idAula ORDER BY c.nome")
    List<Categoria> buscarCategoriasPorIdAula(String idAula);

}
