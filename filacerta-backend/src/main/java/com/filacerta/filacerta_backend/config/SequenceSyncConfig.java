package com.filacerta.filacerta_backend.config;

import jakarta.annotation.PostConstruct;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import javax.sql.DataSource;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class SequenceSyncConfig {

    private final DataSource dataSource;
    private final JdbcTemplate jdbcTemplate;

    @PostConstruct
    void sincronizarSequencesPostgres() throws SQLException {
        try (Connection connection = dataSource.getConnection()) {
            if (!"PostgreSQL".equalsIgnoreCase(connection.getMetaData().getDatabaseProductName())) {
                return;
            }
        }

        List.of(
                "creche",
                "turma",
                "crianca",
                "responsavel",
                "inscricao",
                "criterio_atendido",
                "documento",
                "evento_historico",
                "notificacao"
        ).forEach(this::sincronizar);
    }

    private void sincronizar(String tabela) {
        jdbcTemplate.execute("""
                SELECT setval(
                    pg_get_serial_sequence('%s', 'id'),
                    COALESCE((SELECT MAX(id) FROM %s), 0) + 1,
                    false
                )
                """.formatted(tabela, tabela));
    }
}
