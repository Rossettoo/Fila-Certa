package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.model.EventoHistorico;
import java.util.ArrayList;
import java.util.List;

public class HistoricoEventosListaEncadeada {

    private No primeiro;
    private No ultimo;

    public void adicionar(EventoHistorico evento) {
        No novo = new No(evento);
        if (primeiro == null) {
            primeiro = novo;
            ultimo = novo;
            return;
        }
        ultimo.proximo = novo;
        ultimo = novo;
    }

    public List<EventoHistorico> listar() {
        List<EventoHistorico> eventos = new ArrayList<>();
        No atual = primeiro;
        while (atual != null) {
            eventos.add(atual.evento);
            atual = atual.proximo;
        }
        return eventos;
    }

    private static class No {
        private final EventoHistorico evento;
        private No proximo;

        private No(EventoHistorico evento) {
            this.evento = evento;
        }
    }
}
