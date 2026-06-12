import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';
import { CriarInscricaoSimplesRequest, Inscricao } from '../models/inscricao.model';

@Injectable({
  providedIn: 'root'
})
export class InscricoesService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://localhost:8080/api/inscricoes';

  obterPorId(inscricaoId: string): Observable<Inscricao> {
    return this.http.get<Inscricao>(`${this.apiUrl}/${inscricaoId}`);
  }

  criarSimples(request: CriarInscricaoSimplesRequest): Observable<Inscricao> {
    return this.http.post<Inscricao>(`${this.apiUrl}/simples`, request);
  }
}
