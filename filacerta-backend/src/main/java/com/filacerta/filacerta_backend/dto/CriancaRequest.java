package com.filacerta.filacerta_backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;

public record CriancaRequest(
        @NotBlank String nome,
        @NotNull LocalDate dataNascimento,
        @NotBlank String cpf
) {
}
