package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.model.Inscricao;
import com.filacerta.filacerta_backend.model.NotificacaoApp;
import com.filacerta.filacerta_backend.model.NotificacaoEmail;
import com.filacerta.filacerta_backend.repository.NotificacaoRepository;
import java.time.LocalDateTime;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class NotificacaoService implements InscricaoObserver {

    private final NotificacaoRepository notificacaoRepository;

    @Override
    public void update(Inscricao inscricao) {
        notificacaoRepository.save(criarNotificacaoApp(inscricao));
        notificacaoRepository.save(criarNotificacaoEmail(inscricao));
    }

    private NotificacaoApp criarNotificacaoApp(Inscricao inscricao) {
        NotificacaoApp notificacao = new NotificacaoApp();
        notificacao.setDataEnvio(LocalDateTime.now());
        notificacao.setMensagem("Vaga disponivel para a inscricao " + inscricao.getId());
        notificacao.setResponsavel(inscricao.getResponsavel());
        notificacao.setInscricao(inscricao);
        return notificacao;
    }

    private NotificacaoEmail criarNotificacaoEmail(Inscricao inscricao) {
        NotificacaoEmail notificacao = new NotificacaoEmail();
        notificacao.setDataEnvio(LocalDateTime.now());
        notificacao.setMensagem("Vaga disponivel para a inscricao " + inscricao.getId());
        notificacao.setResponsavel(inscricao.getResponsavel());
        notificacao.setInscricao(inscricao);
        return notificacao;
    }
}
