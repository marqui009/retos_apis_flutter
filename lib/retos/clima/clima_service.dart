import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'clima.dart';

class ClimaService {
  final http.Client _client;
  final String openWeatherApiKey;

  ClimaService({http.Client? client, this.openWeatherApiKey = ''})
      : _client = client ?? http.Client();

  Future<ClimaActual> obtenerPorCiudad(String ciudad) async {
    final nombre = ciudad.trim();
    if (nombre.isEmpty) {
      throw Exception('Escribe el nombre de una ciudad.');
    }

    if (openWeatherApiKey.trim().isNotEmpty) {
      final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
        'q': nombre,
        'appid': openWeatherApiKey.trim(),
        'units': 'metric',
        'lang': 'es',
      });
      final res = await _client.get(uri);
      if (res.statusCode == 200) {
        return ClimaActual.fromOpenWeatherJson(
          jsonDecode(res.body) as Map<String, dynamic>,
        );
      }
    }

    // Respaldo gratuito sin API key: Open-Meteo Geocoding + Forecast.
    final geoUri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': nombre,
      'count': '1',
      'language': 'es',
      'format': 'json',
    });
    final geoRes = await _client.get(geoUri);
    if (geoRes.statusCode != 200) {
      throw Exception('Error buscando ciudad (${geoRes.statusCode})');
    }
    final geoData = jsonDecode(geoRes.body) as Map<String, dynamic>;
    final results = (geoData['results'] as List<dynamic>?) ?? const [];
    if (results.isEmpty) {
      throw Exception('No se encontró la ciudad "$nombre".');
    }
    final lugar = results.first as Map<String, dynamic>;
    final lat = (lugar['latitude'] as num).toDouble();
    final lon = (lugar['longitude'] as num).toDouble();
    final nombreEncontrado =
        '${lugar['name']}${lugar['country'] != null ? ', ${lugar['country']}' : ''}';

    return obtenerPorCoordenadas(lat, lon, etiquetaCiudad: nombreEncontrado);
  }

  Future<ClimaActual> obtenerPorCoordenadas(
    double lat,
    double lon, {
    String etiquetaCiudad = 'Mi ubicación',
  }) async {
    if (openWeatherApiKey.trim().isNotEmpty) {
      final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
        'lat': '$lat',
        'lon': '$lon',
        'appid': openWeatherApiKey.trim(),
        'units': 'metric',
        'lang': 'es',
      });
      final res = await _client.get(uri);
      if (res.statusCode == 200) {
        return ClimaActual.fromOpenWeatherJson(
          jsonDecode(res.body) as Map<String, dynamic>,
        );
      }
    }

    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$lat',
      'longitude': '$lon',
      'current':
          'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
    });
    final res = await _client.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Error consultando clima (${res.statusCode})');
    }
    return ClimaActual.fromOpenMeteoJson(
      etiquetaCiudad,
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  Future<ClimaActual> obtenerPorUbicacionActual() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Activa el GPS para consultar el clima local.');
    }
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied ||
        permiso == LocationPermission.deniedForever) {
      throw Exception('Permiso de ubicación denegado.');
    }
    final pos = await Geolocator.getCurrentPosition();
    return obtenerPorCoordenadas(pos.latitude, pos.longitude);
  }
}
