package br.com.bjj.repositories;

import br.com.bjj.models.Categoria;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface CategoriaRepository extends JpaRepository<Categoria, String> {

    @Query("SELECT c FROM Categoria c ORDER BY c.nome")
    List<Categoria> buscarTodasOrdenadasPorNome();

}
