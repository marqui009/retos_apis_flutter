import 'package:flutter/material.dart';

import 'cataas_service.dart';

class GatosScreen extends StatefulWidget {
  const GatosScreen({super.key});

  @override
  State<GatosScreen> createState() => _GatosScreenState();
}

class _GatosScreenState extends State<GatosScreen> {
  final _textoController = TextEditingController(text: 'Cuando pasa flutter test');
  String _filtro = '';
  int _semilla = DateTime.now().millisecondsSinceEpoch;

  static const _filtros = <String, String>{
    'Normal': '',
    'Blanco y negro': 'mono',
    'Negativo': 'negate',
  };

  @override
  void dispose() {
    _textoController.dispose();
    super.dispose();
  }

  void _generar() {
    setState(() => _semilla = DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Widget build(BuildContext context) {
    final url = construirUrlCataas(
      texto: _textoController.text,
      filtro: _filtro,
      semilla: _semilla,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _textoController,
          decoration: const InputDecoration(
            labelText: 'Frase para el meme',
            hintText: 'Ej: ¡Viernes de código limpio!',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.text_fields),
          ),
          onSubmitted: (_) => _generar(),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final entry in _filtros.entries)
              ChoiceChip(
                label: Text(entry.key),
                selected: _filtro == entry.value,
                onSelected: (_) {
                  setState(() {
                    _filtro = entry.value;
                    _semilla = DateTime.now().millisecondsSinceEpoch;
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _generar,
          icon: const Icon(Icons.pets),
          label: const Text('Generar nuevo meme de gato'),
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 320,
            child: Image.network(
              url.toString(),
              key: ValueKey(url.toString()),
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (_, _, _) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No se pudo cargar el gato desde Cataas. Intenta de nuevo.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'URL generada: $url',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
