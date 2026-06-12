package com.filacerta.filacerta_backend;

import static org.assertj.core.api.Assertions.assertThat;

import com.filacerta.filacerta_backend.model.CriterioAtendido;
import com.filacerta.filacerta_backend.model.TipoCriterio;
import com.filacerta.filacerta_backend.service.CriteriosFederaisStrategy;
import java.util.Arrays;
import java.util.List;
import org.junit.jupiter.api.Test;

class CriteriosPriorizacaoStrategyTest {

    private final CriteriosFederaisStrategy strategy = new CriteriosFederaisStrategy();

    @Test
    void deveCalcularZeroQuandoNenhumCriterioComprovado() {
        List<CriterioAtendido> criterios = List.of(criterio(TipoCriterio.BOLSA_FAMILIA, false));

        int pontuacao = strategy.calcularPontuacao(criterios);

        assertThat(pontuacao).isZero();
    }

    @Test
    void deveCalcularPontuacaoParcial() {
        List<CriterioAtendido> criterios = List.of(
                criterio(TipoCriterio.BOLSA_FAMILIA, true),
                criterio(TipoCriterio.FAMILIA_MONOPARENTAL, false),
                criterio(TipoCriterio.CRIANCA_COM_DEFICIENCIA, true)
        );

        int pontuacao = strategy.calcularPontuacao(criterios);

        assertThat(pontuacao).isEqualTo(2);
    }

    @Test
    void deveCalcularTodosOsCriterios() {
        List<CriterioAtendido> criterios = Arrays.stream(TipoCriterio.values())
                .map(tipo -> criterio(tipo, true))
                .toList();

        int pontuacao = strategy.calcularPontuacao(criterios);

        assertThat(pontuacao).isEqualTo(7);
    }

    private CriterioAtendido criterio(TipoCriterio tipo, boolean comprovado) {
        return CriterioAtendido.builder().tipo(tipo).comprovado(comprovado).build();
    }
}
