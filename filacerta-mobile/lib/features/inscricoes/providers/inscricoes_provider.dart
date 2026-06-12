import 'package:flutter/material.dart';

import '../../../core/models/creche.dart';
import '../../../core/models/historico.dart';
import '../../../core/models/inscricao.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/notification_service.dart';

class InscricoesProvider extends ChangeNotifier {
  InscricoesProvider({
    required ApiService apiService,
    required LocalStorageService storageService,
    required NotificationService notificationService,
  }) : _apiService = apiService,
       _storageService = storageService,
       _notificationService = notificationService;

  final ApiService _apiService;
  final LocalStorageService _storageService;
  final NotificationService _notificationService;

  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;
  List<Inscricao> inscricoes = <Inscricao>[];
  List<Creche> creches = <Creche>[];
  final Map<int, List<Historico>> historicos = <int, List<Historico>>{};

  String nomeCrechePorTurma(int? turmaId) {
    if (turmaId == null) {
      return 'Creche municipal';
    }
    for (final creche in creches) {
      final temTurma = creche.turmas.any((turma) => turma.id == turmaId);
      if (temTurma) {
        return creche.nome;
      }
    }
    return 'Creche municipal';
  }

  Future<void> carregarInicio() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final ids = await _storageService.getInscricaoIds();
      creches = await _apiService.listarCreches();
      final detalhes = <Inscricao>[];
      for (final id in ids) {
        detalhes.add(await _apiService.buscarInscricao(id));
      }
      inscricoes = detalhes;
      await _notificarConvocacoes(detalhes);
    } catch (_) {
      errorMessage = 'Não foi possível carregar suas inscrições agora.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<Inscricao?> buscarDetalhe(int id) async {
    try {
      final inscricao = await _apiService.buscarInscricao(id);
      final index = inscricoes.indexWhere((item) => item.id == id);
      if (index >= 0) {
        inscricoes[index] = inscricao;
      } else {
        inscricoes.add(inscricao);
      }
      notifyListeners();
      return inscricao;
    } catch (_) {
      errorMessage = 'Não foi possível abrir essa inscrição.';
      notifyListeners();
      return null;
    }
  }

  Future<List<Historico>> carregarHistorico(int inscricaoId) async {
    if (historicos.containsKey(inscricaoId)) {
      return historicos[inscricaoId] ?? <Historico>[];
    }
    try {
      final historico = await _apiService.buscarHistorico(inscricaoId);
      historicos[inscricaoId] = historico;
      notifyListeners();
      return historico;
    } catch (_) {
      historicos[inscricaoId] = <Historico>[];
      notifyListeners();
      return <Historico>[];
    }
  }

  Future<Inscricao?> criarInscricao(Map<String, Object?> request) async {
    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      final inscricao = await _apiService.criarInscricaoSimples(request);
      await _storageService.addInscricaoId(inscricao.id);
      inscricoes = <Inscricao>[inscricao, ...inscricoes];
      return inscricao;
    } catch (_) {
      errorMessage = 'Revise os dados e tente enviar novamente.';
      return null;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> _notificarConvocacoes(List<Inscricao> detalhes) async {
    for (final inscricao in detalhes) {
      if (inscricao.status == 'CONVOCADA') {
        await _notificationService.showFilaAtualizada(
          id: inscricao.id,
          titulo: 'Você recebeu uma vaga',
          mensagem: 'Abra o FilaCerta para ver sua convocação.',
        );
      }
    }
  }
}
