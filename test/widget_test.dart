import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eniad_student_app/providers/modules_provider.dart';
import 'package:eniad_student_app/screens/main_screen.dart';

void main() {
  testWidgets('App smoke test: profile screen renders', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ModulesProvider(),
        child: const MaterialApp(home: MainScreen()),
      ),
    );

    // L'application ouvre directement sur le profil.
    expect(find.text('ENIAD Student App'), findsOneWidget);
    expect(find.text('Sara El Amrani'), findsWidgets);

    // Une seule barre de navigation : Profil / Modules (livre) / Favoris.
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profil'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Modules'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Favoris'),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);

    // Aucun bouton « Catalogue des modules » sur le profil : l'acces au
    // catalogue passe par l'onglet Modules de la barre de navigation.
    expect(find.text('Catalogue des modules'), findsNothing);
  });
}
