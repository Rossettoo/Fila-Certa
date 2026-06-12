class Historico {
  const Historico({
    required this.id,
    required this.dataEvento,
    required this.descricao,
  });

  final int id;
  final DateTime? dataEvento;
  final String descricao;

  factory Historico.fromJson(Map<String, Object?> json) {
    return Historico(
      id: (json['id'] as num?)?.toInt() ?? 0,
      dataEvento: DateTime.tryParse(json['dataEvento'] as String? ?? ''),
      descricao: json['descricao'] as String? ?? '',
    );
  }
}
