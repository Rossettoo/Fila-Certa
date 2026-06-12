package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.dto.DocumentoPendenteResponse;
import com.filacerta.filacerta_backend.exception.InscricaoNotFoundException;
import com.filacerta.filacerta_backend.model.CriterioAtendido;
import com.filacerta.filacerta_backend.model.Documento;
import com.filacerta.filacerta_backend.model.Inscricao;
import com.filacerta.filacerta_backend.model.StatusDocumento;
import com.filacerta.filacerta_backend.repository.CriterioAtendidoRepository;
import com.filacerta.filacerta_backend.repository.DocumentoRepository;
import java.time.LocalDateTime;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class DocumentoService {

    private final DocumentoRepository documentoRepository;
    private final CriterioAtendidoRepository criterioAtendidoRepository;

    @Transactional
    public List<DocumentoPendenteResponse> listarPendentes() {
        sincronizarDocumentosLegados();
        return documentoRepository.findByStatusOrderByDataEnvioDesc(StatusDocumento.PENDENTE)
                .stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional
    public DocumentoPendenteResponse aprovar(Long id) {
        Documento documento = buscarDocumento(id);
        CriterioAtendido criterio = documento.getCriterio();
        criterio.setComprovado(true);
        documento.setStatus(StatusDocumento.APROVADO);
        return toResponse(documentoRepository.save(documento));
    }

    @Transactional
    public void reprovar(Long id) {
        Documento documento = buscarDocumento(id);
        CriterioAtendido criterio = documento.getCriterio();
        criterio.setComprovado(false);
        documento.setStatus(StatusDocumento.REPROVADO);
        documentoRepository.save(documento);
    }

    @Transactional
    public void criarDocumentosDaInscricao(Inscricao inscricao) {
        inscricao.getCriterios().stream()
                .filter(criterio -> criterio.getDocUrl() != null && !criterio.getDocUrl().isBlank())
                .map(criterio -> criarDocumento(inscricao, criterio))
                .forEach(documentoRepository::save);
    }

    private Documento buscarDocumento(Long id) {
        return documentoRepository.findById(id)
                .orElseThrow(() -> new InscricaoNotFoundException("Documento nao encontrado"));
    }

    private void sincronizarDocumentosLegados() {
        criterioAtendidoRepository.findByDocUrlIsNotNull().stream()
                .filter(criterio -> !documentoRepository.existsByCriterioId(criterio.getId()))
                .map(criterio -> criarDocumento(criterio.getInscricao(), criterio))
                .forEach(documentoRepository::save);
    }

    private Documento criarDocumento(Inscricao inscricao, CriterioAtendido criterio) {
        return Documento.builder()
                .inscricao(inscricao)
                .criterio(criterio)
                .tipo(criterio.getTipo())
                .docUrl(criterio.getDocUrl())
                .status(Boolean.TRUE.equals(criterio.getComprovado()) ? StatusDocumento.APROVADO : StatusDocumento.PENDENTE)
                .dataEnvio(LocalDateTime.now())
                .build();
    }

    private DocumentoPendenteResponse toResponse(Documento documento) {
        return new DocumentoPendenteResponse(
                documento.getId(),
                documento.getInscricao().getId(),
                documento.getCriterio().getId(),
                documento.getTipo(),
                documento.getDocUrl(),
                documento.getInscricao().getResponsavel().getNome(),
                documento.getInscricao().getCrianca().getNome(),
                documento.getDataEnvio()
        );
    }
}
