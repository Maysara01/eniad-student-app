import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/teaching_module.dart';
import '../providers/modules_provider.dart';

/// Formulaire d'ajout et de modification d'un module (TP07).
///
/// Sans [module], le formulaire est vide (ajout). Avec un module, les champs
/// sont pre-remplis et le code est verrouille (modification).
class ModuleFormScreen extends StatefulWidget {
  final TeachingModule? module;
  const ModuleFormScreen({super.key, this.module});

  @override
  State<ModuleFormScreen> createState() => _ModuleFormScreenState();
}

class _ModuleFormScreenState extends State<ModuleFormScreen> {
  final _key = GlobalKey<FormState>();
  String code = '', titre = '', filiere = '', description = '';
  int heures = 0;

  Widget champ(
    String label,
    String? valeur,
    ValueChanged<String> garder, {
    bool fixe = false,
    bool nombre = false,
    bool identifiant = false,
  }) {
    return TextFormField(
      initialValue: valeur ?? '',
      readOnly: fixe,
      decoration: InputDecoration(labelText: label),
      keyboardType: nombre ? TextInputType.number : TextInputType.text,
      validator: (v) {
        final s = (v ?? '').trim();
        if (s.isEmpty) return 'Champ obligatoire';
        if (nombre && (int.tryParse(s) ?? 0) <= 0) {
          return 'Saisir un entier positif';
        }
        if (identifiant && !fixe) {
          // Defi TP07 : code impose sous la forme M suivie de deux chiffres.
          if (!RegExp(r'^M\d{2}$').hasMatch(s.toUpperCase())) {
            return 'Format attendu : M suivi de 2 chiffres';
          }
          // Le controle des doublons se fait apres passage en majuscules.
          if (context.read<ModulesProvider>().codeExists(s.toUpperCase())) {
            return 'Ce code existe dans le catalogue';
          }
        }
        return null;
      },
      onSaved: (v) => garder(v!.trim()),
    );
  }

  void enregistrer() {
    final form = _key.currentState!;
    if (!form.validate()) return;
    form.save();
    final m = TeachingModule(
      code: code,
      titre: titre,
      filiere: filiere,
      description: description,
      volumeHeures: heures,
    );
    final p = context.read<ModulesProvider>();
    if (widget.module == null) {
      p.addModuleLocal(m);
    } else {
      p.updateModuleLocal(m);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    return Scaffold(
      appBar: AppBar(title: Text(m == null ? 'Ajouter' : 'Modifier')),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            champ(
              'Code',
              m?.code,
              (s) => code = s.toUpperCase(),
              fixe: m != null,
              identifiant: true,
            ),
            champ('Titre', m?.titre, (s) => titre = s),
            champ('Filiere', m?.filiere, (s) => filiere = s.toUpperCase()),
            champ('Description', m?.description, (s) => description = s),
            champ(
              'Volume horaire',
              m?.volumeHeures.toString(),
              (s) => heures = int.parse(s),
              nombre: true,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: enregistrer,
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
