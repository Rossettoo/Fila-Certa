export interface Creche {
  id: string;
  nome: string;
  endereco: string;
  turmas?: TurmaResumo[];
}

export interface TurmaResumo {
  id: number;
  faixaEtaria: string;
  capacidade: number;
  vagasDisponiveis: number;
}

export interface CriarCrecheRequest {
  nome: string;
  endereco: string;
}

export interface CriarTurmaRequest {
  faixaEtaria: string;
  capacidade: number;
  vagasDisponiveis: number;
}
