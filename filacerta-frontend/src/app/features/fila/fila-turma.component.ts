import { CommonModule } from '@angular/common';
import { HttpErrorResponse } from '@angular/common/http';
import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { Creche } from '../../core/models/creche.model';
import { FilaItem } from '../../core/models/fila-item.model';
import { VagaAlocada } from '../../core/models/vaga.model';
import { CrechesService } from '../../core/services/creches.service';
import { FilaService } from '../../core/services/fila.service';
import { InscricoesService } from '../../core/services/inscricoes.service';

@Component({
  selector: 'app-fila-turma',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  templateUrl: './fila-turma.component.html'
})
export class FilaTurmaComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);
  private readonly crechesService = inject(CrechesService);
  private readonly filaService = inject(FilaService);
  private readonly inscricoesService = inject(InscricoesService);

  readonly turmaId = signal('');
  readonly crecheId = signal('');
  readonly creches = signal<Creche[]>([]);
  readonly carregandoCreches = signal(true);
  readonly fila = signal<FilaItem[]>([]);
  readonly carregando = signal(true);
  readonly abrindoVaga = signal(false);
  readonly erro = signal('');
  readonly sucesso = signal('');
  readonly vagaAlocada = signal<VagaAlocada | null>(null);
  readonly candidatoSelecionado = signal<FilaItem | null>(null);
  readonly salvandoCreche = signal(false);
  readonly salvandoTurma = signal(false);
  readonly salvandoInscricao = signal(false);
  readonly mostrarFormularioCreche = signal(false);
  readonly mostrarFormularioTurma = signal(false);
  readonly mostrarFormularioInscricao = signal(false);
  readonly criteriosDisponiveis = [
    { tipo: 'BOLSA_FAMILIA', label: 'Bolsa Familia' },
    { tipo: 'FAMILIA_MONOPARENTAL', label: 'Familia monoparental' },
    { tipo: 'CRIANCA_COM_DEFICIENCIA', label: 'Crianca com deficiencia' },
    { tipo: 'MAE_MEDIDA_PROTETIVA', label: 'Mae em medida protetiva' },
    { tipo: 'CRIANCA_MEDIDA_PROTECAO', label: 'Crianca em medida de protecao' },
    { tipo: 'FILHO_ADOLESCENTE_MSE', label: 'Filho de adolescente em MSE' },
    { tipo: 'FILHO_MAE_SOB_CUSTODIA', label: 'Filho de mae sob custodia' }
  ];
  novaCreche = {
    nome: '',
    endereco: ''
  };
  novaTurma = {
    faixaEtaria: '',
    capacidade: 1,
    vagasDisponiveis: 0
  };
  novaInscricao = {
    criancaNome: '',
    criancaCpf: '',
    dataNascimento: '',
    responsavelNome: '',
    responsavelCpf: '',
    responsavelTelefone: '',
    responsavelEmail: '',
    criterios: this.criteriosDisponiveis.map(criterio => ({
      tipo: criterio.tipo,
      label: criterio.label,
      comprovado: false
    }))
  };

  readonly filaOrdenada = computed(() =>
    [...this.fila()].sort((a, b) => a.posicao - b.posicao || b.pontuacao - a.pontuacao)
  );
  readonly totalInscricoes = computed(() => this.fila().length);
  readonly crecheSelecionada = computed(() => this.creches().find(creche => String(creche.id) === this.crecheId()));
  readonly turmasDisponiveis = computed(() => this.crecheSelecionada()?.turmas ?? []);
  readonly turmaSelecionada = computed(() => {
    const id = Number(this.turmaId());
    return this.creches().flatMap(creche => creche.turmas ?? []).find(turma => turma.id === id);
  });
  readonly vagasDisponiveis = computed(() => this.turmaSelecionada()?.vagasDisponiveis);

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id') ?? '';
    this.turmaId.set(id);
    this.carregarCreches();
    this.carregarFila();
  }

  selecionarCandidato(candidato: FilaItem): void {
    this.candidatoSelecionado.set(candidato);
  }

  alterarCreche(event: Event): void {
    const select = event.target as HTMLSelectElement;
    this.crecheId.set(select.value);
    const primeiraTurma = this.turmasDisponiveis()[0];

    if (primeiraTurma) {
      this.alterarTurmaPorId(String(primeiraTurma.id));
    } else {
      this.fila.set([]);
      this.erro.set('');
    }
  }

  alterarTurma(event: Event): void {
    const select = event.target as HTMLSelectElement;
    this.alterarTurmaPorId(select.value);
  }

  fecharModal(): void {
    if (!this.abrindoVaga()) {
      this.candidatoSelecionado.set(null);
    }
  }

  abrirVaga(): void {
    this.abrindoVaga.set(true);
    this.erro.set('');
    this.sucesso.set('');
    this.vagaAlocada.set(null);

    this.filaService.abrirVaga(this.turmaId()).subscribe({
      next: vaga => {
        this.vagaAlocada.set(vaga);
        this.sucesso.set(vaga.mensagem);
        this.atualizarVagasDisponiveis(vaga.vagasDisponiveis);
        this.abrindoVaga.set(false);
        this.candidatoSelecionado.set(null);
        this.carregarFila(false);
      },
      error: error => {
        this.erro.set(this.mensagemErro('Nao foi possivel abrir a vaga', error));
        this.abrindoVaga.set(false);
        this.candidatoSelecionado.set(null);
      }
    });
  }

  alocarCandidato(): void {
    const candidato = this.candidatoSelecionado();

    if (!candidato?.inscricaoId) {
      return;
    }

    this.abrindoVaga.set(true);
    this.erro.set('');
    this.sucesso.set('');
    this.vagaAlocada.set(null);

    this.filaService.alocarVaga(this.turmaId(), candidato.inscricaoId).subscribe({
      next: vaga => {
        this.vagaAlocada.set(vaga);
        this.sucesso.set(vaga.mensagem);
        this.atualizarVagasDisponiveis(vaga.vagasDisponiveis);
        this.abrindoVaga.set(false);
        this.candidatoSelecionado.set(null);
        this.carregarFila(false);
      },
      error: error => {
        this.erro.set(this.mensagemErro('Nao foi possivel alocar este candidato', error));
        this.abrindoVaga.set(false);
        this.candidatoSelecionado.set(null);
      }
    });
  }

  criarCreche(): void {
    if (!this.novaCreche.nome.trim() || !this.novaCreche.endereco.trim()) {
      this.erro.set('Informe nome e endereco da creche.');
      return;
    }

    this.salvandoCreche.set(true);
    this.erro.set('');
    this.sucesso.set('');

    this.crechesService.criar({
      nome: this.novaCreche.nome.trim(),
      endereco: this.novaCreche.endereco.trim()
    }).subscribe({
      next: creche => {
        this.creches.update(creches => [...creches, creche]);
        this.crecheId.set(String(creche.id));
        this.novaCreche = { nome: '', endereco: '' };
        this.mostrarFormularioCreche.set(false);
        this.mostrarFormularioTurma.set(true);
        this.salvandoCreche.set(false);
        this.sucesso.set('Creche criada. Cadastre uma turma para iniciar a fila.');
      },
      error: error => {
        this.erro.set(this.mensagemErro('Nao foi possivel criar a creche', error));
        this.salvandoCreche.set(false);
      }
    });
  }

  criarTurma(): void {
    if (!this.crecheId()) {
      this.erro.set('Selecione uma creche antes de criar turma.');
      return;
    }

    this.salvandoTurma.set(true);
    this.erro.set('');
    this.sucesso.set('');

    this.crechesService.criarTurma(this.crecheId(), {
      faixaEtaria: this.novaTurma.faixaEtaria.trim(),
      capacidade: Number(this.novaTurma.capacidade),
      vagasDisponiveis: Number(this.novaTurma.vagasDisponiveis)
    }).subscribe({
      next: turma => {
        this.creches.update(creches =>
          creches.map(creche =>
            String(creche.id) === this.crecheId()
              ? { ...creche, turmas: [...(creche.turmas ?? []), turma] }
              : creche
          )
        );
        this.novaTurma = { faixaEtaria: '', capacidade: 1, vagasDisponiveis: 0 };
        this.mostrarFormularioTurma.set(false);
        this.salvandoTurma.set(false);
        this.sucesso.set('Turma criada.');
        this.alterarTurmaPorId(String(turma.id));
      },
      error: error => {
        this.erro.set(this.mensagemErro('Nao foi possivel criar a turma', error));
        this.salvandoTurma.set(false);
      }
    });
  }

  criarInscricao(): void {
    if (!this.turmaId()) {
      this.erro.set('Selecione uma turma antes de cadastrar a crianca.');
      return;
    }

    this.salvandoInscricao.set(true);
    this.erro.set('');
    this.sucesso.set('');

    this.inscricoesService.criarSimples({
      turmaId: Number(this.turmaId()),
      crianca: {
        nome: this.novaInscricao.criancaNome.trim(),
        cpf: this.novaInscricao.criancaCpf.trim(),
        dataNascimento: this.novaInscricao.dataNascimento
      },
      responsavel: {
        nome: this.novaInscricao.responsavelNome.trim(),
        cpf: this.novaInscricao.responsavelCpf.trim(),
        telefone: this.novaInscricao.responsavelTelefone.trim(),
        email: this.novaInscricao.responsavelEmail.trim()
      },
      criterios: this.novaInscricao.criterios.map(criterio => ({
        tipo: criterio.tipo,
        comprovado: criterio.comprovado,
        docUrl: ''
      }))
    }).subscribe({
      next: () => {
        this.resetarFormularioInscricao();
        this.mostrarFormularioInscricao.set(false);
        this.salvandoInscricao.set(false);
        this.sucesso.set('Crianca cadastrada na fila.');
        this.carregarFila(false);
      },
      error: error => {
        this.erro.set(this.mensagemErro('Nao foi possivel cadastrar a crianca', error));
        this.salvandoInscricao.set(false);
      }
    });
  }

  private carregarFila(mostrarCarregamento = true): void {
    if (mostrarCarregamento) {
      this.carregando.set(true);
    }

    this.filaService.obterFila(this.turmaId()).subscribe({
      next: fila => {
        this.fila.set(fila);
        this.erro.set('');
        this.carregando.set(false);
      },
      error: error => {
        this.fila.set([]);
        this.erro.set(this.mensagemErro('Nao foi possivel carregar a fila da turma', error));
        this.carregando.set(false);
      }
    });
  }

  private carregarCreches(): void {
    this.crechesService.listar().subscribe({
      next: creches => {
        this.creches.set(creches);
        this.sincronizarSelecaoComBanco(creches);
        this.carregandoCreches.set(false);
      },
      error: error => {
        this.creches.set([]);
        this.erro.set(this.mensagemErro('Nao foi possivel carregar as creches', error));
        this.carregandoCreches.set(false);
      }
    });
  }

  private sincronizarSelecaoComBanco(creches: Creche[]): void {
    const turmaAtual = Number(this.turmaId());
    const crecheDaTurma = creches.find(creche => (creche.turmas ?? []).some(turma => turma.id === turmaAtual));

    if (crecheDaTurma) {
      this.crecheId.set(String(crecheDaTurma.id));
      return;
    }

    const primeiraCrecheComTurma = creches.find(creche => (creche.turmas ?? []).length > 0);
    if (primeiraCrecheComTurma?.turmas?.[0]) {
      this.crecheId.set(String(primeiraCrecheComTurma.id));
      this.alterarTurmaPorId(String(primeiraCrecheComTurma.turmas[0].id));
    } else if (creches[0]) {
      this.crecheId.set(String(creches[0].id));
    }
  }

  private alterarTurmaPorId(id: string): void {
    if (!id || id === this.turmaId()) {
      return;
    }

    this.turmaId.set(id);
    this.router.navigate(['/turmas', id, 'fila']);
    this.carregarFila();
  }

  exportarLista(): void {
    const linhas = [
      ['Posicao', 'Nome da Crianca', 'CPF da Crianca', 'Responsavel', 'Pontos', 'Data Cadastro', 'Inscricao'],
      ...this.filaOrdenada().map(item => [
        String(item.posicao),
        item.nomeCrianca,
        item.cpfCrianca,
        item.nomeResponsavel,
        String(item.pontuacao),
        item.dataCadastro,
        String(item.inscricaoId ?? '')
      ])
    ];
    const csv = linhas.map(linha => linha.map(valor => `"${valor.replaceAll('"', '""')}"`).join(',')).join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');

    link.href = url;
    link.download = `fila-turma-${this.turmaId()}.csv`;
    link.click();
    URL.revokeObjectURL(url);
  }

  private atualizarVagasDisponiveis(vagasDisponiveis: number): void {
    const id = Number(this.turmaId());
    this.creches.update(creches =>
      creches.map(creche => ({
        ...creche,
        turmas: creche.turmas?.map(turma => (turma.id === id ? { ...turma, vagasDisponiveis } : turma))
      }))
    );
  }

  private resetarFormularioInscricao(): void {
    this.novaInscricao = {
      criancaNome: '',
      criancaCpf: '',
      dataNascimento: '',
      responsavelNome: '',
      responsavelCpf: '',
      responsavelTelefone: '',
      responsavelEmail: '',
      criterios: this.criteriosDisponiveis.map(criterio => ({
        tipo: criterio.tipo,
        label: criterio.label,
        comprovado: false
      }))
    };
  }

  private mensagemErro(prefixo: string, error: HttpErrorResponse): string {
    const detalhes = error.error?.detalhes;

    if (Array.isArray(detalhes) && detalhes.length > 0) {
      return `${prefixo}: ${detalhes.join(' ')}`;
    }

    if (typeof error.error?.erro === 'string') {
      return `${prefixo}: ${error.error.erro}`;
    }

    if (error.status === 0) {
      return `${prefixo}: a API nao respondeu. Verifique se o backend esta rodando em http://localhost:8080.`;
    }

    return `${prefixo}: erro HTTP ${error.status}.`;
  }
}
