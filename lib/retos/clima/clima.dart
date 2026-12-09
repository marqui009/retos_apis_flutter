class ClimaActual {
  final String ciudad;
  final double temperaturaC;
  final double sensacionC;
  final int humedad;
  final double vientoKmh;
  final String descripcion;
  final String emoji;

  const ClimaActual({
    required this.ciudad,
    required this.temperaturaC,
    required this.sensacionC,
    required this.humedad,
    required this.vientoKmh,
    required this.descripcion,
    required this.emoji,
  });

  factory ClimaActual.fromOpenWeatherJson(Map<String, dynamic> json) {
    final main = (json['main'] as Map<String, dynamic>?) ?? const {};
    final wind = (json['wind'] as Map<String, dynamic>?) ?? const {};
    final weatherList = (json['weather'] as List<dynamic>?) ?? const [];
    final firstWeather = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : const <String, dynamic>{};
    final desc = (firstWeather['description'] as String?) ?? 'Despejado';
    final id = (firstWeather['id'] as int?) ?? 800;

    return ClimaActual(
      ciudad: (json['name'] as String?) ?? 'Ciudad',
      temperaturaC: ((main['temp'] as num?) ?? 0).toDouble(),
      sensacionC: ((main['feels_like'] as num?) ?? 0).toDouble(),
      humedad: ((main['humidity'] as num?) ?? 0).toInt(),
      vientoKmh: (((wind['speed'] as num?) ?? 0).toDouble()) * 3.6,
      descripcion: desc,
      emoji: _emojiPorCodigoOwm(id),
    );
  }

  factory ClimaActual.fromOpenMeteoJson(
    String ciudad,
    Map<String, dynamic> json,
  ) {
    final current = (json['current'] as Map<String, dynamic>?) ?? const {};
    final code = ((current['weather_code'] as num?) ?? 0).toInt();
    final (desc, emoji) = _infoPorCodigoWmo(code);
    return ClimaActual(
      ciudad: ciudad,
      temperaturaC: ((current['temperature_2m'] as num?) ?? 0).toDouble(),
      sensacionC: ((current['apparent_temperature'] as num?) ?? 0).toDouble(),
      humedad: ((current['relative_humidity_2m'] as num?) ?? 0).toInt(),
      vientoKmh: ((current['wind_speed_10m'] as num?) ?? 0).toDouble(),
      descripcion: desc,
      emoji: emoji,
    );
  }

  static String _emojiPorCodigoOwm(int id) {
    if (id >= 200 && id < 300) return '⛈️';
    if (id >= 300 && id < 600) return '🌧️';
    if (id >= 600 && id < 700) return '❄️';
    if (id >= 700 && id < 800) return '🌫️';
    if (id == 800) return '☀️';
    return '⛅';
  }

  static (String, String) _infoPorCodigoWmo(int code) {
    if (code == 0) return ('Cielo despejado', '☀️');
    if (code <= 3) return ('Parcialmente nublado', '⛅');
    if (code <= 48) return ('Neblina', '🌫️');
    if (code <= 67) return ('Lluvia', '🌧️');
    if (code <= 77) return ('Nieve', '❄️');
    if (code <= 82) return ('Chubascos', '🌦️');
    return ('Tormenta eléctrica', '⛈️');
  }
}
