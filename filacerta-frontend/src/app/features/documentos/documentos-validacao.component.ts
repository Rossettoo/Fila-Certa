import { CommonModule } from '@angular/common';
import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { RouterLink, RouterLinkActive } from '@angular/router';
import { DocumentoPendente } from '../../core/models/documento-pendente.model';
import { DocumentosService } from '../../core/services/documentos.service';

@Component({
  selector: 'app-documentos-validacao',
  standalone: true,
  imports: [CommonModule, RouterLink, RouterLinkActive],
  templateUrl: './documentos-validacao.component.html'
})
export class DocumentosValidacaoComponent implements OnInit {
  private readonly documentosService = inject(DocumentosService);

  readonly status = signal('Todos');
  readonly busca = signal('');
  readonly documentos = signal<DocumentoPendente[]>([]);
  readonly carregando = signal(true);
  readonly erro = signal('');
  readonly processandoId = signal<number | null>(null);

  readonly totalPendentes = computed(() => this.documentos().length);
  readonly documentosFiltrados = computed(() => {
    const termo = this.busca().trim().toLowerCase();

    if (!termo) {
      return this.documentos();
    }

    return this.documentos().filter(documento =>
      documento.nomeCrianca.toLowerCase().includes(termo) ||
      documento.nomeResponsavel.toLowerCase().includes(termo) ||
      this.formatarTipo(documento.tipo).toLowerCase().includes(termo)
    );
  });

  ngOnInit(): void {
    this.carregarDocumentos();
  }

  atualizarBusca(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.busca.set(input.value);
  }

  aprovar(documento: DocumentoPendente): void {
    this.processandoId.set(documento.id);
    this.documentosService.aprovar(documento.id).subscribe({
      next: () => this.removerDocumentoProcessado(documento.id),
      error: () => this.finalizarComErro('Nao foi possivel aprovar o documento.')
    });
  }

  reprovar(documento: DocumentoPendente): void {
    this.processandoId.set(documento.id);
    this.documentosService.reprovar(documento.id).subscribe({
      next: () => this.removerDocumentoProcessado(documento.id),
      error: () => this.finalizarComErro('Nao foi possivel reprovar o documento.')
    });
  }

  formatarTipo(tipo: string): string {
    return tipo
      .toLowerCase()
      .split('_')
      .map(parte => parte.charAt(0).toUpperCase() + parte.slice(1))
      .join(' ');
  }

  private carregarDocumentos(): void {
    this.documentosService.listarPendentes().subscribe({
      next: documentos => {
        this.documentos.set(documentos);
        this.erro.set('');
        this.carregando.set(false);
      },
      error: () => {
        this.erro.set('Nao foi possivel carregar os documentos pendentes.');
        this.carregando.set(false);
      }
    });
  }

  private removerDocumentoProcessado(id: number): void {
    this.documentos.update(documentos => documentos.filter(documento => documento.id !== id));
    this.erro.set('');
    this.processandoId.set(null);
  }

  private finalizarComErro(mensagem: string): void {
    this.erro.set(mensagem);
    this.processandoId.set(null);
  }
}
