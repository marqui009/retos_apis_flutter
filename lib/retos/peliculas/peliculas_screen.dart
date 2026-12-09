import 'package:flutter/material.dart';

import 'pelicula.dart';
import 'peliculas_service.dart';

class PeliculasScreen extends StatefulWidget {
  const PeliculasScreen({super.key});

  @override
  State<PeliculasScreen> createState() => _PeliculasScreenState();
}

class _PeliculasScreenState extends State<PeliculasScreen> {
  final _service = PeliculasService(
    tmdbApiKey: const String.fromEnvironment('TMDB_API_KEY'),
  );
  String _animo = 'Acción';
  List<Pelicula> _peliculas = [];
  Pelicula? _destacada;
  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final lista = await _service.obtenerPorAnimo(_animo);
      if (!mounted) return;
      setState(() {
        _peliculas = lista;
        _destacada = lista.isNotEmpty ? _service.elegirAlAzar(lista) : null;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudieron cargar películas: $e';
        _cargando = false;
      });
    }
  }

  void _sorprenderme() {
    if (_peliculas.isEmpty) return;
    setState(() => _destacada = _service.elegirAlAzar(_peliculas));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '¿Qué estado de ánimo tienes hoy?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final animo in PeliculasService.animos.keys)
              ChoiceChip(
                label: Text(animo),
                selected: _animo == animo,
                onSelected: (_) {
                  setState(() => _animo = animo);
                  _cargar();
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _cargando ? null : _sorprenderme,
          icon: const Icon(Icons.casino),
          label: const Text('Recomendar otra al azar'),
        ),
        const SizedBox(height: 16),
        if (_cargando)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_error != null)
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!),
            ),
          )
        else if (_destacada != null)
          _TarjetaPelicula(pelicula: _destacada!, esDestacada: true),
        if (!_cargando && _peliculas.length > 1) ...[
          const SizedBox(height: 20),
          Text(
            'Más sugerencias de $_animo',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          for (final p in _peliculas.take(6))
            _TarjetaPelicula(pelicula: p, esDestacada: false),
        ],
      ],
    );
  }
}

class _TarjetaPelicula extends StatelessWidget {
  final Pelicula pelicula;
  final bool esDestacada;

  const _TarjetaPelicula({required this.pelicula, required this.esDestacada});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (esDestacada && pelicula.posterUrl.isNotEmpty)
            SizedBox(
              height: 240,
              width: double.infinity,
              child: Image.network(
                pelicula.posterUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(Icons.movie, size: 64),
                ),
              ),
            ),
          ListTile(
            leading: (!esDestacada && pelicula.posterUrl.isNotEmpty)
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      pelicula.posterUrl,
                      width: 48,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(Icons.movie),
                    ),
                  )
                : null,
            title: Text(
              pelicula.titulo,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${pelicula.anio} · ⭐ ${pelicula.calificacion.toStringAsFixed(1)}'),
          ),
          if (esDestacada)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                pelicula.sinopsis,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
