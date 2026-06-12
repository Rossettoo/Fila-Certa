package com.filacerta.filacerta_backend.controller;

import com.filacerta.filacerta_backend.dto.FilaItemResponse;
import com.filacerta.filacerta_backend.service.FilaService;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/turmas")
@RequiredArgsConstructor
public class FilaController {

    private final FilaService filaService;

    @GetMapping("/{id}/fila")
    public ResponseEntity<List<FilaItemResponse>> listarFila(@PathVariable Long id) {
        return ResponseEntity.ok(filaService.getFilaOrdenada(id));
    }
}
