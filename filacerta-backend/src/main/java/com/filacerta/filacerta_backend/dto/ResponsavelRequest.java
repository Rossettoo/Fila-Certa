package com.filacerta.filacerta_backend.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public record ResponsavelRequest(
        @NotBlank String nome,
        @NotBlank String cpf,
        @NotBlank String telefone,
        @Email @NotBlank String email
) {
}
