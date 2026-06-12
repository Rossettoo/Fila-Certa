class Responsavel {
  const Responsavel({
    required this.id,
    required this.nome,
    required this.cpf,
    required this.telefone,
    required this.email,
  });

  final int id;
  final String nome;
  final String cpf;
  final String telefone;
  final String email;

  factory Responsavel.fromJson(Map<String, Object?> json) {
    return Responsavel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nome: json['nome'] as String? ?? '',
      cpf: json['cpf'] as String? ?? '',
      telefone: json['telefone'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }
}
