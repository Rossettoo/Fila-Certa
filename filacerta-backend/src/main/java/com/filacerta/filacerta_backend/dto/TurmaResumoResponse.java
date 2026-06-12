package com.filacerta.filacerta_backend.dto;

public record TurmaResumoResponse(
        Long id,
        String faixaEtaria,
        Integer capacidade,
        Integer vagasDisponiveis
) {
}
