package com.filacerta.filacerta_backend.dto;

import com.filacerta.filacerta_backend.model.StatusInscricao;
import java.time.LocalDateTime;

public record FilaItemResponse(
        Long inscricaoId,
        String nomeCrianca,
        String cpfCrianca,
        String nomeResponsavel,
        Integer pontuacao,
        LocalDateTime dataCadastro,
        StatusInscricao status,
        Integer posicao
) {
}
