import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/documento_pendente.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../inscricoes/providers/inscricoes_provider.dart';
import '../../inscricoes/screens/nova_inscricao_screen.dart';

class DocumentosScreen extends StatefulWidget {
  const DocumentosScreen({super.key});

  @override
  State<DocumentosScreen> createState() => _DocumentosScreenState();
}

class _DocumentosScreenState extends State<DocumentosScreen> {
  late Future<List<DocumentoPendente>> _documentosFuture;

  @override
  void initState() {
    super.initState();
    _documentosFuture = _carregarDocumentos();
  }

  Future<List<DocumentoPendente>> _carregarDocumentos() async {
    final provider = context.read<InscricoesProvider>();
    if (provider.inscricoes.isEmpty) {
      await provider.carregarInicio();
    }
    final documentos = await context
        .read<ApiService>()
        .listarDocumentosPendentes();
    final inscricoes = provider.inscricoes;
    final idsSalvos = inscricoes.map((inscricao) => inscricao.id).toSet();
    if (idsSalvos.isEmpty) {
      return <DocumentoPendente>[];
    }
    return documentos
        .where((documento) => idsSalvos.contains(documento.inscricaoId))
        .toList();
  }

  Future<void> _atualizar() async {
    await context.read<InscricoesProvider>().carregarInicio();
    setState(() {
      _documentosFuture = _carregarDocumentos();
    });
    await _documentosFuture;
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Documentos'),
          actions: [
            IconButton(
              tooltip: 'Atualizar',
              onPressed: _atualizar,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: FutureBuilder<List<DocumentoPendente>>(
          future: _documentosFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _DocsState(
                icon: Icons.cloud_off_outlined,
                title: 'Não foi possível carregar documentos',
                message:
                    'Confira a conexão com o servidor e toque em atualizar.',
                actionLabel: 'Tentar novamente',
                onPressed: _atualizar,
              );
            }

            final documentos = snapshot.data ?? <DocumentoPendente>[];
            if (documentos.isEmpty) {
              return _EmptyDocs(
                onNovaInscricao: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NovaInscricaoScreen(),
                    ),
                  );
                },
              );
            }

            return RefreshIndicator(
              onRefresh: _atualizar,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pendências',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppTheme.ink,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                      _CountChip(total: documentos.length),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Envie ou acompanhe os comprovantes ligados às inscrições salvas neste aparelho.',
                    style: TextStyle(fontSize: 14, height: 1.25),
                  ),
                  const SizedBox(height: 18),
                  ...documentos.map(
                    (documento) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _DocumentoCard(documento: documento),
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
}

class _DocumentoCard extends StatelessWidget {
  const _DocumentoCard({required this.documento});

  final DocumentoPendente documento;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFEAF4FF),
                foregroundColor: AppTheme.blue,
                child: Icon(Icons.description_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatarTipo(documento.tipo),
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      documento.nomeCrianca,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Inscrição #${documento.inscricaoId}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              _StatusChip(temArquivo: documento.temArquivo),
            ],
          ),
          const SizedBox(height: 14),
          _InfoLine(
            icon: Icons.person_outline,
            text: documento.nomeResponsavel,
          ),
          const SizedBox(height: 8),
          _InfoLine(
            icon: Icons.schedule_outlined,
            text: _formatarData(documento.enviadoEm),
          ),
          if (documento.temArquivo) ...[
            const SizedBox(height: 8),
            _InfoLine(icon: Icons.attach_file, text: documento.docUrl),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _mostrarMensagem(
                    context,
                    documento.temArquivo
                        ? 'Comprovante já registrado para análise.'
                        : 'Seleção de arquivo será conectada ao envio real.',
                  ),
                  icon: Icon(
                    documento.temArquivo
                        ? Icons.visibility_outlined
                        : Icons.upload_file_outlined,
                  ),
                  label: Text(documento.temArquivo ? 'Ver arquivo' : 'Enviar'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                tooltip: 'Ajuda',
                onPressed: () => _mostrarMensagem(
                  context,
                  'Envie um comprovante legível para manter sua prioridade na fila.',
                ),
                icon: const Icon(Icons.help_outline),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static void _mostrarMensagem(BuildContext context, String mensagem) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  static String _formatarTipo(String tipo) {
    final texto = tipo
        .replaceAll('_', ' ')
        .toLowerCase()
        .split(' ')
        .where((parte) => parte.isNotEmpty)
        .map((parte) => '${parte[0].toUpperCase()}${parte.substring(1)}')
        .join(' ');
    return texto.isEmpty ? 'Documento pendente' : texto;
  }

  static String _formatarData(DateTime? data) {
    if (data == null) {
      return 'Data de envio não informada';
    }
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final ano = data.year.toString();
    return 'Recebido em $dia/$mes/$ano';
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.blue),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.temArquivo});

  final bool temArquivo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: temArquivo ? const Color(0xFFEAF7EF) : AppTheme.warning,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        temArquivo ? 'Em análise' : 'Pendente',
        style: TextStyle(
          color: temArquivo ? const Color(0xFF1C7C45) : AppTheme.ink,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.warning,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$total pendentes',
        style: const TextStyle(
          color: AppTheme.ink,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _EmptyDocs extends StatelessWidget {
  const _EmptyDocs({required this.onNovaInscricao});

  final VoidCallback onNovaInscricao;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      children: [
        const CircleAvatar(
          radius: 34,
          backgroundColor: AppTheme.softBlue,
          foregroundColor: AppTheme.blue,
          child: Icon(Icons.folder_outlined, size: 34),
        ),
        const SizedBox(height: 16),
        const Text(
          'Nenhuma pendência por aqui',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.ink,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Quando uma inscrição precisar de comprovante, ela aparece nesta tela.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, height: 1.25),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: onNovaInscricao,
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Nova inscrição'),
        ),
        const SizedBox(height: 24),
        const Text(
          'Documentos aceitos',
          style: TextStyle(
            color: AppTheme.ink,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        const _GuideTile(
          icon: Icons.badge_outlined,
          title: 'Identificação',
          text: 'CPF ou documento oficial do responsável e da criança.',
        ),
        const _GuideTile(
          icon: Icons.home_outlined,
          title: 'Comprovante de residência',
          text: 'Conta recente ou declaração de endereço atualizada.',
        ),
        const _GuideTile(
          icon: Icons.verified_outlined,
          title: 'Critérios de prioridade',
          text:
              'Comprovantes de benefício, laudo, medida protetiva ou demais critérios marcados.',
        ),
        const SizedBox(height: 14),
        const _GuideBanner(),
      ],
    );
  }
}

class _GuideTile extends StatelessWidget {
  const _GuideTile({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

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
                Text(text, style: const TextStyle(fontSize: 13, height: 1.2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideBanner extends StatelessWidget {
  const _GuideBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.warning,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: AppTheme.ink),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Use fotos nítidas, com todos os dados legíveis, para evitar reprovação.',
              style: TextStyle(fontWeight: FontWeight.w800, height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocsState extends StatelessWidget {
  const _DocsState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: AppTheme.softBlue,
              foregroundColor: AppTheme.blue,
              child: Icon(icon, size: 34),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.25),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.arrow_forward),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
