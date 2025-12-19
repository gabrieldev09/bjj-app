package br.com.bjj.repositories;

import br.com.bjj.models.ReacaoAula;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ReacaoAulaRepository extends JpaRepository<ReacaoAula, ReacaoAula.Id> {
}
