package com.filacerta.filacerta_backend;

import static org.assertj.core.api.Assertions.assertThat;

import com.filacerta.filacerta_backend.model.Inscricao;
import com.filacerta.filacerta_backend.model.StatusInscricao;
import com.filacerta.filacerta_backend.model.Turma;
import com.filacerta.filacerta_backend.service.FilaCertaMapper;
import java.time.LocalDateTime;
import java.util.List;
import org.junit.jupiter.api.Test;

class FilaEsperaOrdenacaoTest {

    private final FilaCertaMapper mapper = new FilaCertaMapper();

    @Test
    void deveOrdenarPorPontuacaoDecrescenteEDataCadastroAscendente() {
        Inscricao antigaComTresPontos = inscricao(1L, 3, LocalDateTime.of(2026, 1, 1, 10, 0));
        Inscricao recenteComTresPontos = inscricao(2L, 3, LocalDateTime.of(2026, 1, 2, 10, 0));
        Inscricao quatroPontos = inscricao(3L, 4, LocalDateTime.of(2026, 1, 3, 10, 0));
        Turma turma = Turma.builder()
                .inscricoes(List.of(antigaComTresPontos, recenteComTresPontos, quatroPontos))
                .build();

        List<Long> idsOrdenados = turma.getFila().stream()
                .sorted(mapper.comparadorFila())
                .map(Inscricao::getId)
                .toList();

        assertThat(idsOrdenados).containsExactly(3L, 1L, 2L);
    }

    private Inscricao inscricao(Long id, int pontuacao, LocalDateTime dataCadastro) {
        return Inscricao.builder()
                .id(id)
                .pontuacao(pontuacao)
                .dataCadastro(dataCadastro)
                .status(StatusInscricao.ATIVA)
                .build();
    }
}
