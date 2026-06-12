import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/criterios.dart';
import '../../../core/models/creche.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/section_title.dart';
import '../providers/inscricoes_provider.dart';
import 'inscricao_detail_screen.dart';

class NovaInscricaoScreen extends StatefulWidget {
  const NovaInscricaoScreen({super.key});

  @override
  State<NovaInscricaoScreen> createState() => _NovaInscricaoScreenState();
}

class _NovaInscricaoScreenState extends State<NovaInscricaoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCriancaController = TextEditingController();
  final _dataNascimentoController = TextEditingController();
  final _cpfCriancaController = TextEditingController();
  final _nomeResponsavelController = TextEditingController(text: 'Responsável');
  final _cpfResponsavelController = TextEditingController(text: '00000000000');
  final _telefoneController = TextEditingController(text: '11999999999');
  final _emailController = TextEditingController(text: 'responsavel@email.com');
  final Set<String> _criteriosSelecionados = <String>{};
  final Set<int> _turmasSelecionadas = <int>{};
  DateTime? _dataNascimento;

  @override
  void dispose() {
    _nomeCriancaController.dispose();
    _dataNascimentoController.dispose();
    _cpfCriancaController.dispose();
    _nomeResponsavelController.dispose();
    _cpfResponsavelController.dispose();
    _telefoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InscricoesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Nova Inscrição')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const _NoticeBox(),
            const SizedBox(height: 18),
            const SectionTitle(
              title: 'Dados da criança',
              icon: Icons.child_care_outlined,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nomeCriancaController,
              decoration: const InputDecoration(
                labelText: 'Nome completo',
                hintText: 'Ex.: João Silva Santos',
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dataNascimentoController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Data de nascimento',
                hintText: 'DD/MM/AAAA',
                suffixIcon: Icon(Icons.calendar_month_outlined),
              ),
              onTap: _selecionarData,
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cpfCriancaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'CPF da criança'),
              validator: _required,
            ),
            const SizedBox(height: 22),
            const SectionTitle(
              title: 'Critérios de prioridade',
              icon: Icons.checklist_outlined,
            ),
            const SizedBox(height: 8),
            _CriteriaSelector(
              selected: _criteriosSelecionados,
              onChanged: (tipo, selected) {
                setState(() {
                  if (selected) {
                    _criteriosSelecionados.add(tipo);
                  } else {
                    _criteriosSelecionados.remove(tipo);
                  }
                });
              },
            ),
            const SizedBox(height: 8),
            const Text(
              '* Você precisará comprovar esses critérios com documentos posteriormente.',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 22),
            const SectionTitle(
              title: 'Creches de preferência',
              icon: Icons.location_on_outlined,
            ),
            const SizedBox(height: 12),
            _CrecheSelector(
              creches: provider.creches,
              selectedTurmas: _turmasSelecionadas,
              onChanged: _alternarTurma,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: provider.isSaving ? null : _enviar,
              icon: provider.isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.arrow_forward, color: Colors.black),
              label: const Text('Continuar'),
            ),
            const SizedBox(height: 12),
            const Text(
              'AO CLICAR EM CONTINUAR VOCÊ ACEITA OS TERMOS DE PRIVACIDADE DO SISTEMA FILACERTA.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF667085),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Preencha este campo';
    }
    return null;
  }

  Future<void> _selecionarData() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 3),
      firstDate: DateTime(now.year - 7),
      lastDate: now,
    );
    if (selected == null) {
      return;
    }
    setState(() {
      _dataNascimento = selected;
      _dataNascimentoController.text = DateFormat(
        'dd/MM/yyyy',
      ).format(selected);
    });
  }

  void _alternarTurma(int turmaId, bool selected) {
    setState(() {
      if (selected) {
        if (_turmasSelecionadas.length < 3) {
          _turmasSelecionadas.add(turmaId);
        }
      } else {
        _turmasSelecionadas.remove(turmaId);
      }
    });
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_turmasSelecionadas.isEmpty) {
      _mostrarMensagem('Escolha pelo menos uma creche.');
      return;
    }

    final provider = context.read<InscricoesProvider>();
    final request = <String, Object?>{
      'turmaId': _turmasSelecionadas.first,
      'crianca': <String, Object?>{
        'nome': _nomeCriancaController.text.trim(),
        'cpf': _cpfCriancaController.text.trim(),
        'dataNascimento': DateFormat('yyyy-MM-dd').format(_dataNascimento!),
      },
      'responsavel': <String, Object?>{
        'nome': _nomeResponsavelController.text.trim(),
        'cpf': _cpfResponsavelController.text.trim(),
        'telefone': _telefoneController.text.trim(),
        'email': _emailController.text.trim(),
      },
      'criterios': criteriosPrioridade
          .where((criterio) => _criteriosSelecionados.contains(criterio.tipo))
          .map(
            (criterio) => <String, Object?>{
              'tipo': criterio.tipo,
              'comprovado': true,
              'docUrl': '',
            },
          )
          .toList(),
    };
    final inscricao = await provider.criarInscricao(request);
    if (!mounted) {
      return;
    }
    if (inscricao == null) {
      _mostrarMensagem(provider.errorMessage ?? 'Não foi possível enviar.');
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => InscricaoDetailScreen(inscricaoId: inscricao.id),
      ),
    );
  }

  void _mostrarMensagem(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _NoticeBox extends StatelessWidget {
  const _NoticeBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppTheme.blue,
            foregroundColor: Colors.white,
            child: Icon(Icons.visibility_outlined, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Quase lá! Preencha os dados abaixo com atenção. Os critérios de prioridade ajudam a definir sua posição na fila.',
              style: TextStyle(
                color: AppTheme.ink,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CriteriaSelector extends StatelessWidget {
  const _CriteriaSelector({required this.selected, required this.onChanged});

  final Set<String> selected;
  final void Function(String tipo, bool selected) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E4EA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: criteriosPrioridade
            .map(
              (criterio) => CheckboxListTile(
                value: selected.contains(criterio.tipo),
                onChanged: (value) => onChanged(criterio.tipo, value ?? false),
                title: Text(
                  criterio.titulo,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _CrecheSelector extends StatelessWidget {
  const _CrecheSelector({
    required this.creches,
    required this.selectedTurmas,
    required this.onChanged,
  });

  final List<Creche> creches;
  final Set<int> selectedTurmas;
  final void Function(int turmaId, bool selected) onChanged;

  @override
  Widget build(BuildContext context) {
    if (creches.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F8FF),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.blue.withValues(alpha: 0.25)),
        ),
        child: const Center(
          child: Text(
            'Nenhuma creche carregada. Volte para a tela inicial e tente atualizar.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      children: creches.map((creche) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E4EA)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ExpansionTile(
            title: Text(
              creche.nome,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            subtitle: Text(creche.endereco),
            children: creche.turmas.map((turma) {
              final selected = selectedTurmas.contains(turma.id);
              return CheckboxListTile(
                value: selected,
                onChanged: selectedTurmas.length >= 3 && !selected
                    ? null
                    : (value) => onChanged(turma.id, value ?? false),
                title: Text(turma.faixaEtaria),
                subtitle: Text('${turma.vagasDisponiveis} vagas disponíveis'),
                controlAffinity: ListTileControlAffinity.leading,
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
