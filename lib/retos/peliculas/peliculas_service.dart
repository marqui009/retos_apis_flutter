import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import 'pelicula.dart';

class PeliculasService {
  final http.Client _client;
  final String tmdbApiKey;

  PeliculasService({http.Client? client, this.tmdbApiKey = ''})
      : _client = client ?? http.Client();

  static const Map<String, ({int tmdbGenreId, String itunesTerm})> animos = {
    'Acción': (tmdbGenreId: 28, itunesTerm: 'action movie'),
    'Comedia': (tmdbGenreId: 35, itunesTerm: 'comedy movie'),
    'Ciencia Ficción': (tmdbGenreId: 878, itunesTerm: 'sci-fi movie'),
    'Drama': (tmdbGenreId: 18, itunesTerm: 'drama movie'),
    'Animación': (tmdbGenreId: 16, itunesTerm: 'animation movie'),
  };

  Future<List<Pelicula>> obtenerPorAnimo(String animo) async {
    final config = animos[animo] ?? animos['Acción']!;

    if (tmdbApiKey.trim().isNotEmpty) {
      final uri = Uri.https('api.themoviedb.org', '/3/discover/movie', {
        'api_key': tmdbApiKey.trim(),
        'language': 'es-MX',
        'sort_by': 'popularity.desc',
        'with_genres': '${config.tmdbGenreId}',
      });
      final res = await _client.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final lista = (data['results'] as List<dynamic>? ?? const []);
        return lista
            .map(
              (e) => Pelicula.fromTmdbJson(e as Map<String, dynamic>, animo),
            )
            .toList();
      }
    }

    // API pública sin clave (iTunes Search API) como respaldo inmediato.
    final uri = Uri.https('itunes.apple.com', '/search', {
      'media': 'movie',
      'entity': 'movie',
      'term': config.itunesTerm,
      'limit': '15',
      'country': 'MX',
    });
    final res = await _client.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Error al consultar películas (${res.statusCode})');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>? ?? const []);
    return results
        .map((e) => Pelicula.fromItunesJson(e as Map<String, dynamic>, animo))
        .toList();
  }

  Pelicula elegirAlAzar(List<Pelicula> lista, {Random? random}) {
    final r = random ?? Random();
    return lista[r.nextInt(lista.length)];
  }
}
