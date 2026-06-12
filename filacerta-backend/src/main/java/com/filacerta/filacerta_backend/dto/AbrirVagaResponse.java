package com.filacerta.filacerta_backend.dto;

public record AbrirVagaResponse(
        Long turmaId,
        Integer vagasDisponiveis,
        FilaItemResponse convocado,
        String mensagem
) {
}
