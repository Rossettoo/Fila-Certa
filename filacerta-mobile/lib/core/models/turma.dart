class Turma {
  const Turma({
    required this.id,
    required this.faixaEtaria,
    required this.capacidade,
    required this.vagasDisponiveis,
  });

  final int id;
  final String faixaEtaria;
  final int capacidade;
  final int vagasDisponiveis;

  factory Turma.fromJson(Map<String, Object?> json) {
    return Turma(
      id: (json['id'] as num?)?.toInt() ?? 0,
      faixaEtaria: json['faixaEtaria'] as String? ?? 'Turma',
      capacidade: (json['capacidade'] as num?)?.toInt() ?? 0,
      vagasDisponiveis: (json['vagasDisponiveis'] as num?)?.toInt() ?? 0,
    );
  }
}
