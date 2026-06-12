package com.filacerta.filacerta_backend.controller;

import com.filacerta.filacerta_backend.dto.AbrirVagaResponse;
import com.filacerta.filacerta_backend.service.VagaService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/turmas")
@RequiredArgsConstructor
public class VagaController {

    private final VagaService vagaService;

    @PostMapping("/{id}/abrir-vaga")
    public ResponseEntity<AbrirVagaResponse> abrirVaga(@PathVariable Long id) {
        return ResponseEntity.ok(vagaService.abrirVaga(id));
    }

    @PostMapping("/{id}/alocar/{inscricaoId}")
    public ResponseEntity<AbrirVagaResponse> alocarVaga(@PathVariable Long id, @PathVariable Long inscricaoId) {
        return ResponseEntity.ok(vagaService.alocarVaga(id, inscricaoId));
    }
}
