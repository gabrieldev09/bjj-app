package br.com.bjj.repositories;

import br.com.bjj.models.Aula;
import br.com.bjj.models.RegistroVisualizacaoAula;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface RegistroVisualizacaoAulaRepository extends JpaRepository<RegistroVisualizacaoAula, String> {

    /**
     * Retorna as *n* aulas mais visualizadas, ordenadas pelo número de visualizações em ordem decrescente.
     *
     * Use o parâmetro {@code Pageable} para definir o limite (top n) e, se desejar,
     * paginação adicional.  Exemplos de chamada:
     *
     * <pre>
     * // Top 10
     * List<Aula> top10 = repo.findMostViewed(PageRequest.of(0, 10));
     *
     * // Top 5
     * List<Aula> top5  = repo.findMostViewed(PageRequest.of(0, 5));
     * </pre>
     */
    @Query("""
       SELECT a
       FROM   RegistroVisualizacaoAula r
              JOIN r.aula a
                     WHERE a.habilitado = true AND a.modulo.habilitado = true AND a.modulo.curso.habilitado = true
       GROUP  BY a.id,
               a.nome,
               a.descricao,
               a.urlImagemCapa,
               a.urlVideo,
               a.modulo
       ORDER  BY COUNT(r) DESC
       """)
    List<Aula> findMostViewed(Pageable pageable);


    /**
     * Retorna as <i>n</i> aulas mais visualizadas dentro de uma categoria específica,
     * ignorando as que estiverem em {@code idsParaExcluir}.
     *
     * <pre>
     * // Top 5 da categoria "guardas" (ignorando duas aulas)
     * List<Aula> top5 = repo.findMostViewedByCategoryExcluding(
     *         "guardas",
     *         List.of("aulaId1", "aulaId2"),
     *         PageRequest.of(0, 5));
     * </pre>
     *
     * @param idCategoria   ID da categoria desejada
     * @param idsParaExcluir Lista de IDs de aulas que não devem aparecer no ranking.
     *                       Passe {@code null} ou uma coleção vazia para não excluir nada.
     * @param pageable      Defina o limite  ➜  {@code PageRequest.of(0, n)}
     */
    @Query("""
       SELECT a
       FROM   CategoriaAula ca
              JOIN  ca.aula         a
              LEFT JOIN RegistroVisualizacaoAula r
                     ON r.aula = a
       WHERE  ca.id.idCategoria = :idCategoria
         AND ( :#{#idsParaExcluir == null || #idsParaExcluir.isEmpty()} = true
               OR a.id NOT IN :idsParaExcluir )
                      AND a.habilitado = true AND a.modulo.habilitado = true AND a.modulo.curso.habilitado = true
       GROUP BY a.id,
                a.nome,
                a.descricao,
                a.urlImagemCapa,
                a.urlVideo,
                a.modulo
       ORDER BY COUNT(r) DESC
       """)
    List<Aula> findMostViewedByCategoryExcluding(@Param("idCategoria")    String idCategoria,
                                                 @Param("idsParaExcluir") List<String> idsParaExcluir,
                                                 Pageable                 pageable);


    @Query("SELECT r FROM RegistroVisualizacaoAula r WHERE r.usuario.id = :uid AND r.aula.habilitado = true AND r.aula.modulo.habilitado = true AND r.aula.modulo.curso.habilitado = true ORDER BY r.dataHoraVisualizacao DESC")
    List<RegistroVisualizacaoAula> buscarUltimosRegistroVisualizacaoUsuario(String uid, Pageable pageable);
}
