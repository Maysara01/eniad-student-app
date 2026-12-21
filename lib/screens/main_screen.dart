import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/modules_provider.dart';
import 'home_screen.dart';
import 'modules_screen.dart';

/// Ecran principal : une seule barre de navigation pour toute l'application
/// (Profil / Modules / Favoris), toujours visible.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final modulesProvider = context.watch<ModulesProvider>();

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          HomeScreen(),
          ModulesScreen(embedded: true),
          ModulesScreen(embedded: true, favoritesOnly: true),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
          const NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Modules',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: modulesProvider.favoritesCount > 0,
              label: Text('${modulesProvider.favoritesCount}'),
              child: const Icon(Icons.favorite_border),
            ),
            selectedIcon: Badge(
              isLabelVisible: modulesProvider.favoritesCount > 0,
              label: Text('${modulesProvider.favoritesCount}'),
              child: const Icon(Icons.favorite),
            ),
            label: 'Favoris',
          ),
        ],
      ),
    );
  }
}
