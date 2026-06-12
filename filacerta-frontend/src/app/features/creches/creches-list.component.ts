import { CommonModule } from '@angular/common';
import { Component, OnInit, inject, signal } from '@angular/core';
import { RouterLink } from '@angular/router';
import { Creche } from '../../core/models/creche.model';
import { CrechesService } from '../../core/services/creches.service';

@Component({
  selector: 'app-creches-list',
  standalone: true,
  imports: [CommonModule, RouterLink],
  templateUrl: './creches-list.component.html'
})
export class CrechesListComponent implements OnInit {
  private readonly crechesService = inject(CrechesService);

  readonly creches = signal<Creche[]>([]);
  readonly carregando = signal(true);
  readonly erro = signal('');

  ngOnInit(): void {
    this.crechesService.listar().subscribe({
      next: creches => {
        this.creches.set(creches);
        this.carregando.set(false);
      },
      error: () => {
        this.erro.set('Nao foi possivel carregar a lista de creches.');
        this.carregando.set(false);
      }
    });
  }
}
