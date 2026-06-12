import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';
import { DocumentoPendente } from '../models/documento-pendente.model';

@Injectable({
  providedIn: 'root'
})
export class DocumentosService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://localhost:8080/api/documentos';

  listarPendentes(): Observable<DocumentoPendente[]> {
    return this.http.get<DocumentoPendente[]>(`${this.apiUrl}/pendentes`);
  }

  aprovar(id: number): Observable<DocumentoPendente> {
    return this.http.post<DocumentoPendente>(`${this.apiUrl}/${id}/aprovar`, {});
  }

  reprovar(id: number): Observable<void> {
    return this.http.post<void>(`${this.apiUrl}/${id}/reprovar`, {});
  }
}
