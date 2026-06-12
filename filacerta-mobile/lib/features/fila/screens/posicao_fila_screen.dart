import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/criterios.dart';
import '../../../core/models/inscricao.dart';
import '../../../core/theme/app_theme.dart';
import '../../inscricoes/providers/inscricoes_provider.dart';

class PosicaoFilaScreen extends StatelessWidget {
  const PosicaoFilaScreen({required this.inscricao, super.key});

  final Inscricao inscricao;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InscricoesProvider>();
    final nomeCreche = provider.nomeCrechePorTurma(inscricao.turma?.id);
    final data = inscricao.dataCadastro == null
        ? 'Hoje'
        : DateFormat('dd/MM/yyyy').format(inscricao.dataCadastro!);

    return Scaffold(
      appBar: AppBar(title: const Text('Posição na Fila')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppTheme.softBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sua posição na fila',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  '${inscricao.posicaoEstimada}ª',
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  nomeCreche,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppTheme.ink,
                  ),
                ),
                Text(inscricao.turma?.faixaEtaria ?? 'Turma'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _InfoLine(
            label: 'Pontuação calculada',
            value: '${inscricao.pontuacao}/7',
          ),
          _InfoLine(label: 'Última atualização', value: data),
          const SizedBox(height: 18),
          const Text(
            'Critérios atendidos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          ...inscricao.criterios.map(
            (criterio) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                criterio.comprovado
                    ? Icons.check_circle_outline
                    : Icons.circle_outlined,
                color: criterio.comprovado ? AppTheme.blue : Colors.black54,
              ),
              title: Text(criterioTitulo(criterio.tipo)),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
