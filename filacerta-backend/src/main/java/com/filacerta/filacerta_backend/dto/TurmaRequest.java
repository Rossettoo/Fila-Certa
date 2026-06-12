package com.filacerta.filacerta_backend.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record TurmaRequest(
        @NotBlank String faixaEtaria,
        @NotNull @Min(1) Integer capacidade,
        @NotNull @Min(0) Integer vagasDisponiveis
) {
}
