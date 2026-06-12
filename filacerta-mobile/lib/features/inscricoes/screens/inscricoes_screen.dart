import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/inscricao.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_shell.dart';
import '../providers/inscricoes_provider.dart';
import 'inscricao_detail_screen.dart';
import 'nova_inscricao_screen.dart';

class InscricoesScreen extends StatefulWidget {
  const InscricoesScreen({super.key});

  @override
  State<InscricoesScreen> createState() => _InscricoesScreenState();
}

class _InscricoesScreenState extends State<InscricoesScreen> {
  String _filtro = 'TODAS';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InscricoesProvider>().carregarInicio();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inscrições'),
          actions: [
            IconButton(
              tooltip: 'Atualizar',
              onPressed: () {
                context.read<InscricoesProvider>().carregarInicio();
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NovaInscricaoScreen(),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Nova'),
        ),
        body: Consumer<InscricoesProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final inscricoes = provider.inscricoes;
            final filtradas = _filtrar(inscricoes);

            return RefreshIndicator(
              onRefresh: provider.carregarInicio,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
                children: [
                  _ResumoOperacional(inscricoes: inscricoes),
                  const SizedBox(height: 16),
                  _FiltrosStatus(
                    filtro: _filtro,
                    onChanged: (valor) {
                      setState(() => _filtro = valor);
                    },
                    inscricoes: inscricoes,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Registros',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppTheme.ink,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                      Text(
                        '${filtradas.length} exibidas',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (provider.errorMessage != null)
                    _NoticeBox(
                      icon: Icons.warning_amber_outlined,
                      color: const Color(0xFFFFEEEE),
                      text: provider.errorMessage ?? '',
                    ),
                  if (inscricoes.isEmpty)
                    _EmptyState(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const NovaInscricaoScreen(),
                          ),
                        );
                      },
                    )
                  else if (filtradas.isEmpty)
                    const _NoticeBox(
                      icon: Icons.filter_alt_off_outlined,
                      color: Color(0xFFEAF4FF),
                      text: 'Nenhuma inscrição encontrada neste filtro.',
                    )
                  else
                    ...filtradas.map(
                      (inscricao) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _InscricaoRow(
                          inscricao: inscricao,
                          nomeCreche: provider.nomeCrechePorTurma(
                            inscricao.turma?.id,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => InscricaoDetailScreen(
                                  inscricaoId: inscricao.id,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Inscricao> _filtrar(List<Inscricao> inscricoes) {
    if (_filtro == 'TODAS') {
      return inscricoes;
    }
    return inscricoes
        .where((inscricao) => inscricao.status == _filtro)
        .toList();
  }
}

class _ResumoOperacional extends StatelessWidget {
  const _ResumoOperacional({required this.inscricoes});

  final List<Inscricao> inscricoes;

  @override
  Widget build(BuildContext context) {
    final ativas = inscricoes
        .where((inscricao) => inscricao.status == 'ATIVA')
        .length;
    final convocadas = inscricoes
        .where((inscricao) => inscricao.status == 'CONVOCADA')
        .length;
    final melhorPosicao = inscricoes.isEmpty
        ? '-'
        : inscricoes
              .map((inscricao) => inscricao.posicaoEstimada)
              .reduce((a, b) => a < b ? a : b)
              .toString();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Painel de acompanhamento',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Visão rápida das inscrições salvas neste aparelho.',
            style: TextStyle(color: Color(0xFFD9E5F2), fontSize: 13),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ResumoItem(
                  label: 'Total',
                  value: '${inscricoes.length}',
                  icon: Icons.assignment_outlined,
                ),
              ),
              Expanded(
                child: _ResumoItem(
                  label: 'Ativas',
                  value: '$ativas',
                  icon: Icons.playlist_add_check_outlined,
                ),
              ),
              Expanded(
                child: _ResumoItem(
                  label: 'Melhor fila',
                  value: melhorPosicao == '-' ? '-' : '${melhorPosicao}ª',
                  icon: Icons.trending_up,
                ),
              ),
              Expanded(
                child: _ResumoItem(
                  label: 'Vagas',
                  value: '$convocadas',
                  icon: Icons.notifications_active_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResumoItem extends StatelessWidget {
  const _ResumoItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.blue, size: 22),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFB9C7D6),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _FiltrosStatus extends StatelessWidget {
  const _FiltrosStatus({
    required this.filtro,
    required this.onChanged,
    required this.inscricoes,
  });

  final String filtro;
  final ValueChanged<String> onChanged;
  final List<Inscricao> inscricoes;

  @override
  Widget build(BuildContext context) {
    final filtros = <_Filtro>[
      _Filtro('TODAS', 'Todas', inscricoes.length),
      _Filtro(
        'ATIVA',
        'Ativas',
        inscricoes.where((inscricao) => inscricao.status == 'ATIVA').length,
      ),
      _Filtro(
        'CONVOCADA',
        'Convocadas',
        inscricoes
            .where((inscricao) => inscricao.status == 'CONVOCADA')
            .length,
      ),
      _Filtro(
        'CANCELADA',
        'Canceladas',
        inscricoes
            .where((inscricao) => inscricao.status == 'CANCELADA')
            .length,
      ),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: filtros
          .map(
            (item) => ChoiceChip(
              selected: filtro == item.valor,
              onSelected: (_) => onChanged(item.valor),
              label: Text('${item.label} ${item.total}'),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w800,
                color: filtro == item.valor ? Colors.white : AppTheme.ink,
              ),
              selectedColor: AppTheme.primary,
              backgroundColor: const Color(0xFFF2F5F8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: filtro == item.valor
                      ? AppTheme.primary
                      : const Color(0xFFDCE3EA),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _Filtro {
  const _Filtro(this.valor, this.label, this.total);

  final String valor;
  final String label;
  final int total;
}

class _InscricaoRow extends StatelessWidget {
  const _InscricaoRow({
    required this.inscricao,
    required this.nomeCreche,
    required this.onTap,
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
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE1E5EA)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            _PositionBox(posicao: inscricao.posicaoEstimada),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          inscricao.crianca?.nome ?? 'Criança',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      _StatusPill(status: inscricao.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nomeCreche,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      _MetaItem(
                        icon: Icons.verified_outlined,
                        label:
                            '${inscricao.criteriosAtendidos}/7 critérios',
                      ),
                      const SizedBox(width: 12),
                      _MetaItem(
                        icon: Icons.calendar_today_outlined,
                        label: _formatarData(inscricao.dataCadastro),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
          ],
        ),
      ),
    );
  }

  static String _formatarData(DateTime? data) {
    if (data == null) {
      return 'sem data';
    }
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes';
  }
}

class _PositionBox extends StatelessWidget {
  const _PositionBox({required this.posicao});

  final int posicao;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$posicaoª',
            style: const TextStyle(
              color: AppTheme.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Text(
            'fila',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      'CONVOCADA' => 'Convocada',
      'MATRICULADA' => 'Matriculada',
      'CANCELADA' => 'Cancelada',
      _ => 'Espera',
    };
    final color = switch (status) {
      'CONVOCADA' => const Color(0xFFEAF7EF),
      'MATRICULADA' => const Color(0xFFEAF4FF),
      'CANCELADA' => const Color(0xFFFFEEEE),
      _ => AppTheme.warning,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.ink,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppTheme.blue),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Icon(Icons.assignment_outlined, color: AppTheme.blue, size: 36),
          const SizedBox(height: 10),
          const Text(
            'Nenhuma inscrição salva',
            style: TextStyle(
              color: AppTheme.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Crie uma inscrição para acompanhar posição, status e documentos.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.add),
            label: const Text('Criar inscrição'),
          ),
        ],
      ),
    );
  }
}

class _NoticeBox extends StatelessWidget {
  const _NoticeBox({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
