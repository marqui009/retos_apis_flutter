import 'package:flutter/material.dart';

import 'retos/clima/clima_screen.dart';
import 'retos/crypto/crypto_screen.dart';
import 'retos/gatos/gatos_screen.dart';
import 'retos/peliculas/peliculas_screen.dart';

void main() => runApp(const RetosApisApp());

class RetosApisApp extends StatelessWidget {
  const RetosApisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Retos APIs en Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const _HomeRetos(),
    );
  }
}

class _HomeRetos extends StatefulWidget {
  const _HomeRetos();

  @override
  State<_HomeRetos> createState() => _HomeRetosState();
}

class _HomeRetosState extends State<_HomeRetos> {
  int _indice = 0;

  static const _titulos = [
    'Reto 1 · Recomendador de Películas',
    'Reto 2 · Memes de Gatos (Cataas)',
    'Reto 3 · Clima Minimalista',
    'Reto 4 · Convertidor Crypto',
  ];

  static const _pantallas = [
    PeliculasScreen(),
    GatosScreen(),
    ClimaScreen(),
    CryptoScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titulos[_indice])),
      body: IndexedStack(index: _indice, children: _pantallas),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.movie_outlined),
            selectedIcon: Icon(Icons.movie),
            label: 'Películas',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'Gatos',
          ),
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny),
            label: 'Clima',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_bitcoin_outlined),
            selectedIcon: Icon(Icons.currency_bitcoin),
            label: 'Crypto',
          ),
        ],
      ),
    );
  }
}
