package com.filacerta.filacerta_backend.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import java.util.List;

public record InscricaoSimplesRequest(
        @NotNull Long turmaId,
        @Valid @NotNull CriancaRequest crianca,
        @Valid @NotNull ResponsavelRequest responsavel,
        @Valid @NotEmpty List<CriterioAtendidoRequest> criterios
) {
}
