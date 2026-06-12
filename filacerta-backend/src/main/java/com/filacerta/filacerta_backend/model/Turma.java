package com.filacerta.filacerta_backend.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Transient;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.PriorityQueue;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
public class Turma {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String faixaEtaria;

    @Column(nullable = false)
    private Integer capacidade;

    @Column(nullable = false)
    private Integer vagasDisponiveis;

    @ManyToOne(fetch = FetchType.LAZY)
    private Creche creche;

    @Builder.Default
    @OneToMany(mappedBy = "turma")
    private List<Inscricao> inscricoes = new ArrayList<>();

    @Transient
    public PriorityQueue<Inscricao> getFila() {
        PriorityQueue<Inscricao> fila = new PriorityQueue<>(Comparator.comparing(Inscricao::getPontuacao).reversed().thenComparing(Inscricao::getDataCadastro));
        inscricoes.stream().filter(inscricao -> inscricao.getStatus() == StatusInscricao.ATIVA).forEach(fila::add);
        return fila;
    }
}
