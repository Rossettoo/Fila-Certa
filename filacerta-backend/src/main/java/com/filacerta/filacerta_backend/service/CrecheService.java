package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.dto.CrecheResponse;
import com.filacerta.filacerta_backend.dto.CrecheRequest;
import com.filacerta.filacerta_backend.dto.TurmaRequest;
import com.filacerta.filacerta_backend.dto.TurmaResumoResponse;
import com.filacerta.filacerta_backend.model.Creche;
import com.filacerta.filacerta_backend.model.Turma;
import com.filacerta.filacerta_backend.repository.CrecheRepository;
import com.filacerta.filacerta_backend.repository.TurmaRepository;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class CrecheService {

    private final CrecheRepository crecheRepository;
    private final TurmaRepository turmaRepository;
    private final FilaCertaMapper mapper;

    @Transactional(readOnly = true)
    public List<CrecheResponse> listar() {
        return crecheRepository.findAll().stream().map(mapper::toResponse).toList();
    }

    @Transactional(readOnly = true)
    public CrecheResponse buscar(Long id) {
        return crecheRepository.findById(id)
                .map(mapper::toResponse)
                .orElseThrow(() -> new IllegalArgumentException("Creche nao encontrada"));
    }

    @Transactional
    public CrecheResponse criar(CrecheRequest request) {
        Creche creche = Creche.builder()
                .nome(request.nome())
                .endereco(request.endereco())
                .build();
        return mapper.toResponse(crecheRepository.save(creche));
    }

    @Transactional
    public TurmaResumoResponse criarTurma(Long crecheId, TurmaRequest request) {
        Creche creche = crecheRepository.findById(crecheId)
                .orElseThrow(() -> new IllegalArgumentException("Creche nao encontrada"));
        Turma turma = Turma.builder()
                .faixaEtaria(request.faixaEtaria())
                .capacidade(request.capacidade())
                .vagasDisponiveis(request.vagasDisponiveis())
                .creche(creche)
                .build();
        return mapper.toResponse(turmaRepository.save(turma));
    }
}
