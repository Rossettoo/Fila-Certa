class CriterioAtendido {
  const CriterioAtendido({
    required this.id,
    required this.tipo,
    required this.comprovado,
    required this.docUrl,
  });

  final int id;
  final String tipo;
  final bool comprovado;
  final String? docUrl;

  factory CriterioAtendido.fromJson(Map<String, Object?> json) {
    return CriterioAtendido(
      id: (json['id'] as num?)?.toInt() ?? 0,
      tipo: json['tipo'] as String? ?? '',
      comprovado: json['comprovado'] as bool? ?? false,
      docUrl: json['docUrl'] as String?,
    );
  }

  Map<String, Object?> toRequestJson() {
    return {'tipo': tipo, 'comprovado': comprovado, 'docUrl': docUrl ?? ''};
  }
}
