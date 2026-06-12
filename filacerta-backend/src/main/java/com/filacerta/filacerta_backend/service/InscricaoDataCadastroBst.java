package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.model.Inscricao;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import org.springframework.stereotype.Component;

@Component
public class InscricaoDataCadastroBst {

    private No raiz;

    public void indexar(List<Inscricao> inscricoes) {
        raiz = null;
        inscricoes.forEach(this::inserir);
    }

    public List<Inscricao> buscarEntre(LocalDateTime inicio, LocalDateTime fim) {
        List<Inscricao> resultado = new ArrayList<>();
        buscarEntre(raiz, inicio, fim, resultado);
        return resultado;
    }

    private void inserir(Inscricao inscricao) {
        raiz = inserir(raiz, inscricao);
    }

    private No inserir(No no, Inscricao inscricao) {
        if (no == null) {
            return new No(inscricao);
        }
        if (inscricao.getDataCadastro().isBefore(no.inscricao.getDataCadastro())) {
            no.esquerda = inserir(no.esquerda, inscricao);
        } else {
            no.direita = inserir(no.direita, inscricao);
        }
        return no;
    }

    private void buscarEntre(No no, LocalDateTime inicio, LocalDateTime fim, List<Inscricao> resultado) {
        if (no == null) {
            return;
        }
        if (!no.inscricao.getDataCadastro().isBefore(inicio)) {
            buscarEntre(no.esquerda, inicio, fim, resultado);
        }
        if (!no.inscricao.getDataCadastro().isBefore(inicio) && !no.inscricao.getDataCadastro().isAfter(fim)) {
            resultado.add(no.inscricao);
        }
        if (!no.inscricao.getDataCadastro().isAfter(fim)) {
            buscarEntre(no.direita, inicio, fim, resultado);
        }
    }

    private static class No {
        private final Inscricao inscricao;
        private No esquerda;
        private No direita;

        private No(Inscricao inscricao) {
            this.inscricao = inscricao;
        }
    }
}
