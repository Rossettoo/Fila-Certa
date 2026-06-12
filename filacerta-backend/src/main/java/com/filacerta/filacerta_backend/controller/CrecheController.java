package com.filacerta.filacerta_backend.controller;

import com.filacerta.filacerta_backend.dto.CrecheResponse;
import com.filacerta.filacerta_backend.dto.CrecheRequest;
import com.filacerta.filacerta_backend.dto.TurmaRequest;
import com.filacerta.filacerta_backend.dto.TurmaResumoResponse;
import com.filacerta.filacerta_backend.service.CrecheService;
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
@RequestMapping("/api/creches")
@RequiredArgsConstructor
public class CrecheController {

    private final CrecheService crecheService;

    @GetMapping
    public ResponseEntity<List<CrecheResponse>> listar() {
        return ResponseEntity.ok(crecheService.listar());
    }

    @PostMapping
    public ResponseEntity<CrecheResponse> criar(@Valid @RequestBody CrecheRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(crecheService.criar(request));
    }

    @PostMapping("/{id}/turmas")
    public ResponseEntity<TurmaResumoResponse> criarTurma(@PathVariable Long id, @Valid @RequestBody TurmaRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(crecheService.criarTurma(id, request));
    }
}
