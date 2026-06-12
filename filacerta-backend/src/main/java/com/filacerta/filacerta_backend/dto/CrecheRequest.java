package com.filacerta.filacerta_backend.dto;

import jakarta.validation.constraints.NotBlank;

public record CrecheRequest(
        @NotBlank String nome,
        @NotBlank String endereco
) {
}
