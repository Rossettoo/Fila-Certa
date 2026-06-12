package com.filacerta.filacerta_backend.service;

import com.filacerta.filacerta_backend.dto.ResponsavelRequest;
import com.filacerta.filacerta_backend.dto.ResponsavelResponse;
import com.filacerta.filacerta_backend.model.Responsavel;
import com.filacerta.filacerta_backend.repository.ResponsavelRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class ResponsavelService {

    private final ResponsavelRepository responsavelRepository;
    private final FilaCertaMapper mapper;

    @Transactional
    public ResponsavelResponse cadastrar(ResponsavelRequest request) {
        if (responsavelRepository.existsByCpf(request.cpf())) {
            throw new IllegalArgumentException("Responsavel ja cadastrado para o CPF informado");
        }
        Responsavel responsavel = Responsavel.builder()
                .nome(request.nome())
                .cpf(request.cpf())
                .telefone(request.telefone())
                .email(request.email())
                .build();
        return mapper.toResponse(responsavelRepository.save(responsavel));
    }

    @Transactional(readOnly = true)
    public ResponsavelResponse buscar(Long id) {
        return responsavelRepository.findById(id)
                .map(mapper::toResponse)
                .orElseThrow(() -> new IllegalArgumentException("Responsavel nao encontrado"));
    }
}
