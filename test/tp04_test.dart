import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eniad_student_app/models/teaching_module.dart';
import 'package:eniad_student_app/providers/modules_provider.dart';
import 'package:eniad_student_app/screens/home_screen.dart';
import 'package:eniad_student_app/screens/main_screen.dart';
import 'package:eniad_student_app/screens/module_detail_screen.dart';
import 'package:eniad_student_app/screens/modules_screen.dart';

// Catalogue renvoye par le serveur, injecte dans le Provider : les tests
// widget n'ont pas acces au reseau.
const _catalogue = [
  TeachingModule(
    code: 'M01',
    titre: 'Flutter',
    filiere: 'GINF',
    description: 'Applications mobiles multiplateformes.',
    volumeHeures: 39,
  ),
  TeachingModule(
    code: 'M02',
    titre: 'Machine Learning',
    filiere: 'IA',
    description: 'Introduction aux modeles predictifs.',
    volumeHeures: 42,
  ),
  TeachingModule(
    code: 'M03',
    titre: 'Reseaux',
    filiere: 'IRSI',
    description: 'Reseaux et protocoles de communication.',
    volumeHeures: 36,
  ),
  TeachingModule(
    code: 'M04',
    titre: 'Bases de donnees',
    filiere: 'GINF',
    description: 'Modelisation et interrogation des donnees.',
    volumeHeures: 40,
  ),
];

Widget wrap(Widget child) => ChangeNotifierProvider(
  create: (_) => ModulesProvider()..modules = [..._catalogue],
  child: MaterialApp(home: child),
);

Future<void> openFlutter(WidgetTester tester) async {
  await tester.tap(find.text('Flutter'));
  await tester.pumpAndSettle();
}

void main() {
  group('TP04 - catalogue et navigation', () {
    testWidgets('scenario 1: ouvrir le catalogue depuis le profil', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const MainScreen()));

      // Le profil n'a plus de bouton catalogue : on passe par l'onglet
      // Modules de la barre de navigation principale.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Modules'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ModulesScreen), findsOneWidget);
      expect(find.text('Catalogue des modules'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Machine Learning'), findsOneWidget);
      expect(find.text('Reseaux'), findsOneWidget);
      expect(find.text('Bases de donnees'), findsOneWidget);

      // La meme barre de navigation reste visible : retour au profil
      // via l'onglet Profil, sans nouvelle barre.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Profil'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('ENIAD Student App'), findsOneWidget);
    });

    testWidgets('scenario 2 + 3: detail puis retour sans enregistrer', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const MainScreen()));
      await tester.tap(find.text('Modules'));
      await tester.pumpAndSettle();

      await openFlutter(tester);

      expect(find.byType(ModuleDetailScreen), findsOneWidget);
      expect(find.text('Code : M01'), findsOneWidget);
      expect(find.text('Filiere : GINF'), findsOneWidget);
      expect(find.text('Volume : 39 h'), findsOneWidget);
      expect(
        find.text('Applications mobiles multiplateformes.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Retour sans enregistrer'));
      await tester.pumpAndSettle();

      // Aucun favori ajoute.
      expect(find.byType(SnackBar), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Favoris'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Aucun favori'), findsOneWidget);
      expect(find.text('0 favori(s)'), findsOneWidget);
    });

    testWidgets('scenario 4 + 5: ajouter un favori et voir Favoris', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const MainScreen()));
      await tester.tap(find.text('Modules'));
      await tester.pumpAndSettle();

      await openFlutter(tester);
      await tester.tap(find.text('Ajouter aux favoris'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Favoris'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 favori(s)'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Machine Learning'), findsNothing);
      expect(find.text('Reseaux'), findsNothing);
      expect(find.text('Bases de donnees'), findsNothing);
    });

    testWidgets('scenario 6 + 7: retirer un favori depuis Favoris', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const MainScreen()));
      await tester.tap(find.text('Modules'));
      await tester.pumpAndSettle();

      // Ajouter Flutter.
      await openFlutter(tester);
      await tester.tap(find.text('Ajouter aux favoris'));
      await tester.pumpAndSettle();

      // Laisser expirer le SnackBar d'ajout avant la suite.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Favoris'),
        ),
      );
      await tester.pumpAndSettle();

      // Ouvrir Flutter depuis Favoris, puis retirer.
      await openFlutter(tester);
      expect(find.text('Retirer des favoris'), findsOneWidget);
      await tester.tap(find.text('Retirer des favoris'));
      await tester.pumpAndSettle();

      expect(find.text('Aucun favori'), findsOneWidget);

      // Laisser expirer le SnackBar avant de changer d'onglet.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Modules : les quatre modules sont toujours presents.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Modules'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Machine Learning'), findsOneWidget);
      expect(find.text('Reseaux'), findsOneWidget);
      expect(find.text('Bases de donnees'), findsOneWidget);
    });
  });

  group('TP04 - travail de consolidation', () {
    testWidgets('code du module affiche + favori distingue', (tester) async {
      await tester.pumpWidget(wrap(const ModulesScreen()));

      expect(find.textContaining('M01'), findsOneWidget);

      await openFlutter(tester);
      await tester.tap(find.text('Ajouter aux favoris'));
      await tester.pumpAndSettle();

      // La carte du module favori est visuellement distinguee.
      final card = tester.widget<Card>(
        find.ancestor(of: find.text('Flutter'), matching: find.byType(Card)),
      );
      expect(card.color, isNotNull);
      expect(find.byIcon(Icons.favorite), findsWidgets);
    });

    testWidgets('nombre de favoris dans l AppBar', (tester) async {
      await tester.pumpWidget(wrap(const ModulesScreen()));

      await openFlutter(tester);
      await tester.tap(find.text('Ajouter aux favoris'));
      await tester.pumpAndSettle();

      final appBar = tester.widget<AppBar>(find.byType(AppBar).last);
      expect(appBar.actions, isNotEmpty);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('description dans une Card, portrait et paysage', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(ModuleDetailScreen(module: _catalogue.first)),
      );

      expect(
        find.descendant(
          of: find.byType(Card),
          matching: find.text('Applications mobiles multiplateformes.'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // Mode paysage.
      tester.view.physicalSize = const Size(1200, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text('Applications mobiles multiplateformes.'),
        findsOneWidget,
      );
    });
  });

  group('TP04 - defi', () {
    testWidgets('le nombre de favoris suit dans la barre principale', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const MainScreen()));

      // Aucun favori au depart : l'onglet Favoris est vide.
      await tester.tap(find.text('Favoris'));
      await tester.pumpAndSettle();
      expect(find.text('Aucun favori'), findsOneWidget);
      expect(find.text('0 favori(s)'), findsOneWidget);

      // Ajouter Flutter depuis l'onglet Modules.
      await tester.tap(find.text('Modules'));
      await tester.pumpAndSettle();
      await openFlutter(tester);
      await tester.tap(find.text('Ajouter aux favoris'));
      await tester.pumpAndSettle();

      // Laisser expirer le SnackBar d'ajout.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // L'onglet Favoris de la barre principale reflete le favori.
      await tester.tap(find.text('Favoris'));
      await tester.pumpAndSettle();

      expect(find.text('1 favori(s)'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
    });

    testWidgets('le bouton retour standard renvoie null', (tester) async {
      int? result = -1;
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ModulesProvider()..modules = [..._catalogue],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    result = await Navigator.push<int>(
                      context,
                      MaterialPageRoute(builder: (_) => const ModulesScreen()),
                    );
                  },
                  child: const Text('ouvrir'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();

      Navigator.of(tester.element(find.byType(ModulesScreen))).pop();
      await tester.pumpAndSettle();

      expect(result, isNull);
    });
  });
}
