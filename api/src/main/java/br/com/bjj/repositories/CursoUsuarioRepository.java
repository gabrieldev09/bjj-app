package br.com.bjj.repositories;

import br.com.bjj.models.CursoUsuario;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface CursoUsuarioRepository extends JpaRepository<CursoUsuario, CursoUsuario.Id> {

    @Query("SELECT c FROM CursoUsuario c JOIN FETCH c.curso WHERE c.usuario.id = :uid ORDER BY c.curso.nome")
    List<CursoUsuario> buscarCursosUsuarioJoinFetchCursoOrdenadosPorNome(String uid);

}