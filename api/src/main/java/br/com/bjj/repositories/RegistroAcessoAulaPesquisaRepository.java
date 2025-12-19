package br.com.bjj.repositories;

import br.com.bjj.models.Aula;
import br.com.bjj.models.RegistroAcessoAulaPesquisa;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface RegistroAcessoAulaPesquisaRepository extends JpaRepository<RegistroAcessoAulaPesquisa, String> {

    @Query("""
       SELECT a
       FROM   RegistroAcessoAulaPesquisa r
              JOIN r.aula a
       GROUP  BY a.id,
               a.nome,
               a.descricao,
               a.urlImagemCapa,
               a.urlVideo,
               a.modulo
       ORDER  BY COUNT(r) DESC
       """)
    List<Aula> buscarMaisAcessadas(Pageable pageable);

}
