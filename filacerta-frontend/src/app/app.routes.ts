import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: '',
    redirectTo: 'creches',
    pathMatch: 'full'
  },
  {
    path: 'documentos',
    loadComponent: () =>
      import('./features/documentos/documentos-validacao.component').then(
        component => component.DocumentosValidacaoComponent
      )
  },
  {
    path: 'creches',
    loadComponent: () =>
      import('./features/creches/creches-list.component').then(component => component.CrechesListComponent)
  },
  {
    path: 'turmas/:id/fila',
    loadComponent: () =>
      import('./features/fila/fila-turma.component').then(component => component.FilaTurmaComponent)
  },
  {
    path: 'inscricoes/:id',
    loadComponent: () =>
      import('./features/inscricoes/inscricao-detail.component').then(component => component.InscricaoDetailComponent)
  },
  {
    path: '**',
    redirectTo: 'creches'
  }
];
