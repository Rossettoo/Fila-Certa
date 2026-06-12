import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_shell.dart';
import '../providers/inscricoes_provider.dart';
import '../widgets/inscricao_card.dart';
import 'inscricao_detail_screen.dart';
import 'nova_inscricao_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
      currentIndex: 0,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppTheme.ink,
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'FilaCerta',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none),
                    color: Colors.white,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Consumer<InscricoesProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return RefreshIndicator(
                    onRefresh: provider.carregarInicio,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
                      children: [
                        Text(
                          'Minhas Inscrições',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppTheme.ink,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Acompanhe o status e a posição de seus pedidos ativos.',
                          style: TextStyle(fontSize: 15, height: 1.2),
                        ),
                        const SizedBox(height: 22),
                        if (provider.errorMessage != null)
                          _ErrorBox(message: provider.errorMessage ?? ''),
                        if (provider.inscricoes.isEmpty)
                          const _EmptyState()
                        else
                          ...provider.inscricoes.map(
                            (inscricao) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: InscricaoCard(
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
                        const SizedBox(height: 4),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const NovaInscricaoScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add, color: Colors.black),
                          label: const Text('Nova Inscrição'),
                        ),
                        const SizedBox(height: 24),
                        const _DocumentAlert(),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E4EA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Você ainda não tem inscrição salva neste celular.',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _DocumentAlert extends StatelessWidget {
  const _DocumentAlert();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE1E5EA)),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        children: [
          CircleAvatar(
            backgroundColor: Color(0xFFE7F2FF),
            foregroundColor: AppTheme.blue,
            child: Icon(Icons.folder_outlined),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Documentação Pendente?',
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Verifique se há avisos em suas inscrições para garantir sua prioridade na fila.',
                  style: TextStyle(fontSize: 13, height: 1.25),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
