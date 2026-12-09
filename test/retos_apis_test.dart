import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:retos_apis_flutter/retos/clima/clima.dart';
import 'package:retos_apis_flutter/retos/crypto/crypto_service.dart';
import 'package:retos_apis_flutter/retos/gatos/cataas_service.dart';
import 'package:retos_apis_flutter/retos/peliculas/pelicula.dart';
import 'package:retos_apis_flutter/retos/peliculas/peliculas_service.dart';

void main() {
  group('Reto 1 · Recomendador de Películas', () {
    test('parsea película desde JSON de TMDB correctamente', () {
      final p = Pelicula.fromTmdbJson({
        'title': 'Inception',
        'release_date': '2010-07-16',
        'overview': 'Sueños dentro de sueños.',
        'vote_average': 8.4,
        'poster_path': '/poster.jpg',
      }, 'Ciencia Ficción');

      expect(p.titulo, 'Inception');
      expect(p.anio, '2010');
      expect(p.calificacion, 8.4);
      expect(p.posterUrl, 'https://image.tmdb.org/t/p/w500/poster.jpg');
    });

    test('parsea película desde JSON de OMDb correctamente', () {
      final p = Pelicula.fromOmdbJson({
        'Title': 'The Matrix',
        'Year': '1999',
        'Plot': 'Un programador descubre la verdad.',
        'imdbRating': '8.7',
        'Poster': 'https://example.com/matrix.jpg',
      }, 'Ciencia Ficción');

      expect(p.titulo, 'The Matrix');
      expect(p.anio, '1999');
      expect(p.calificacion, 8.7);
    });

    test('elegirAlAzar es reproducible con Random con semilla', () {
      final service = PeliculasService();
      const lista = [
        Pelicula(
          titulo: 'A',
          anio: '2020',
          sinopsis: '',
          calificacion: 7,
          posterUrl: '',
          animo: 'Acción',
        ),
        Pelicula(
          titulo: 'B',
          anio: '2021',
          sinopsis: '',
          calificacion: 8,
          posterUrl: '',
          animo: 'Acción',
        ),
      ];
      final a = service.elegirAlAzar(lista, random: Random(1));
      final b = service.elegirAlAzar(lista, random: Random(1));
      expect(a.titulo, b.titulo);
    });
  });

  group('Reto 2 · Generador de Memes de Gatos (Cataas)', () {
    test('sin texto usa /cat y opcionalmente filtro y semilla', () {
      final uri = construirUrlCataas(filtro: 'mono', semilla: 123);
      expect(uri.host, 'cataas.com');
      expect(uri.path, '/cat');
      expect(uri.queryParameters['filter'], 'mono');
      expect(uri.queryParameters['t'], '123');
    });

    test('con texto codifica la frase en /cat/says/... con estilo legible', () {
      final uri = construirUrlCataas(texto: 'Hola Mundo!', filtro: 'negate');
      expect(uri.path, '/cat/says/Hola%20Mundo!');
      expect(uri.queryParameters['fontColor'], 'white');
      expect(uri.queryParameters['filter'], 'negate');
    });
  });

  group('Reto 3 · App del Clima Minimalista', () {
    test('parsea respuesta de OpenWeatherMap y convierte viento m/s a km/h', () {
      final c = ClimaActual.fromOpenWeatherJson({
        'name': 'Dolores Hidalgo',
        'main': {'temp': 22.5, 'feels_like': 21.8, 'humidity': 45},
        'wind': {'speed': 5.0},
        'weather': [
          {'id': 800, 'description': 'cielo claro'},
        ],
      });

      expect(c.ciudad, 'Dolores Hidalgo');
      expect(c.temperaturaC, 22.5);
      expect(c.humedad, 45);
      expect(c.vientoKmh, closeTo(18.0, 0.01));
      expect(c.emoji, '☀️');
    });

    test('parsea respuesta de Open-Meteo correctamente', () {
      final c = ClimaActual.fromOpenMeteoJson('Dolores Hidalgo', {
        'current': {
          'temperature_2m': 24.0,
          'apparent_temperature': 23.5,
          'relative_humidity_2m': 40,
          'wind_speed_10m': 12.3,
          'weather_code': 61,
        },
      });

      expect(c.ciudad, 'Dolores Hidalgo');
      expect(c.temperaturaC, 24.0);
      expect(c.descripcion, 'Lluvia');
      expect(c.emoji, '🌧️');
    });
  });

  group('Reto 4 · Convertidor de Criptomonedas (CoinGecko)', () {
    test('parsea precios de BTC, ETH y SOL desde CoinGecko', () {
      final lista = CryptoService.parsearCoinGecko({
        'bitcoin': {'usd': 100000, 'usd_24h_change': 2.5},
        'ethereum': {'usd': 4000, 'usd_24h_change': -1.2},
        'solana': {'usd': 200, 'usd_24h_change': 5.0},
      });

      expect(lista.length, 3);
      expect(lista[0].simbolo, 'BTC');
      expect(lista[0].fraccionesPorUsd(1000), closeTo(0.01, 1e-9));
      expect(lista[1].fraccionesPorUsd(200), closeTo(0.05, 1e-9));
      expect(lista[2].fraccionesPorUsd(50), closeTo(0.25, 1e-9));
    });

    test('monto negativo o cero devuelve 0 fracciones', () {
      const btc = CotizacionCrypto(
        id: 'bitcoin',
        nombre: 'Bitcoin',
        simbolo: 'BTC',
        precioUsd: 50000,
        cambio24h: 0,
      );
      expect(btc.fraccionesPorUsd(0), 0);
      expect(btc.fraccionesPorUsd(-10), 0);
    });
  });
}
