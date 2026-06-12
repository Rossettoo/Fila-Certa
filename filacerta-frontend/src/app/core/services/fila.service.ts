import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';
import { FilaItem } from '../models/fila-item.model';
import { VagaAlocada } from '../models/vaga.model';

@Injectable({
  providedIn: 'root'
})
export class FilaService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://localhost:8080/api/turmas';

  obterFila(turmaId: string): Observable<FilaItem[]> {
    return this.http.get<FilaItem[]>(`${this.apiUrl}/${turmaId}/fila`);
  }

  abrirVaga(turmaId: string): Observable<VagaAlocada> {
    return this.http.post<VagaAlocada>(`${this.apiUrl}/${turmaId}/abrir-vaga`, {});
  }

  alocarVaga(turmaId: string, inscricaoId: number): Observable<VagaAlocada> {
    return this.http.post<VagaAlocada>(`${this.apiUrl}/${turmaId}/alocar/${inscricaoId}`, {});
  }
}
