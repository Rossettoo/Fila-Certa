package com.filacerta.filacerta_backend.dto;

import com.filacerta.filacerta_backend.model.StatusInscricao;
import java.time.LocalDateTime;
import java.util.List;

public record InscricaoResponse(
        Long id,
        Integer pontuacao,
        LocalDateTime dataCadastro,
        StatusInscricao status,
        ResponsavelResponse responsavel,
        CriancaResponse crianca,
        TurmaResumoResponse turma,
        List<CriterioAtendidoResponse> criterios
) {
}
