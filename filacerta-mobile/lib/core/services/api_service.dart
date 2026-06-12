import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import '../models/creche.dart';
import '../models/documento_pendente.dart';
import '../models/historico.dart';
import '../models/inscricao.dart';

class ApiService {
  ApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: kIsWeb
              ? ApiConstants.webBaseUrl
              : ApiConstants.androidBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {'Content-Type': 'application/json'},
        ),
      );

  final Dio _dio;

  Future<List<Creche>> listarCreches() async {
    final response = await _dio.get<List<dynamic>>(ApiConstants.creches);
    final data = response.data ?? <dynamic>[];
    return data.whereType<Map<String, Object?>>().map(Creche.fromJson).toList();
  }

  Future<Inscricao> buscarInscricao(int id) async {
    final response = await _dio.get<Map<String, Object?>>(
      '${ApiConstants.inscricoes}/$id',
    );
    return Inscricao.fromJson(response.data ?? <String, Object?>{});
  }

  Future<List<Historico>> buscarHistorico(int inscricaoId) async {
    final response = await _dio.get<List<dynamic>>(
      '${ApiConstants.inscricoes}/$inscricaoId/historico',
    );
    final data = response.data ?? <dynamic>[];
    return data
        .whereType<Map<String, Object?>>()
        .map(Historico.fromJson)
        .toList();
  }

  Future<Inscricao> criarInscricaoSimples(Map<String, Object?> request) async {
    final response = await _dio.post<Map<String, Object?>>(
      ApiConstants.inscricoesSimples,
      data: request,
    );
    return Inscricao.fromJson(response.data ?? <String, Object?>{});
  }

  Future<List<DocumentoPendente>> listarDocumentosPendentes() async {
    final response = await _dio.get<List<dynamic>>(
      ApiConstants.documentosPendentes,
    );
    final data = response.data ?? <dynamic>[];
    return data
        .whereType<Map<String, Object?>>()
        .map(DocumentoPendente.fromJson)
        .toList();
  }
}
