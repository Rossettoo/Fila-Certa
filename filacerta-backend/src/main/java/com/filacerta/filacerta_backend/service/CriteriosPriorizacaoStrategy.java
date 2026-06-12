package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.model.CriterioAtendido;
import java.util.List;

public interface CriteriosPriorizacaoStrategy {
    int calcularPontuacao(List<CriterioAtendido> criterios);
}
