package br.com.bjj.repositories;

import br.com.bjj.models.Aula;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface AulaRepository extends JpaRepository<Aula, String> {

    /**
     * Pesquisa por trecho (case-insensitive) no nome da aula, do módulo, do curso **ou da categoria**.
     *
     * <pre>
     * var aulas = aulaRepo.pesquisar("guarda", PageRequest.of(0, 20));
     * </pre>
     */
    @Query("""
           SELECT DISTINCT a
           FROM   Aula a
                  LEFT JOIN a.modulo                m
                  LEFT JOIN m.curso                 c
                  LEFT JOIN CategoriaAula           ca ON ca.aula      = a
                  LEFT JOIN ca.categoria            cat
           WHERE  LOWER(a.nome)  LIKE LOWER(CONCAT('%', :termo, '%'))
              OR  LOWER(m.nome)  LIKE LOWER(CONCAT('%', :termo, '%'))
              OR  LOWER(c.nome)  LIKE LOWER(CONCAT('%', :termo, '%'))
              OR  LOWER(cat.nome)LIKE LOWER(CONCAT('%', :termo, '%'))
              AND a.habilitado = true AND m.habilitado = true AND c.habilitado = true
           """)
    List<Aula> pesquisar(@Param("termo") String termo, Pageable pageable);

    @Query("SELECT COUNT(a.id) FROM Aula a WHERE a.modulo.curso.id = :idCurso AND a.habilitado = true AND a.modulo.habilitado = true")
    int contarTotalAulasCurso(String idCurso);

    @Query("SELECT a FROM Aula a WHERE a.modulo.id = :idModulo AND a.habilitado = true ORDER BY a.ordem")
    List<Aula> buscarHabilitadasPorIdModulo(String idModulo);

    @Query("SELECT ca.aula FROM CategoriaAula ca WHERE ca.categoria.id = :idCategoria AND ca.aula.habilitado = true AND ca.aula.modulo.habilitado = true AND ca.aula.modulo.curso.habilitado = true ORDER BY function('RANDOM')")
    List<Aula> buscarHabilitadasPorIdCategoriaOrderByRandom(String idCategoria, Pageable pageable);

    @Query("SELECT a FROM Aula a WHERE a.habilitado = true AND a.modulo.habilitado = true AND a.modulo.curso.habilitado = true ORDER BY a.id DESC")
    List<Aula> buscarAulasMaisRecentes(Pageable pageable);
}
