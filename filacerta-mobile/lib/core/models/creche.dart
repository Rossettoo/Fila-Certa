import 'turma.dart';

class Creche {
  const Creche({
    required this.id,
    required this.nome,
    required this.endereco,
    required this.turmas,
  });

  final int id;
  final String nome;
  final String endereco;
  final List<Turma> turmas;

  factory Creche.fromJson(Map<String, Object?> json) {
    final turmasJson = json['turmas'] as List<dynamic>? ?? <dynamic>[];
    return Creche(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nome: json['nome'] as String? ?? 'Creche municipal',
      endereco: json['endereco'] as String? ?? '',
      turmas: turmasJson
          .whereType<Map<String, Object?>>()
          .map(Turma.fromJson)
          .toList(),
    );
  }
}
