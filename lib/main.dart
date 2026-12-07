import 'package:flutter/material.dart';

import 'screens/produto_lista_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PapelariaApp());
}

class PapelariaApp extends StatelessWidget {
  const PapelariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Papelaria',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const ProdutoListaScreen(),
    );
  }
}
