package com.filacerta.filacerta_backend.controller;

import com.filacerta.filacerta_backend.dto.ResponsavelRequest;
import com.filacerta.filacerta_backend.dto.ResponsavelResponse;
import com.filacerta.filacerta_backend.service.ResponsavelService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/responsaveis")
@RequiredArgsConstructor
public class ResponsavelController {

    private final ResponsavelService responsavelService;

    @PostMapping
    public ResponseEntity<ResponsavelResponse> cadastrar(@Valid @RequestBody ResponsavelRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(responsavelService.cadastrar(request));
    }
}
