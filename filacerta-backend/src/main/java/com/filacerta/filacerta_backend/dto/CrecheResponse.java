package com.filacerta.filacerta_backend.dto;

import java.util.List;

public record CrecheResponse(
        Long id,
        String nome,
        String endereco,
        List<TurmaResumoResponse> turmas
) {
}
