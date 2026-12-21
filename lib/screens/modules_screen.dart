import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/teaching_module.dart';
import '../providers/modules_provider.dart';
import 'module_detail_screen.dart';
import 'module_form_screen.dart';

/// Catalogue des modules.
///
/// Deux usages :
/// - autonome (defaut) : ecran pousse avec sa propre NavigationBar
///   Modules/Favoris et l'action « Terminer » qui renvoie le nombre de favoris ;
/// - integre a [MainScreen] (`embedded: true`) : onglet de la barre principale,
///   sans barre du bas propre. `favoritesOnly` filtre sur les favoris.
///
/// Le catalogue et les favoris viennent du [ModulesProvider] partage
/// (TP05/TP06), complete par le formulaire et le menu CRUD du TP07.
class ModulesScreen extends StatefulWidget {
  const ModulesScreen({
    super.key,
    this.favoritesOnly = false,
    this.embedded = false,
  });

  /// N'affiche que les modules favoris (onglet Favoris, mode integre).
  final bool favoritesOnly;

  /// True quand l'ecran est un onglet de la barre principale.
  final bool embedded;

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  int _selectedIndex = 0;

  bool get _showFavoritesOnly =>
      widget.embedded ? widget.favoritesOnly : _selectedIndex == 1;

  // TP05 : la navigation seule ; le favori est gere par le Provider.
  void _openModule(TeachingModule module) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ModuleDetailScreen(module: module)),
    );
  }

  /// TP07 : ouvre le formulaire d'ajout (sans argument) ou de modification.
  void _openForm([TeachingModule? module]) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => ModuleFormScreen(module: module)),
    );
  }

  /// TP07 : demande confirmation avant de supprimer un module.
  Future<void> _confirmDelete(TeachingModule m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce module ?'),
        content: Text(m.titre),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    context.read<ModulesProvider>().deleteModuleLocal(m.code);
  }

  /// TP06 : chargement, erreur avec « Reessayer », liste vide ou liste.
  Widget _buildModulesList(
    ModulesProvider favorites,
    List<TeachingModule> visibleModules,
  ) {
    if (favorites.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (favorites.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(favorites.error!),
            FilledButton(
              onPressed: () => context.read<ModulesProvider>().loadModules(),
              child: const Text('Reessayer'),
            ),
          ],
        ),
      );
    }
    if (visibleModules.isEmpty) {
      return Center(
        child: Text(_showFavoritesOnly ? 'Aucun favori' : 'Aucun module'),
      );
    }
    return RefreshIndicator(
      onRefresh: favorites.loadModules,
      child: ListView.builder(
        itemCount: visibleModules.length,
        itemBuilder: (context, index) {
          final module = visibleModules[index];
          final favorite = favorites.isFavorite(module.code);
          final colorScheme = Theme.of(context).colorScheme;
          return Card(
            color: favorite ? colorScheme.primaryContainer : null,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: favorite ? colorScheme.primary : null,
                child: Icon(
                  favorite ? Icons.favorite : Icons.menu_book,
                  color: favorite ? colorScheme.onPrimary : null,
                ),
              ),
              title: Text(module.titre),
              subtitle: Text(
                '${module.code} - '
                '${module.filiere} - '
                '${module.volumeHeures} h',
              ),
              // TP07 : menu Modifier / Supprimer sur chaque carte.
              trailing: PopupMenuButton<String>(
                onSelected: (choix) {
                  if (choix == 'edit') _openForm(module);
                  if (choix == 'delete') _confirmDelete(module);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Modifier')),
                  PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                ],
              ),
              onTap: () => _openModule(module),
            ),
          );
        },
      ),
    );
  }

  /// Actions communes : ajout (onglet Modules seulement, TP07), actualisation
  /// (TP06) et compteur de favoris.
  List<Widget> _buildActions(ModulesProvider favorites) {
    return [
      if (!_showFavoritesOnly)
        IconButton(
          tooltip: 'Ajouter un module',
          icon: const Icon(Icons.add),
          onPressed: favorites.isLoading || favorites.error != null
              ? null
              : () => _openForm(),
        ),
      IconButton(
        tooltip: 'Actualiser',
        icon: const Icon(Icons.refresh),
        onPressed: favorites.isLoading
            ? null
            : () => context.read<ModulesProvider>().loadModules(),
      ),
      Badge(
        label: Text('${favorites.favoritesCount}'),
        child: const Icon(Icons.favorite),
      ),
      const SizedBox(width: 8),
    ];
  }

  Widget _buildBody(
    ModulesProvider favorites, {
    required bool showCatalogueHeading,
  }) {
    final visibleModules = _showFavoritesOnly
        ? favorites.modules.where((m) => favorites.isFavorite(m.code)).toList()
        : favorites.modules;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showCatalogueHeading || _showFavoritesOnly)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _showFavoritesOnly
                    ? '${favorites.favoritesCount} favori(s)'
                    : 'Catalogue des modules',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          // TP05 : carte de synthese reactive (Consumer). TP06 : nombre total
          // de modules et nombre de modules non favoris.
          Consumer<ModulesProvider>(
            builder: (context, favorites, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.favorite),
                    title: const Text('Mes favoris'),
                    subtitle: Text(
                      '${favorites.modules.length} modules - '
                      '${favorites.modules.length - favorites.favoritesCount} '
                      'non favoris',
                    ),
                    trailing: Text('${favorites.favoritesCount}'),
                  ),
                ),
              );
            },
          ),
          Expanded(child: _buildModulesList(favorites, visibleModules)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<ModulesProvider>();

    if (widget.embedded) {
      // Onglet de la barre principale : pas de NavigationBar propre, celle de
      // MainScreen reste visible. Le titre d'AppBar evite de dupliquer le
      // libelle de l'onglet.
      return Scaffold(
        appBar: AppBar(
          title: Text(
            _showFavoritesOnly ? 'Mes favoris' : 'Catalogue des modules',
          ),
          actions: _buildActions(favorites),
        ),
        body: _buildBody(favorites, showCatalogueHeading: false),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Modules' : 'Favoris'),
        actions: [
          ..._buildActions(favorites),
          // Defi TP04 : renvoyer le nombre de favoris a l'appelant.
          TextButton(
            onPressed: () {
              Navigator.pop<int>(context, favorites.favoritesCount);
            },
            child: const Text('Terminer'),
          ),
        ],
      ),
      body: _buildBody(favorites, showCatalogueHeading: true),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Modules',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoris',
          ),
        ],
      ),
    );
  }
}
