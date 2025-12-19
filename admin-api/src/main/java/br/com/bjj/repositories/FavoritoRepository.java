package br.com.bjj.repositories;

import br.com.bjj.models.Aula;
import br.com.bjj.models.Favorito;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface FavoritoRepository extends JpaRepository<Favorito, Favorito.Id> {

    @Query("SELECT f.aula FROM Favorito f WHERE f.usuario.id = :uid ORDER BY f.aula.nome")
    List<Aula> buscarAulasFavoritas(String uid);

}
