package com.filacerta.filacerta_backend;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.filacerta.filacerta_backend.exception.VagaIndisponibilidadeException;
import com.filacerta.filacerta_backend.model.Crianca;
import com.filacerta.filacerta_backend.model.Inscricao;
import com.filacerta.filacerta_backend.model.Responsavel;
import com.filacerta.filacerta_backend.model.StatusInscricao;
import com.filacerta.filacerta_backend.model.Turma;
import com.filacerta.filacerta_backend.repository.InscricaoRepository;
import com.filacerta.filacerta_backend.repository.TurmaRepository;
import com.filacerta.filacerta_backend.service.FilaCertaMapper;
import com.filacerta.filacerta_backend.service.InscricaoObserver;
import com.filacerta.filacerta_backend.service.InscricaoService;
import com.filacerta.filacerta_backend.service.VagaService;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class ObserverNotificacaoTest {

    @Mock
    private TurmaRepository turmaRepository;

    @Mock
    private InscricaoRepository inscricaoRepository;

    @Mock
    private InscricaoObserver inscricaoObserver;

    @Mock
    private InscricaoService inscricaoService;

    private final FilaCertaMapper mapper = new FilaCertaMapper();

    @Test
    void naoDeveNotificarAoAbrirVagaSemAlocacao() {
        Turma turma = Turma.builder().id(1L).vagasDisponiveis(0).build();
        when(turmaRepository.findById(1L)).thenReturn(Optional.of(turma));
        when(turmaRepository.save(turma)).thenReturn(turma);
        VagaService service = new VagaService(turmaRepository, inscricaoRepository, List.of(inscricaoObserver), inscricaoService, mapper);

        service.abrirVaga(1L);

        verify(inscricaoObserver, never()).update(any());
    }

    @Test
    void deveNotificarAoAlocarVaga() {
        Turma turma = Turma.builder().id(1L).vagasDisponiveis(1).build();
        Inscricao inscricao = Inscricao.builder()
                .id(10L)
                .pontuacao(3)
                .dataCadastro(LocalDateTime.now())
                .status(StatusInscricao.ATIVA)
                .responsavel(Responsavel.builder().id(1L).nome("Ana").cpf("1").telefone("1").email("a@a.com").build())
                .crianca(Crianca.builder().id(1L).nome("Bia").cpf("2").dataNascimento(java.time.LocalDate.of(2021, 1, 1)).build())
                .turma(turma)
                .build();
        when(turmaRepository.findById(1L)).thenReturn(Optional.of(turma));
        when(inscricaoRepository.findById(10L)).thenReturn(Optional.of(inscricao));
        when(inscricaoRepository.save(inscricao)).thenReturn(inscricao);
        when(turmaRepository.save(turma)).thenReturn(turma);
        VagaService service = new VagaService(turmaRepository, inscricaoRepository, List.of(inscricaoObserver), inscricaoService, mapper);

        service.alocarVaga(1L, 10L);

        verify(inscricaoObserver).update(inscricao);
    }

    @Test
    void naoDeveNotificarSemVagaDisponivel() {
        Turma turma = Turma.builder().id(1L).vagasDisponiveis(0).build();
        when(turmaRepository.findById(1L)).thenReturn(Optional.of(turma));
        VagaService service = new VagaService(turmaRepository, inscricaoRepository, List.of(inscricaoObserver), inscricaoService, mapper);

        assertThatThrownBy(() -> service.alocarVaga(1L, 10L))
                .isInstanceOf(VagaIndisponibilidadeException.class);

        verify(inscricaoObserver, never()).update(any());
    }
}
