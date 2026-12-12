import 'package:flutter/material.dart';

import 'screens/login_screen.dart';

// Punto de entrada: inicia Flutter y monta la aplicación principal.
void main() {
  runApp(const AppMozo());
}

// Configura el contenedor global de Flutter y la pantalla inicial.
class AppMozo extends StatelessWidget {
  const AppMozo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App Mozo',
      theme: ThemeData(
        useMaterial3: true,
      ),
      // El flujo comienza en el inicio de sesión.
      home: const LoginScreen(),
      
    );
  }
}