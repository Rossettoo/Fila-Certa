package com.filacerta.filacerta_backend.repository;

import com.filacerta.filacerta_backend.model.Crianca;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CriancaRepository extends JpaRepository<Crianca, Long> {
    Optional<Crianca> findByCpf(String cpf);
}
