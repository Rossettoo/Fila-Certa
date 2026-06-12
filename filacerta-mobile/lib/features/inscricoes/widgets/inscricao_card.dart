import 'package:flutter/material.dart';

import '../../../core/models/inscricao.dart';
import '../../../core/theme/app_theme.dart';
import 'status_badge.dart';

class InscricaoCard extends StatelessWidget {
  const InscricaoCard({
    required this.inscricao,
    required this.nomeCreche,
    required this.onTap,
    super.key,
  });

  final Inscricao inscricao;
  final String nomeCreche;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.softBlue,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    nomeCreche,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppTheme.ink,
                      height: 1.05,
                    ),
                  ),
                ),
                StatusBadge(status: inscricao.status),
              ],
            ),
            const SizedBox(height: 16),
            _MetricRow(
              icon: Icons.people_outline,
              label: 'POSIÇÃO NA FILA',
              value: '${inscricao.posicaoEstimada}ª posição',
            ),
            const SizedBox(height: 10),
            _MetricRow(
              icon: Icons.check_circle_outline,
              label: 'CRITÉRIOS ATENDIDOS',
              value: '${inscricao.criteriosAtendidos}/7 critérios atendidos',
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: inscricao.criteriosAtendidos / 7,
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.55),
                color: AppTheme.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.blue, size: 26),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF6D839C),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: AppTheme.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
