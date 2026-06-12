package com.filacerta.filacerta_backend.repository;

import com.filacerta.filacerta_backend.model.Notificacao;
import org.springframework.data.jpa.repository.JpaRepository;

public interface NotificacaoRepository extends JpaRepository<Notificacao, Long> {
}
