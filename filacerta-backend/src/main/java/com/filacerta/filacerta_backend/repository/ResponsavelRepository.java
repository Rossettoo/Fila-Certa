package com.filacerta.filacerta_backend.repository;

import com.filacerta.filacerta_backend.model.Responsavel;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ResponsavelRepository extends JpaRepository<Responsavel, Long> {
    Optional<Responsavel> findByCpf(String cpf);

    boolean existsByCpf(String cpf);
}
