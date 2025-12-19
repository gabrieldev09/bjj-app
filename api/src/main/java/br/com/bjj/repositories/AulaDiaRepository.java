package br.com.bjj.repositories;

import br.com.bjj.models.AulaDia;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AulaDiaRepository extends JpaRepository<AulaDia, AulaDia.Id> {
}
