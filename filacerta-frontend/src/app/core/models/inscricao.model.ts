export interface Inscricao {
  id: string;
  status: string;
  pontuacao: number;
  criterios: CriterioAtendido[];
}

export interface CriterioAtendido {
  tipo: string;
  comprovado: boolean;
}

export interface CriarInscricaoSimplesRequest {
  turmaId: number;
  crianca: {
    nome: string;
    cpf: string;
    dataNascimento: string;
  };
  responsavel: {
    nome: string;
    cpf: string;
    telefone: string;
    email: string;
  };
  criterios: Array<{
    tipo: string;
    comprovado: boolean;
    docUrl: string;
  }>;
}
