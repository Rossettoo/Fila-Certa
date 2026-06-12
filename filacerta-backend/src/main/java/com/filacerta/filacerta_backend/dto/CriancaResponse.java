package com.filacerta.filacerta_backend.dto;

import java.time.LocalDate;

public record CriancaResponse(
        Long id,
        String nome,
        LocalDate dataNascimento,
        String cpf
) {
}
