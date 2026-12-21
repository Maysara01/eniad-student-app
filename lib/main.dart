import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/modules_provider.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ModulesProvider()..loadModules(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MainScreen(),
      ),
    ),
  );
}
