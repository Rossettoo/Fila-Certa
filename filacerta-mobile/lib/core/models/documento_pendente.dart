class DocumentoPendente {
  const DocumentoPendente({
    required this.id,
    required this.inscricaoId,
    required this.criterioId,
    required this.tipo,
    required this.docUrl,
    required this.nomeResponsavel,
    required this.nomeCrianca,
    required this.enviadoEm,
  });

  final int id;
  final int inscricaoId;
  final int criterioId;
  final String tipo;
  final String docUrl;
  final String nomeResponsavel;
  final String nomeCrianca;
  final DateTime? enviadoEm;

  bool get temArquivo => docUrl.trim().isNotEmpty;

  factory DocumentoPendente.fromJson(Map<String, Object?> json) {
    return DocumentoPendente(
      id: (json['id'] as num?)?.toInt() ?? 0,
      inscricaoId: (json['inscricaoId'] as num?)?.toInt() ?? 0,
      criterioId: (json['criterioId'] as num?)?.toInt() ?? 0,
      tipo: json['tipo'] as String? ?? '',
      docUrl: json['docUrl'] as String? ?? '',
      nomeResponsavel: json['nomeResponsavel'] as String? ?? '',
      nomeCrianca: json['nomeCrianca'] as String? ?? '',
      enviadoEm: DateTime.tryParse(json['enviadoEm'] as String? ?? ''),
    );
  }
}
