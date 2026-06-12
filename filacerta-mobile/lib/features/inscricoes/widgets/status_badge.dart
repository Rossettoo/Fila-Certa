import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      'CONVOCADA' => 'Convocada',
      'MATRICULADA' => 'Matriculada',
      'CANCELADA' => 'Cancelada',
      _ => 'Em espera',
    };
    final color = switch (status) {
      'CONVOCADA' => const Color(0xFF0B7A3B),
      'MATRICULADA' => const Color(0xFF1A237E),
      'CANCELADA' => const Color(0xFF9C1C1C),
      _ => const Color(0xFF071A33),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
