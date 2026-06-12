package com.filacerta.filacerta_backend;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.when;

import com.filacerta.filacerta_backend.dto.CriterioAtendidoRequest;
import com.filacerta.filacerta_backend.dto.CriancaRequest;
import com.filacerta.filacerta_backend.dto.InscricaoRequest;
import com.filacerta.filacerta_backend.exception.InscricaoDuplicadaException;
import com.filacerta.filacerta_backend.exception.InscricaoNotFoundException;
import com.filacerta.filacerta_backend.model.StatusInscricao;
import com.filacerta.filacerta_backend.model.TipoCriterio;
import com.filacerta.filacerta_backend.repository.CriancaRepository;
import com.filacerta.filacerta_backend.repository.InscricaoRepository;
import com.filacerta.filacerta_backend.repository.ResponsavelRepository;
import com.filacerta.filacerta_backend.repository.TurmaRepository;
import com.filacerta.filacerta_backend.service.CriteriosPriorizacaoStrategy;
import com.filacerta.filacerta_backend.service.DocumentoService;
import com.filacerta.filacerta_backend.service.FilaCertaMapper;
import com.filacerta.filacerta_backend.service.InscricaoService;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class InscricaoServiceTest {

    @Mock
    private InscricaoRepository inscricaoRepository;

    @Mock
    private ResponsavelRepository responsavelRepository;

    @Mock
    private CriancaRepository criancaRepository;

    @Mock
    private TurmaRepository turmaRepository;

    @Mock
    private CriteriosPriorizacaoStrategy criteriosPriorizacaoStrategy;

    @Mock
    private DocumentoService documentoService;

    private final FilaCertaMapper mapper = new FilaCertaMapper();

    @Test
    void inscricaoDuplicadaDeveLancarExcecao() {
        InscricaoRequest request = request();
        when(inscricaoRepository.existsByCriancaCpfAndStatus("123", StatusInscricao.ATIVA)).thenReturn(true);
        InscricaoService service = new InscricaoService(inscricaoRepository, responsavelRepository, criancaRepository, turmaRepository, criteriosPriorizacaoStrategy, documentoService, mapper);

        assertThatThrownBy(() -> service.criar(request))
                .isInstanceOf(InscricaoDuplicadaException.class);
    }

    @Test
    void inscricaoInvalidaDeveLancarExcecao() {
        InscricaoRequest request = request();
        when(inscricaoRepository.existsByCriancaCpfAndStatus("123", StatusInscricao.ATIVA)).thenReturn(false);
        when(responsavelRepository.findById(1L)).thenReturn(Optional.empty());
        InscricaoService service = new InscricaoService(inscricaoRepository, responsavelRepository, criancaRepository, turmaRepository, criteriosPriorizacaoStrategy, documentoService, mapper);

        assertThatThrownBy(() -> service.criar(request))
                .isInstanceOf(InscricaoNotFoundException.class);
    }

    private InscricaoRequest request() {
        return new InscricaoRequest(
                1L,
                1L,
                new CriancaRequest("Bia", LocalDate.of(2021, 1, 1), "123"),
                List.of(new CriterioAtendidoRequest(TipoCriterio.BOLSA_FAMILIA, true, "doc"))
        );
    }
}
