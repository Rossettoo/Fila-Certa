package com.filacerta.filacerta_backend.dto;

import com.filacerta.filacerta_backend.model.TipoCriterio;

public record CriterioAtendidoResponse(
        Long id,
        TipoCriterio tipo,
        Boolean comprovado,
        String docUrl
) {
}
