package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.dto.CrecheResponse;
import com.filacerta.filacerta_backend.dto.CriterioAtendidoResponse;
import com.filacerta.filacerta_backend.dto.CriancaResponse;
import com.filacerta.filacerta_backend.dto.FilaItemResponse;
import com.filacerta.filacerta_backend.dto.HistoricoResponse;
import com.filacerta.filacerta_backend.dto.InscricaoResponse;
import com.filacerta.filacerta_backend.dto.ResponsavelResponse;
import com.filacerta.filacerta_backend.dto.TurmaResumoResponse;
import com.filacerta.filacerta_backend.model.Creche;
import com.filacerta.filacerta_backend.model.CriterioAtendido;
import com.filacerta.filacerta_backend.model.Crianca;
import com.filacerta.filacerta_backend.model.EventoHistorico;
import com.filacerta.filacerta_backend.model.Inscricao;
import com.filacerta.filacerta_backend.model.Responsavel;
import com.filacerta.filacerta_backend.model.Turma;
import java.util.Comparator;
import org.springframework.stereotype.Component;

@Component
public class FilaCertaMapper {

    public ResponsavelResponse toResponse(Responsavel responsavel) {
        return new ResponsavelResponse(responsavel.getId(), responsavel.getNome(), responsavel.getCpf(), responsavel.getTelefone(), responsavel.getEmail());
    }

    public CriancaResponse toResponse(Crianca crianca) {
        return new CriancaResponse(crianca.getId(), crianca.getNome(), crianca.getDataNascimento(), crianca.getCpf());
    }

    public TurmaResumoResponse toResponse(Turma turma) {
        return new TurmaResumoResponse(turma.getId(), turma.getFaixaEtaria(), turma.getCapacidade(), turma.getVagasDisponiveis());
    }

    public CriterioAtendidoResponse toResponse(CriterioAtendido criterio) {
        return new CriterioAtendidoResponse(criterio.getId(), criterio.getTipo(), criterio.getComprovado(), criterio.getDocUrl());
    }

    public InscricaoResponse toResponse(Inscricao inscricao) {
        return new InscricaoResponse(
                inscricao.getId(),
                inscricao.getPontuacao(),
                inscricao.getDataCadastro(),
                inscricao.getStatus(),
                toResponse(inscricao.getResponsavel()),
                toResponse(inscricao.getCrianca()),
                toResponse(inscricao.getTurma()),
                inscricao.getCriterios().stream().map(this::toResponse).toList()
        );
    }

    public CrecheResponse toResponse(Creche creche) {
        return new CrecheResponse(
                creche.getId(),
                creche.getNome(),
                creche.getEndereco(),
                creche.getTurmas().stream().map(this::toResponse).toList()
        );
    }

    public HistoricoResponse toResponse(EventoHistorico evento) {
        return new HistoricoResponse(evento.getId(), evento.getDataEvento(), evento.getDescricao());
    }

    public FilaItemResponse toFilaItemResponse(Inscricao inscricao, int posicao) {
        return new FilaItemResponse(
                inscricao.getId(),
                inscricao.getCrianca().getNome(),
                inscricao.getCrianca().getCpf(),
                inscricao.getResponsavel().getNome(),
                inscricao.getPontuacao(),
                inscricao.getDataCadastro(),
                inscricao.getStatus(),
                posicao
        );
    }

    public Comparator<Inscricao> comparadorFila() {
        return Comparator.naturalOrder();
    }
}
