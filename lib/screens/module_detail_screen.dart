import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/teaching_module.dart';
import '../providers/modules_provider.dart';

class ModuleDetailScreen extends StatelessWidget {
  final TeachingModule module;

  const ModuleDetailScreen({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    // TP05 : l'etat favori vient du Provider partage, plus d'un bool recu.
    final isFavorite = context.watch<ModulesProvider>().isFavorite(module.code);

    return Scaffold(
      appBar: AppBar(title: Text(module.titre)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final minHeight = (constraints.maxHeight - 40).clamp(
              0.0,
              double.infinity,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.menu_book, size: 64),
                      const SizedBox(height: 18),
                      Text(
                        module.titre,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Code : ${module.code}'),
                      Text('Filiere : ${module.filiere}'),
                      Text('Volume : ${module.volumeHeures} h'),
                      const SizedBox(height: 18),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(module.description),
                        ),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        // TP05 : basculer le favori dans le Provider puis
                        // fermer la route sans renvoyer de booleen.
                        onPressed: () {
                          context.read<ModulesProvider>().toggleFavorite(
                            module.code,
                          );
                          Navigator.pop(context);
                        },
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                        ),
                        label: Text(
                          isFavorite
                              ? 'Retirer des favoris'
                              : 'Ajouter aux favoris',
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Retour sans enregistrer'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
