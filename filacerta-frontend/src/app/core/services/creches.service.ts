import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';
import { Creche, CriarCrecheRequest, CriarTurmaRequest, TurmaResumo } from '../models/creche.model';

@Injectable({
  providedIn: 'root'
})
export class CrechesService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://localhost:8080/api/creches';

  listar(): Observable<Creche[]> {
    return this.http.get<Creche[]>(this.apiUrl);
  }

  criar(request: CriarCrecheRequest): Observable<Creche> {
    return this.http.post<Creche>(this.apiUrl, request);
  }

  criarTurma(crecheId: string, request: CriarTurmaRequest): Observable<TurmaResumo> {
    return this.http.post<TurmaResumo>(`${this.apiUrl}/${crecheId}/turmas`, request);
  }
}
