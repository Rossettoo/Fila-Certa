package com.filacerta.filacerta_backend.dto;

import com.filacerta.filacerta_backend.model.TipoCriterio;
import java.time.LocalDateTime;

public record DocumentoPendenteResponse(
        Long id,
        Long inscricaoId,
        Long criterioId,
        TipoCriterio tipo,
        String docUrl,
        String nomeResponsavel,
        String nomeCrianca,
        LocalDateTime enviadoEm
) {
}
