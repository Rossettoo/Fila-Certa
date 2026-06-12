package com.filacerta.filacerta_backend.exception;

import com.filacerta.filacerta_backend.dto.ErroResponse;
import java.time.LocalDateTime;
import java.util.List;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;

@ControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler({InscricaoNotFoundException.class, TurmaNotFoundException.class})
    public ResponseEntity<ErroResponse> recursoNaoEncontrado(RuntimeException exception) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(criarErro(HttpStatus.NOT_FOUND, exception.getMessage()));
    }

    @ExceptionHandler({InscricaoDuplicadaException.class, VagaIndisponibilidadeException.class})
    public ResponseEntity<ErroResponse> regraNegocio(RuntimeException exception) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(criarErro(HttpStatus.BAD_REQUEST, exception.getMessage()));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<ErroResponse> argumentoInvalido(IllegalArgumentException exception) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(criarErro(HttpStatus.BAD_REQUEST, exception.getMessage()));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErroResponse> validacao(MethodArgumentNotValidException exception) {
        List<String> detalhes = exception.getBindingResult().getFieldErrors().stream()
                .map(erro -> erro.getField() + ": " + erro.getDefaultMessage())
                .toList();
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErroResponse(LocalDateTime.now(), HttpStatus.BAD_REQUEST.value(), HttpStatus.BAD_REQUEST.getReasonPhrase(), detalhes));
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<ErroResponse> integridadeBanco(DataIntegrityViolationException exception) {
        String mensagem = exception.getMostSpecificCause().getMessage();
        String detalhe = mensagem != null && mensagem.contains("duplicate key")
                ? "Registro duplicado no banco. Verifique CPF, codigo interno ou cadastros importados manualmente."
                : "Nao foi possivel salvar porque algum dado obrigatorio ou relacionamento esta inconsistente.";
        return ResponseEntity.status(HttpStatus.CONFLICT).body(criarErro(HttpStatus.CONFLICT, detalhe));
    }

    private ErroResponse criarErro(HttpStatus status, String detalhe) {
        return new ErroResponse(LocalDateTime.now(), status.value(), status.getReasonPhrase(), List.of(detalhe));
    }
}
