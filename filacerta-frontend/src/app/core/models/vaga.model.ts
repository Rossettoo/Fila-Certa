import { FilaItem } from './fila-item.model';

export interface VagaAlocada {
  turmaId: number;
  vagasDisponiveis: number;
  convocado: FilaItem | null;
  mensagem: string;
}
