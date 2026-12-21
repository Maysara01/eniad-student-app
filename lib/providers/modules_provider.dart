import 'package:flutter/foundation.dart';

import '../models/teaching_module.dart';
import '../services/module_service.dart';

/// Etat partage du catalogue et des favoris.
///
/// TP05 : les favoris (codes des modules) vivent ici, plus dans les ecrans.
/// TP06 : le catalogue distant charge par [loadModules] s'ajoute au meme
/// Provider.
/// TP07 : operations CRUD locales sur le catalogue.
class ModulesProvider extends ChangeNotifier {
  final Set<String> _favorites = <String>{};
  final ModuleService _service = ModuleService();
  List<TeachingModule> modules = [];
  bool isLoading = false;
  String? error;

  int get favoritesCount => _favorites.length;

  bool isFavorite(String code) => _favorites.contains(code);

  void toggleFavorite(String code) {
    if (_favorites.contains(code)) {
      _favorites.remove(code);
    } else {
      _favorites.add(code);
    }
    notifyListeners();
  }

  /// Charge le catalogue depuis le serveur.
  ///
  /// Le premier notifyListeners() indique le debut du chargement, le second sa
  /// fin (reussie ou non). Une erreur ne supprime pas les favoris ;
  /// retainAll() ne garde que les favoris dont le code existe encore.
  Future<void> loadModules() async {
    if (isLoading) return;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      modules = await _service.fetchModules();
      final codes = modules.map((m) => m.code).toSet();
      _favorites.retainAll(codes);
    } catch (e) {
      error = 'Impossible de charger les modules';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------
  // TP07 : operations CRUD locales.
  // ---------------------------------------------------------------------

  /// Etape 1 : true si un module du catalogue porte deja ce code.
  bool codeExists(String code) {
    return modules.any((m) => m.code == code);
  }

  /// Create : ajoute un module a la fin du catalogue.
  void addModuleLocal(TeachingModule module) {
    if (codeExists(module.code)) {
      throw ArgumentError('Code deja utilise');
    }
    modules = [...modules, module];
    notifyListeners();
  }

  /// Update : remplace l'objet de meme code en conservant sa position.
  void updateModuleLocal(TeachingModule module) {
    if (!codeExists(module.code)) return;
    modules = [
      for (final m in modules)
        if (m.code == module.code) module else m,
    ];
    notifyListeners();
  }

  /// Delete : retire le module du catalogue et des favoris.
  void deleteModuleLocal(String code) {
    modules = modules.where((m) => m.code != code).toList();
    _favorites.remove(code);
    notifyListeners();
  }
}
