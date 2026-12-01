import 'package:flutter/material.dart';

import 'pantallas/inicio.dart';

void main() {
  runApp(const AplicacionTaller());
}

class AplicacionTaller extends StatelessWidget {
  const AplicacionTaller({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taller de motocicletas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6F7),
      ),
      home: const Inicio(),
    );
  }
}
