package com.filacerta.filacerta_backend.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import java.util.List;

public record InscricaoRequest(
        @NotNull Long responsavelId,
        @NotNull Long turmaId,
        @Valid @NotNull CriancaRequest crianca,
        @Valid @NotEmpty List<CriterioAtendidoRequest> criterios
) {
}
