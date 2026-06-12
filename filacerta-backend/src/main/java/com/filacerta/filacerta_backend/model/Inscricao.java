package com.filacerta.filacerta_backend.model;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
public class Inscricao implements Comparable<Inscricao> {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Integer pontuacao;

    @Column(nullable = false)
    private LocalDateTime dataCadastro;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private StatusInscricao status;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private Responsavel responsavel;

    @ManyToOne(fetch = FetchType.LAZY, cascade = CascadeType.PERSIST, optional = false)
    private Crianca crianca;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private Turma turma;

    @Builder.Default
    @OneToMany(mappedBy = "inscricao", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<CriterioAtendido> criterios = new ArrayList<>();

    @Builder.Default
    @OrderBy("dataEvento ASC")
    @OneToMany(mappedBy = "inscricao", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<EventoHistorico> historico = new ArrayList<>();

    public int calcularPontuacao() {
        return criterios.stream()
                .filter(criterio -> Boolean.TRUE.equals(criterio.getComprovado()))
                .map(CriterioAtendido::getTipo)
                .distinct()
                .toList()
                .size();
    }

    @Override
    public int compareTo(Inscricao outra) {
        int comparacaoPontuacao = outra.getPontuacao().compareTo(pontuacao);
        if (comparacaoPontuacao != 0) {
            return comparacaoPontuacao;
        }
        return dataCadastro.compareTo(outra.getDataCadastro());
    }
}
