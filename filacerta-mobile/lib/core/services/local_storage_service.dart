import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _inscricoesKey = 'inscricoes_ids';

  Future<List<int>> getInscricaoIds() async {
    final preferences = await SharedPreferences.getInstance();
    final ids = preferences.getStringList(_inscricoesKey) ?? <String>[];
    return ids.map(int.tryParse).whereType<int>().toList();
  }

  Future<void> addInscricaoId(int id) async {
    final preferences = await SharedPreferences.getInstance();
    final current = await getInscricaoIds();
    final updated = <int>{...current, id}.toList();
    await preferences.setStringList(
      _inscricoesKey,
      updated.map((value) => value.toString()).toList(),
    );
  }
}
