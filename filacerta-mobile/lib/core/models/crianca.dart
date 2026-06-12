class Crianca {
  const Crianca({
    required this.id,
    required this.nome,
    required this.dataNascimento,
    required this.cpf,
  });

  final int id;
  final String nome;
  final String dataNascimento;
  final String cpf;

  factory Crianca.fromJson(Map<String, Object?> json) {
    return Crianca(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nome: json['nome'] as String? ?? '',
      dataNascimento: json['dataNascimento'] as String? ?? '',
      cpf: json['cpf'] as String? ?? '',
    );
  }
}
