package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.dto.AbrirVagaResponse;
import com.filacerta.filacerta_backend.dto.FilaItemResponse;
import com.filacerta.filacerta_backend.exception.TurmaNotFoundException;
import com.filacerta.filacerta_backend.exception.VagaIndisponibilidadeException;
import com.filacerta.filacerta_backend.model.Inscricao;
import com.filacerta.filacerta_backend.model.StatusInscricao;
import com.filacerta.filacerta_backend.model.Turma;
import com.filacerta.filacerta_backend.repository.InscricaoRepository;
import com.filacerta.filacerta_backend.repository.TurmaRepository;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class VagaService {

    private final TurmaRepository turmaRepository;
    private final InscricaoRepository inscricaoRepository;
    private final List<InscricaoObserver> observers;
    private final InscricaoService inscricaoService;
    private final FilaCertaMapper mapper;

    @Transactional
    public AbrirVagaResponse abrirVaga(Long turmaId) {
        Turma turma = turmaRepository.findById(turmaId)
                .orElseThrow(() -> new TurmaNotFoundException("Turma nao encontrada"));
        turma.setVagasDisponiveis(turma.getVagasDisponiveis() + 1);
        Turma turmaSalva = turmaRepository.save(turma);
        return new AbrirVagaResponse(turmaSalva.getId(), turmaSalva.getVagasDisponiveis(), null, "Vaga aberta");
    }

    @Transactional
    public AbrirVagaResponse alocarVaga(Long turmaId, Long inscricaoId) {
        Turma turma = turmaRepository.findById(turmaId)
                .orElseThrow(() -> new TurmaNotFoundException("Turma nao encontrada"));
        if (turma.getVagasDisponiveis() <= 0) {
            throw new VagaIndisponibilidadeException("Nao ha vaga disponivel para alocacao");
        }
        Inscricao inscricao = inscricaoRepository.findById(inscricaoId)
                .filter(candidata -> candidata.getTurma().getId().equals(turmaId))
                .filter(candidata -> candidata.getStatus() == StatusInscricao.ATIVA)
                .orElseThrow(() -> new VagaIndisponibilidadeException("Nao ha inscricao ativa para convocacao"));
        inscricao.setStatus(StatusInscricao.CONVOCADA);
        turma.setVagasDisponiveis(Math.max(0, turma.getVagasDisponiveis() - 1));
        inscricaoService.adicionarHistorico(inscricao, "Vaga aberta e responsavel notificado");
        Inscricao salva = inscricaoRepository.save(inscricao);
        Turma turmaSalva = turmaRepository.save(turma);
        inscricaoService.atualizarCache(salva);
        observers.forEach(observer -> observer.update(salva));
        FilaItemResponse convocado = mapper.toFilaItemResponse(salva, 1);
        return new AbrirVagaResponse(turmaSalva.getId(), turmaSalva.getVagasDisponiveis(), convocado, "Responsavel notificado");
    }
}
