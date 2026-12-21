import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/teaching_module.dart';

/// TP06 : recupere le catalogue depuis le serveur et le convertit en objets
/// Dart. Pas de widget, pas d'etat favori, pas de notifyListeners() ici.
class ModuleService {
  static const url = 'https://pr-boudchiche.net/api/flutter/modules.json';

  Future<List<TeachingModule>> fetchModules() async {
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final List<dynamic> data =
        jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return data
        .map((item) => TeachingModule.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
