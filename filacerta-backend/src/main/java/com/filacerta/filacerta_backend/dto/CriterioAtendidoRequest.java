package com.filacerta.filacerta_backend.dto;

import com.filacerta.filacerta_backend.model.TipoCriterio;
import jakarta.validation.constraints.NotNull;

public record CriterioAtendidoRequest(
        @NotNull TipoCriterio tipo,
        @NotNull Boolean comprovado,
        String docUrl
) {
}
