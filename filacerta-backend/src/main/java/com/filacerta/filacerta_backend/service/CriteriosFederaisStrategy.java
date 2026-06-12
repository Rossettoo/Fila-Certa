package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.model.CriterioAtendido;
import com.filacerta.filacerta_backend.model.TipoCriterio;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import org.springframework.stereotype.Component;

@Component
public class CriteriosFederaisStrategy implements CriteriosPriorizacaoStrategy {

    @Override
    public int calcularPontuacao(List<CriterioAtendido> criterios) {
        Set<TipoCriterio> comprovados = EnumSet.noneOf(TipoCriterio.class);
        criterios.stream()
                .filter(criterio -> Boolean.TRUE.equals(criterio.getComprovado()))
                .map(CriterioAtendido::getTipo)
                .forEach(comprovados::add);
        return comprovados.size();
    }
}
