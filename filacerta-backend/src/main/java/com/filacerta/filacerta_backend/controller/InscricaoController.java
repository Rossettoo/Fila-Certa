package com.filacerta.filacerta_backend.controller;

import com.filacerta.filacerta_backend.dto.HistoricoResponse;
import com.filacerta.filacerta_backend.dto.InscricaoRequest;
import com.filacerta.filacerta_backend.dto.InscricaoResponse;
import com.filacerta.filacerta_backend.dto.InscricaoSimplesRequest;
import com.filacerta.filacerta_backend.service.InscricaoService;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/inscricoes")
@RequiredArgsConstructor
public class InscricaoController {

    private final InscricaoService inscricaoService;

    @PostMapping
    public ResponseEntity<InscricaoResponse> criar(@Valid @RequestBody InscricaoRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(inscricaoService.criar(request));
    }

    @PostMapping("/simples")
    public ResponseEntity<InscricaoResponse> criarSimples(@Valid @RequestBody InscricaoSimplesRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(inscricaoService.criarSimples(request));
    }

    @GetMapping("/{id}")
    public ResponseEntity<InscricaoResponse> buscar(@PathVariable Long id) {
        return ResponseEntity.ok(inscricaoService.buscar(id));
    }

    @GetMapping("/{id}/historico")
    public ResponseEntity<List<HistoricoResponse>> historico(@PathVariable Long id) {
        return ResponseEntity.ok(inscricaoService.historico(id));
    }
}
