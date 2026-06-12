package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.dto.FilaItemResponse;
import com.filacerta.filacerta_backend.exception.TurmaNotFoundException;
import com.filacerta.filacerta_backend.model.Inscricao;
import com.filacerta.filacerta_backend.model.StatusInscricao;
import com.filacerta.filacerta_backend.model.Turma;
import com.filacerta.filacerta_backend.repository.InscricaoRepository;
import com.filacerta.filacerta_backend.repository.TurmaRepository;
import java.util.ArrayList;
import java.util.List;
import java.util.PriorityQueue;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class FilaService {

    private final TurmaRepository turmaRepository;
    private final InscricaoRepository inscricaoRepository;
    private final FilaCertaMapper mapper;

    @Transactional(readOnly = true)
    public List<FilaItemResponse> getFilaOrdenada(Long turmaId) {
        Turma turma = turmaRepository.findById(turmaId)
                .orElseThrow(() -> new TurmaNotFoundException("Turma nao encontrada"));
        turma.setInscricoes(inscricaoRepository.findByTurmaIdAndStatusOrderByPontuacaoDescDataCadastroAsc(turmaId, StatusInscricao.ATIVA));
        PriorityQueue<Inscricao> fila = turma.getFila();
        List<Inscricao> ordenadas = fila.stream().sorted(mapper.comparadorFila()).toList();
        List<FilaItemResponse> response = new ArrayList<>();
        for (int i = 0; i < ordenadas.size(); i++) {
            response.add(mapper.toFilaItemResponse(ordenadas.get(i), i + 1));
        }
        return response;
    }
}
