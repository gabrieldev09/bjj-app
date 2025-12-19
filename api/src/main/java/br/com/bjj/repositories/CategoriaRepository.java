package br.com.bjj.repositories;

import br.com.bjj.models.Categoria;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface CategoriaRepository extends JpaRepository<Categoria, String> {

    @Query("SELECT c FROM Categoria c WHERE c.id IN ('e47314b6-c3af-4e81-9fb4-47a3ab4477d2', '0bdcf691-ad6a-485f-b4ff-97060045968b', 'c2aadeab-509c-4062-88f4-643fa6655499') ORDER BY c.nome")
    List<Categoria> buscarCategoriasRaiz();

    /**
     * Devolve as categorias ordenadas pelo total de visualizações (decrescente).
     *
     * *Inclui categorias sem visualizações* – o `LEFT JOIN` garante que
     * o `COUNT(r)` seja zero nesses casos.
     *
     * Exemplo de chamada:
     * <pre>
     * List<Categoria> top10 = repo.buscarCategoriasComMaisVisualizacoes(
     *         PageRequest.of(0, 10));
     * </pre>
     */
    @Query("""
           SELECT c
           FROM   Categoria            c
                  LEFT JOIN CategoriaAula            ca ON ca.categoria = c
                  LEFT JOIN RegistroVisualizacaoAula r  ON r.aula      = ca.aula
           GROUP BY c.id,
                    c.nome                    
           ORDER BY COUNT(r) DESC
           """)
    List<Categoria> buscarCategoriasComMaisVisualizacoes(Pageable page);

}
