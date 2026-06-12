package com.filacerta.filacerta_backend.controller;

import com.filacerta.filacerta_backend.dto.DocumentoPendenteResponse;
import com.filacerta.filacerta_backend.service.DocumentoService;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/documentos")
@RequiredArgsConstructor
public class DocumentoController {

    private final DocumentoService documentoService;

    @GetMapping("/pendentes")
    public ResponseEntity<List<DocumentoPendenteResponse>> listarPendentes() {
        return ResponseEntity.ok(documentoService.listarPendentes());
    }

    @PostMapping("/{id}/aprovar")
    public ResponseEntity<DocumentoPendenteResponse> aprovar(@PathVariable Long id) {
        return ResponseEntity.ok(documentoService.aprovar(id));
    }

    @PostMapping("/{id}/reprovar")
    public ResponseEntity<Void> reprovar(@PathVariable Long id) {
        documentoService.reprovar(id);
        return ResponseEntity.noContent().build();
    }
}
