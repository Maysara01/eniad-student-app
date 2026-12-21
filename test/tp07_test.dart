import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eniad_student_app/models/teaching_module.dart';
import 'package:eniad_student_app/providers/modules_provider.dart';
import 'package:eniad_student_app/screens/main_screen.dart';
import 'package:eniad_student_app/screens/module_detail_screen.dart';
import 'package:eniad_student_app/screens/module_form_screen.dart';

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

Future<void> ouvrirOnglet(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> saisir(WidgetTester tester, String label, String texte) async {
  final champ = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(champ);
  await tester.enterText(champ, texte);
}

Future<void> validerFormulaire(WidgetTester tester) async {
  final bouton = find.widgetWithText(FilledButton, 'Enregistrer');
  await tester.ensureVisible(bouton);
  await tester.tap(bouton);
  await tester.pumpAndSettle();
}

Future<void> ouvrirMenu(WidgetTester tester, String titre) async {
  await tester.tap(
    find.descendant(
      of: find.widgetWithText(Card, titre),
      matching: find.byType(PopupMenuButton<String>),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('TP07 - provider', () {
    test('operations CRUD locales et favoris', () {
      final p = ModulesProvider();
      const m05 = TeachingModule(
        code: 'M05',
        titre: 'Developpement Web',
        filiere: 'GINF',
        description: 'Creation de sites web',
        volumeHeures: 30,
      );

      expect(p.modules, isEmpty);
      expect(p.codeExists('M05'), isFalse);

      p.addModuleLocal(m05);
      expect(p.modules.length, 1);
      expect(p.codeExists('M05'), isTrue);
      expect(() => p.addModuleLocal(m05), throwsArgumentError);

      p.toggleFavorite('M05');
      expect(p.favoritesCount, 1);

      // Update : meme code, meme position, nouveau volume.
      p.updateModuleLocal(
        const TeachingModule(
          code: 'M05',
          titre: 'Developpement Web',
          filiere: 'GINF',
          description: 'Creation de sites web',
          volumeHeures: 36,
        ),
      );
      expect(p.modules.length, 1);
      expect(p.modules.single.volumeHeures, 36);

      // Delete : le module et son favori disparaissent.
      p.deleteModuleLocal('M05');
      expect(p.modules, isEmpty);
      expect(p.codeExists('M05'), isFalse);
      expect(p.favoritesCount, 0);
    });
  });

  group('TP07 - formulaire', () {
    testWidgets('formulaire vide : erreurs affichees et formulaire maintenu', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const MainScreen()));
      await ouvrirOnglet(tester, 'Modules');

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      expect(find.byType(ModuleFormScreen), findsOneWidget);

      await validerFormulaire(tester);

      expect(find.text('Champ obligatoire'), findsNWidgets(5));
      expect(find.byType(ModuleFormScreen), findsOneWidget);
    });

    testWidgets('code deja utilise, format du code et volume refuses', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const MainScreen()));
      await ouvrirOnglet(tester, 'Modules');
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // m01 existe deja (M01) et le volume doit etre strictement positif.
      await saisir(tester, 'Code', 'm01');
      await saisir(tester, 'Titre', 'Test');
      await saisir(tester, 'Filiere', 'GINF');
      await saisir(tester, 'Description', 'Test');
      await saisir(tester, 'Volume horaire', '0');
      await validerFormulaire(tester);

      expect(find.text('Ce code existe dans le catalogue'), findsOneWidget);
      expect(find.text('Saisir un entier positif'), findsOneWidget);
      expect(find.byType(ModuleFormScreen), findsOneWidget);

      // Defi : le code doit etre M suivi de deux chiffres.
      await saisir(tester, 'Code', 'M005');
      await saisir(tester, 'Volume horaire', '30');
      await validerFormulaire(tester);

      expect(
        find.text('Format attendu : M suivi de 2 chiffres'),
        findsOneWidget,
      );
      expect(find.text('Saisir un entier positif'), findsNothing);
      expect(find.byType(ModuleFormScreen), findsOneWidget);
    });
  });

  group('TP07 - cycle complet', () {
    testWidgets('ajout, favori, modification puis suppression', (tester) async {
      await tester.pumpWidget(wrap(const MainScreen()));
      await ouvrirOnglet(tester, 'Modules');

      // Temoin : Flutter (M01) devient favori.
      await tester.tap(find.text('Flutter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajouter aux favoris'));
      await tester.pumpAndSettle();

      // Ajout de M05 par le formulaire.
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await saisir(tester, 'Code', 'm05');
      await saisir(tester, 'Titre', 'Developpement Web');
      await saisir(tester, 'Filiere', 'ginf');
      await saisir(tester, 'Description', 'Creation de sites web');
      await saisir(tester, 'Volume horaire', '30');
      await validerFormulaire(tester);

      expect(find.byType(ModuleFormScreen), findsNothing);
      expect(find.text('Developpement Web'), findsOneWidget);
      expect(find.textContaining('M05 - GINF - 30 h'), findsOneWidget);
      // 5 modules + la carte de synthese des favoris.
      expect(find.byType(Card), findsNWidgets(6));

      // Detail de la cinquieme carte puis ajout aux favoris.
      await tester.tap(find.text('Developpement Web'));
      await tester.pumpAndSettle();
      expect(find.byType(ModuleDetailScreen), findsOneWidget);
      expect(find.text('Code : M05'), findsOneWidget);
      expect(find.text('Filiere : GINF'), findsOneWidget);
      expect(find.text('Volume : 30 h'), findsOneWidget);
      expect(find.text('Creation de sites web'), findsOneWidget);
      await tester.tap(find.text('Ajouter aux favoris'));
      await tester.pumpAndSettle();

      // Les deux onglets partagent le meme provider.
      await ouvrirOnglet(tester, 'Favoris');
      expect(find.text('2 favori(s)'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Developpement Web'), findsOneWidget);

      // Modification depuis Favoris : code verrouille, 30 h -> 36 h.
      await ouvrirMenu(tester, 'Developpement Web');
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      final champCode = tester.widget<TextField>(
        find.descendant(
          of: find.widgetWithText(TextFormField, 'Code'),
          matching: find.byType(TextField),
        ),
      );
      expect(champCode.readOnly, isTrue);
      await saisir(tester, 'Volume horaire', '36');
      await validerFormulaire(tester);

      expect(find.textContaining('M05 - GINF - 36 h'), findsOneWidget);
      await tester.tap(find.text('Developpement Web'));
      await tester.pumpAndSettle();
      expect(find.text('Volume : 36 h'), findsOneWidget);
      await tester.tap(find.text('Retour sans enregistrer'));
      await tester.pumpAndSettle();

      // Suppression annulee : rien ne change.
      await ouvrirMenu(tester, 'Developpement Web');
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(find.text('Supprimer ce module ?'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text('2 favori(s)'), findsOneWidget);
      expect(find.text('Developpement Web'), findsOneWidget);

      // Suppression confirmee : disparait des deux onglets, compteur -1.
      await ouvrirMenu(tester, 'Developpement Web');
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
      await tester.pumpAndSettle();

      expect(find.text('1 favori(s)'), findsOneWidget);
      expect(find.text('Developpement Web'), findsNothing);

      await ouvrirOnglet(tester, 'Modules');
      expect(find.text('Developpement Web'), findsNothing);
      // 4 modules + la carte de synthese.
      expect(find.byType(Card), findsNWidgets(5));
    });
  });
}
