package com.filacerta.filacerta_backend.repository;

import com.filacerta.filacerta_backend.model.CriterioAtendido;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CriterioAtendidoRepository extends JpaRepository<CriterioAtendido, Long> {
    List<CriterioAtendido> findByDocUrlIsNotNull();
}
