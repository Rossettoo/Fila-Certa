package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.dto.CriterioAtendidoRequest;
import com.filacerta.filacerta_backend.dto.HistoricoResponse;
import com.filacerta.filacerta_backend.dto.InscricaoRequest;
import com.filacerta.filacerta_backend.dto.InscricaoResponse;
import com.filacerta.filacerta_backend.dto.InscricaoSimplesRequest;
import com.filacerta.filacerta_backend.exception.InscricaoDuplicadaException;
import com.filacerta.filacerta_backend.exception.InscricaoNotFoundException;
import com.filacerta.filacerta_backend.exception.TurmaNotFoundException;
import com.filacerta.filacerta_backend.model.CriterioAtendido;
import com.filacerta.filacerta_backend.model.Crianca;
import com.filacerta.filacerta_backend.model.EventoHistorico;
import com.filacerta.filacerta_backend.model.Inscricao;
import com.filacerta.filacerta_backend.model.Responsavel;
import com.filacerta.filacerta_backend.model.StatusInscricao;
import com.filacerta.filacerta_backend.model.Turma;
import com.filacerta.filacerta_backend.repository.CriancaRepository;
import com.filacerta.filacerta_backend.repository.InscricaoRepository;
import com.filacerta.filacerta_backend.repository.ResponsavelRepository;
import com.filacerta.filacerta_backend.repository.TurmaRepository;
import jakarta.annotation.PostConstruct;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class InscricaoService {

    private final InscricaoRepository inscricaoRepository;
    private final ResponsavelRepository responsavelRepository;
    private final CriancaRepository criancaRepository;
    private final TurmaRepository turmaRepository;
    private final CriteriosPriorizacaoStrategy criteriosPriorizacaoStrategy;
    private final DocumentoService documentoService;
    private final FilaCertaMapper mapper;
    private final Map<Long, Inscricao> inscricoesPorId = new HashMap<>();

    @PostConstruct
    void carregarCache() {
        inscricaoRepository.findAll().forEach(inscricao -> inscricoesPorId.put(inscricao.getId(), inscricao));
    }

    @Transactional
    public InscricaoResponse criar(InscricaoRequest request) {
        validarDuplicata(request.crianca().cpf());
        Responsavel responsavel = responsavelRepository.findById(request.responsavelId())
                .orElseThrow(() -> new InscricaoNotFoundException("Responsavel nao encontrado"));
        Turma turma = turmaRepository.findById(request.turmaId())
                .orElseThrow(() -> new TurmaNotFoundException("Turma nao encontrada"));
        Crianca crianca = criancaRepository.findByCpf(request.crianca().cpf())
                .orElseGet(() -> Crianca.builder()
                        .nome(request.crianca().nome())
                        .cpf(request.crianca().cpf())
                        .dataNascimento(request.crianca().dataNascimento())
                        .build());
        Inscricao inscricao = Inscricao.builder()
                .responsavel(responsavel)
                .turma(turma)
                .crianca(crianca)
                .dataCadastro(LocalDateTime.now())
                .status(StatusInscricao.ATIVA)
                .pontuacao(0)
                .build();
        List<CriterioAtendido> criterios = request.criterios().stream()
                .map(criterioRequest -> criarCriterio(criterioRequest, inscricao))
                .toList();
        inscricao.getCriterios().addAll(criterios);
        inscricao.setPontuacao(calcularPontuacao(criterios));
        adicionarHistorico(inscricao, "Inscricao criada");
        Inscricao salva = inscricaoRepository.save(inscricao);
        documentoService.criarDocumentosDaInscricao(salva);
        inscricoesPorId.put(salva.getId(), salva);
        return mapper.toResponse(salva);
    }

    @Transactional
    public InscricaoResponse criarSimples(InscricaoSimplesRequest request) {
        Responsavel responsavel = responsavelRepository.findByCpf(request.responsavel().cpf())
                .orElseGet(() -> responsavelRepository.save(Responsavel.builder()
                        .nome(request.responsavel().nome())
                        .cpf(request.responsavel().cpf())
                        .telefone(request.responsavel().telefone())
                        .email(request.responsavel().email())
                        .build()));
        return criar(new InscricaoRequest(responsavel.getId(), request.turmaId(), request.crianca(), request.criterios()));
    }

    @Transactional(readOnly = true)
    public InscricaoResponse buscar(Long id) {
        return mapper.toResponse(buscarEntidade(id));
    }

    @Transactional(readOnly = true)
    public List<HistoricoResponse> historico(Long id) {
        Inscricao inscricao = inscricaoRepository.findByIdWithHistorico(id)
                .orElseThrow(() -> new InscricaoNotFoundException("Inscricao nao encontrada"));
        HistoricoEventosListaEncadeada lista = new HistoricoEventosListaEncadeada();
        inscricao.getHistorico().forEach(lista::adicionar);
        return lista.listar().stream().map(mapper::toResponse).toList();
    }

    @Transactional
    public InscricaoResponse cancelar(Long id) {
        Inscricao inscricao = buscarEntidade(id);
        inscricao.setStatus(StatusInscricao.CANCELADA);
        adicionarHistorico(inscricao, "Inscricao cancelada");
        Inscricao salva = inscricaoRepository.save(inscricao);
        atualizarCache(salva);
        return mapper.toResponse(salva);
    }

    public int calcularPontuacao(List<CriterioAtendido> criterios) {
        return criteriosPriorizacaoStrategy.calcularPontuacao(criterios);
    }

    public void validarDuplicata(String cpfCrianca) {
        if (inscricaoRepository.existsByCriancaCpfAndStatus(cpfCrianca, StatusInscricao.ATIVA)) {
            throw new InscricaoDuplicadaException("Crianca ja possui inscricao ativa");
        }
    }

    Inscricao buscarEntidade(Long id) {
        return inscricaoRepository.findByIdWithDetalhes(id).map(inscricao -> {
                    inscricoesPorId.put(id, inscricao);
                    return inscricao;
                }).orElseThrow(() -> new InscricaoNotFoundException("Inscricao nao encontrada"));
    }

    void atualizarCache(Inscricao inscricao) {
        inscricoesPorId.put(inscricao.getId(), inscricao);
    }

    void adicionarHistorico(Inscricao inscricao, String descricao) {
        EventoHistorico evento = EventoHistorico.builder()
                .dataEvento(LocalDateTime.now())
                .descricao(descricao)
                .inscricao(inscricao)
                .build();
        inscricao.getHistorico().add(evento);
    }

    private CriterioAtendido criarCriterio(CriterioAtendidoRequest request, Inscricao inscricao) {
        return CriterioAtendido.builder()
                .tipo(request.tipo())
                .comprovado(request.comprovado())
                .docUrl(request.docUrl())
                .inscricao(inscricao)
                .build();
    }
}
