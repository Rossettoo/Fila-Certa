package com.filacerta.filacerta_backend.dto;

public record ResponsavelResponse(
        Long id,
        String nome,
        String cpf,
        String telefone,
        String email
) {
}
