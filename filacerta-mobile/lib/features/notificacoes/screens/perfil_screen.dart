import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../inscricoes/providers/inscricoes_provider.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  bool _notificacoes = true;
  bool _atualizacaoAutomatica = true;
  bool _modoCompacto = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InscricoesProvider>();
    final primeiraInscricao = provider.inscricoes.isEmpty
        ? null
        : provider.inscricoes.first;
    final responsavel = primeiraInscricao?.responsavel;

    return AppShell(
      currentIndex: 3,
      child: Scaffold(
        appBar: AppBar(title: const Text('Configurações')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.softBlue,
                  foregroundColor: AppTheme.blue,
                  child: Icon(Icons.person_outline, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        responsavel?.nome ?? 'Responsável',
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        responsavel?.email ??
                            'Dados aparecem após criar uma inscrição.',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _InfoGrid(
              inscricoes: provider.inscricoes.length,
              pendentes: provider.inscricoes
                  .where((inscricao) => inscricao.temDocumentoPendente)
                  .length,
            ),
            const SizedBox(height: 18),
            _SectionTitle(title: 'Preferências'),
            _SettingsTile(
              icon: Icons.notifications_active_outlined,
              title: 'Notificações de vaga',
              subtitle: 'Avisar quando houver convocação ou mudança na fila.',
              trailing: Switch(
                value: _notificacoes,
                onChanged: (value) {
                  setState(() => _notificacoes = value);
                },
              ),
            ),
            _SettingsTile(
              icon: Icons.sync_outlined,
              title: 'Atualização automática',
              subtitle: 'Recarregar inscrições ao abrir o aplicativo.',
              trailing: Switch(
                value: _atualizacaoAutomatica,
                onChanged: (value) {
                  setState(() => _atualizacaoAutomatica = value);
                },
              ),
            ),
            _SettingsTile(
              icon: Icons.view_agenda_outlined,
              title: 'Visual compacto',
              subtitle: 'Reduzir espaços nas listas de acompanhamento.',
              trailing: Switch(
                value: _modoCompacto,
                onChanged: (value) {
                  setState(() => _modoCompacto = value);
                },
              ),
            ),
            const SizedBox(height: 18),
            _SectionTitle(title: 'Ações rápidas'),
            _ActionButton(
              icon: Icons.refresh,
              label: 'Atualizar inscrições',
              onPressed: provider.carregarInicio,
            ),
            const SizedBox(height: 10),
            _ActionButton(
              icon: Icons.folder_outlined,
              label: 'Ver documentos pendentes',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Use a aba Docs para acompanhar documentos pendentes.',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            _SectionTitle(title: 'Sistema'),
            _SettingsTile(
              icon: Icons.cloud_outlined,
              title: 'Servidor conectado',
              subtitle: ApiConstants.androidBaseUrl,
              trailing: const Icon(Icons.check_circle, color: AppTheme.blue),
            ),
            const _SettingsTile(
              icon: Icons.lock_outline,
              title: 'Privacidade',
              subtitle:
                  'Os dados ficam vinculados apenas às inscrições salvas neste aparelho.',
            ),
            const _SettingsTile(
              icon: Icons.info_outline,
              title: 'Versão do app',
              subtitle: 'FilaCerta 1.0.0',
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.inscricoes, required this.pendentes});

  final int inscricoes;
  final int pendentes;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _InfoCard(
            label: 'Inscrições',
            value: '$inscricoes',
            icon: Icons.assignment_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InfoCard(
            label: 'Pendências',
            value: '$pendentes',
            icon: Icons.folder_outlined,
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.softBlue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.blue),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.ink,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.ink,
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE1E5EA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFEAF4FF),
            foregroundColor: AppTheme.blue,
            child: Icon(icon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 13, height: 1.2),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
