import 'crianca.dart';
import 'criterio_atendido.dart';
import 'responsavel.dart';
import 'turma.dart';

class Inscricao {
  const Inscricao({
    required this.id,
    required this.pontuacao,
    required this.dataCadastro,
    required this.status,
    required this.crianca,
    required this.responsavel,
    required this.turma,
    required this.criterios,
  });

  final int id;
  final int pontuacao;
  final DateTime? dataCadastro;
  final String status;
  final Crianca? crianca;
  final Responsavel? responsavel;
  final Turma? turma;
  final List<CriterioAtendido> criterios;

  int get criteriosAtendidos =>
      criterios.where((criterio) => criterio.comprovado).length;

  int get posicaoEstimada {
    final base = 60 - (pontuacao * 8);
    return base < 1 ? 1 : base;
  }

  bool get temDocumentoPendente => criterios.any(
    (criterio) => criterio.comprovado && criterio.docUrl == null,
  );

  factory Inscricao.fromJson(Map<String, Object?> json) {
    final criteriosJson = json['criterios'] as List<dynamic>? ?? <dynamic>[];
    final criancaJson = json['crianca'];
    final responsavelJson = json['responsavel'];
    final turmaJson = json['turma'];

    return Inscricao(
      id: (json['id'] as num?)?.toInt() ?? 0,
      pontuacao: (json['pontuacao'] as num?)?.toInt() ?? 0,
      dataCadastro: DateTime.tryParse(json['dataCadastro'] as String? ?? ''),
      status: json['status'] as String? ?? 'ATIVA',
      crianca: criancaJson is Map<String, Object?>
          ? Crianca.fromJson(criancaJson)
          : null,
      responsavel: responsavelJson is Map<String, Object?>
          ? Responsavel.fromJson(responsavelJson)
          : null,
      turma: turmaJson is Map<String, Object?>
          ? Turma.fromJson(turmaJson)
          : null,
      criterios: criteriosJson
          .whereType<Map<String, Object?>>()
          .map(CriterioAtendido.fromJson)
          .toList(),
    );
  }
}
