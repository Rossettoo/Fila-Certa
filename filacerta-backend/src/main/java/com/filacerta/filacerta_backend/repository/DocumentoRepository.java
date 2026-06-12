package com.filacerta.filacerta_backend.repository;

import com.filacerta.filacerta_backend.model.Documento;
import com.filacerta.filacerta_backend.model.StatusDocumento;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DocumentoRepository extends JpaRepository<Documento, Long> {
    List<Documento> findByStatusOrderByDataEnvioDesc(StatusDocumento status);

    boolean existsByCriterioId(Long criterioId);
}
