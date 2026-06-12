package com.filacerta.filacerta_backend.model;

import jakarta.persistence.DiscriminatorValue;
import jakarta.persistence.Entity;
import lombok.EqualsAndHashCode;

@EqualsAndHashCode(callSuper = true)
@Entity
@DiscriminatorValue("EMAIL")
public class NotificacaoEmail extends Notificacao {
}
