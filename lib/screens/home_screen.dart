import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isFavorite = false;
  bool accepted = false;
  bool showDetails = true;
  bool showEmail = true;
  String savedName = 'Sara El Amrani';
  String savedFiliere = 'GINF';
  String savedEmail = 'sara@eniad.ac.ma';
  String message = '';
  int modificationsCount = 0;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: 'Sara El Amrani');
  final filiereController = TextEditingController(text: 'GINF');
  final emailController = TextEditingController(text: 'sara@eniad.ac.ma');

  @override
  void dispose() {
    nameController.dispose();
    filiereController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Widget buildProfilePreview() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(radius: 28, child: Icon(Icons.person)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    savedName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      isFavorite = !isFavorite;
                    });
                  },
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (showDetails) Text('Filiere : $savedFiliere'),
            if (showEmail) ...[
              const SizedBox(height: 8),
              Text('Email : $savedEmail'),
            ],
            const SizedBox(height: 8),
            Text('Nombre de modifications : $modificationsCount'),
            if (message.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(message),
            ],
          ],
        ),
      ),
    );
  }

  Widget buildProfileForm() {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Nom complet',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Nom obligatoire';
              }
              if (value.trim().length < 3) {
                return 'Au moins 3 caracteres';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: filiereController,
            decoration: const InputDecoration(
              labelText: 'Filiere',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Filiere obligatoire';
              }
              if (value.trim().length < 2) {
                return 'Au moins 2 caracteres';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email academique',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email obligatoire';
              }
              if (!value.contains('@')) {
                return 'Email invalide';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  List<Widget> buildControls() {
    return [
      buildProfileForm(),
      const SizedBox(height: 12),
      SwitchListTile(
        title: const Text('Afficher les details'),
        value: showDetails,
        onChanged: (value) {
          setState(() {
            showDetails = value;
          });
        },
      ),
      SwitchListTile(
        title: const Text('Afficher l\'email'),
        value: showEmail,
        onChanged: (value) {
          setState(() {
            showEmail = value;
          });
        },
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Je confirme les informations saisies'),
        value: accepted,
        onChanged: (value) {
          setState(() {
            accepted = value ?? false;
          });
        },
      ),
      FilledButton.icon(
        onPressed: saveProfile,
        icon: const Icon(Icons.save),
        label: const Text('Enregistrer'),
      ),
    ];
  }

  void saveProfile() {
    final isValid = formKey.currentState?.validate() ?? false;

    if (!isValid) {
      return;
    }

    if (!accepted) {
      setState(() {
        message = 'Veuillez confirmer les informations.';
      });
      return;
    }

    setState(() {
      savedName = nameController.text.trim();
      savedFiliere = filiereController.text.trim();
      savedEmail = emailController.text.trim();
      modificationsCount++;
      message = 'Profil mis a jour avec succes.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ENIAD Student App')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Le catalogue s'ouvre depuis l'onglet Modules de la barre
              // de navigation principale, pas depuis un bouton du profil.
              if (constraints.maxWidth < 700) {
                return ListView(
                  children: [
                    buildProfilePreview(),
                    const SizedBox(height: 20),
                    ...buildControls(),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: buildProfilePreview()),
                  const SizedBox(width: 24),
                  Expanded(child: ListView(children: buildControls())),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
