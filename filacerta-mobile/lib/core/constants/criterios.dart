import 'package:flutter/material.dart';

class CriterioPrioridade {
  const CriterioPrioridade({
    required this.tipo,
    required this.titulo,
    required this.icone,
  });

  final String tipo;
  final String titulo;
  final IconData icone;
}

const List<CriterioPrioridade> criteriosPrioridade = [
  CriterioPrioridade(
    tipo: 'BOLSA_FAMILIA',
    titulo: 'Beneficiário do Bolsa Família',
    icone: Icons.volunteer_activism_outlined,
  ),
  CriterioPrioridade(
    tipo: 'FAMILIA_MONOPARENTAL',
    titulo: 'Família Monoparental',
    icone: Icons.family_restroom_outlined,
  ),
  CriterioPrioridade(
    tipo: 'CRIANCA_COM_DEFICIENCIA',
    titulo: 'Criança com Deficiência',
    icone: Icons.accessible_outlined,
  ),
  CriterioPrioridade(
    tipo: 'MAE_MEDIDA_PROTETIVA',
    titulo: 'Mãe em Medida Protetiva',
    icone: Icons.shield_outlined,
  ),
  CriterioPrioridade(
    tipo: 'CRIANCA_MEDIDA_PROTECAO',
    titulo: 'Criança em Medida de Proteção',
    icone: Icons.health_and_safety_outlined,
  ),
  CriterioPrioridade(
    tipo: 'FILHO_ADOLESCENTE_MSE',
    titulo: 'Filho de Adolescente em MSE',
    icone: Icons.school_outlined,
  ),
  CriterioPrioridade(
    tipo: 'FILHO_MAE_SOB_CUSTODIA',
    titulo: 'Filho de Mãe sob Custódia',
    icone: Icons.lock_person_outlined,
  ),
];

String criterioTitulo(String tipo) {
  return criteriosPrioridade
      .firstWhere(
        (criterio) => criterio.tipo == tipo,
        orElse: () => CriterioPrioridade(
          tipo: tipo,
          titulo: tipo.replaceAll('_', ' '),
          icone: Icons.check_circle_outline,
        ),
      )
      .titulo;
}
