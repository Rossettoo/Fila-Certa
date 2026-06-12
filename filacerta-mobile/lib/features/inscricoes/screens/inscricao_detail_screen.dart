import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/criterios.dart';
import '../../../core/models/historico.dart';
import '../../../core/models/inscricao.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/section_title.dart';
import '../providers/inscricoes_provider.dart';
import '../widgets/status_badge.dart';
import '../../fila/screens/posicao_fila_screen.dart';

class InscricaoDetailScreen extends StatefulWidget {
  const InscricaoDetailScreen({required this.inscricaoId, super.key});

  final int inscricaoId;

  @override
  State<InscricaoDetailScreen> createState() => _InscricaoDetailScreenState();
}

class _InscricaoDetailScreenState extends State<InscricaoDetailScreen> {
  Inscricao? _inscricao;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<InscricoesProvider>();
      Inscricao? atual;
      for (final item in provider.inscricoes) {
        if (item.id == widget.inscricaoId) {
          atual = item;
          break;
        }
      }
      setState(() => _inscricao = atual);
      final detalhe = await provider.buscarDetalhe(widget.inscricaoId);
      if (mounted) {
        setState(() => _inscricao = detalhe);
      }
      await provider.carregarHistorico(widget.inscricaoId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InscricoesProvider>();
    final inscricao = _inscricao;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          inscricao == null
              ? 'Inscrição'
              : provider.nomeCrechePorTurma(inscricao.turma?.id),
        ),
      ),
      body: inscricao == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(22),
              children: [
                _PositionSummary(inscricao: inscricao),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Expanded(
                      child: SectionTitle(
                        title: 'Critérios atendidos',
                        icon: Icons.info_outline,
                      ),
                    ),
                    Text(
                      'Última atualização: Hoje',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _CriteriaList(inscricao: inscricao),
                const SizedBox(height: 18),
                const SectionTitle(title: 'Documentos'),
                const SizedBox(height: 10),
                if (inscricao.temDocumentoPendente)
                  const _DocumentPendingBox()
                else
                  const _DocumentOkBox(),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PosicaoFilaScreen(inscricao: inscricao),
                      ),
                    );
                  },
                  icon: const Icon(Icons.history),
                  label: const Text('Ver histórico de movimentações'),
                ),
                const SizedBox(height: 18),
                _HistoricoList(
                  historicos:
                      provider.historicos[widget.inscricaoId] ?? <Historico>[],
                ),
              ],
            ),
    );
  }
}

class _PositionSummary extends StatelessWidget {
  const _PositionSummary({required this.inscricao});

  final Inscricao inscricao;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.softBlue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'POSIÇÃO ATUAL',
                  style: TextStyle(
                    color: Color(0xFF5D7893),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${inscricao.posicaoEstimada}ª',
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Icon(
                Icons.business_center_outlined,
                color: Color(0xFFB8CFE5),
                size: 44,
              ),
              const SizedBox(height: 6),
              StatusBadge(status: inscricao.status),
              const SizedBox(height: 4),
              Text(
                'Pontuação: ${inscricao.pontuacao}/7',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CriteriaList extends StatelessWidget {
  const _CriteriaList({required this.inscricao});

  final Inscricao inscricao;

  @override
  Widget build(BuildContext context) {
    final atendidos = inscricao.criterios.map((item) => item.tipo).toSet();
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E4EA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: criteriosPrioridade.map((criterio) {
          final marcado = atendidos.contains(criterio.tipo);
          return ListTile(
            dense: true,
            leading: Icon(
              marcado ? Icons.check_circle_outline : Icons.circle_outlined,
              color: marcado ? AppTheme.ink : Colors.black87,
            ),
            title: Text(
              criterio.titulo,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _DocumentPendingBox extends StatelessWidget {
  const _DocumentPendingBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.warning,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE8D9B4)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_outlined),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Documentação Pendente',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 4),
                Text('Envie os comprovantes para validação.'),
                SizedBox(height: 8),
                Text(
                  'Enviar documento  →',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentOkBox extends StatelessWidget {
  const _DocumentOkBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7ED),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Nenhum documento pendente nesta inscrição.',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _HistoricoList extends StatelessWidget {
  const _HistoricoList({required this.historicos});

  final List<Historico> historicos;

  @override
  Widget build(BuildContext context) {
    if (historicos.isEmpty) {
      return const SizedBox.shrink();
    }
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Histórico'),
        const SizedBox(height: 8),
        ...historicos.map(
          (item) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.timeline),
            title: Text(item.descricao),
            subtitle: Text(
              item.dataEvento == null ? '' : formatter.format(item.dataEvento!),
            ),
          ),
        ),
      ],
    );
  }
}
