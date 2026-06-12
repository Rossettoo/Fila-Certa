package com.filacerta.filacerta_backend.exception;

public class TurmaNotFoundException extends RuntimeException {
    public TurmaNotFoundException(String message) {
        super(message);
    }
}
