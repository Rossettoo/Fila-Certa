package com.filacerta.filacerta_backend.dto;

import java.time.LocalDateTime;

public record HistoricoResponse(
        Long id,
        LocalDateTime dataEvento,
        String descricao
) {
}
