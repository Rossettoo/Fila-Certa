import { CommonModule } from '@angular/common';
import { HttpErrorResponse } from '@angular/common/http';
import { Component, OnInit, inject, signal } from '@angular/core';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { Inscricao } from '../../core/models/inscricao.model';
import { InscricoesService } from '../../core/services/inscricoes.service';

interface ApiErrorResponse {
  detalhes?: string[];
  erro?: string;
}

@Component({
  selector: 'app-inscricao-detail',
  standalone: true,
  imports: [CommonModule, RouterLink],
  templateUrl: './inscricao-detail.component.html'
})
export class InscricaoDetailComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  private readonly inscricoesService = inject(InscricoesService);

  readonly inscricao = signal<Inscricao | null>(null);
  readonly carregando = signal(true);
  readonly erro = signal('');

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id') ?? '';

    this.inscricoesService.obterPorId(id).subscribe({
      next: inscricao => {
        this.inscricao.set(inscricao);
        this.carregando.set(false);
      },
      error: (error: HttpErrorResponse) => {
        this.erro.set(this.obterMensagemErro(error));
        this.carregando.set(false);
      }
    });
  }

  private obterMensagemErro(error: HttpErrorResponse): string {
    if (error.status === 404) {
      const body = error.error as ApiErrorResponse | null;
      return body?.detalhes?.[0] ?? 'Inscricao nao encontrada.';
    }

    return 'Nao foi possivel carregar os detalhes da inscricao.';
  }
}
