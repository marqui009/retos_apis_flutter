import 'dart:convert';

import 'package:http/http.dart' as http;

class CotizacionCrypto {
  final String id;
  final String nombre;
  final String simbolo;
  final double precioUsd;
  final double cambio24h;

  const CotizacionCrypto({
    required this.id,
    required this.nombre,
    required this.simbolo,
    required this.precioUsd,
    required this.cambio24h,
  });

  /// Calcula cuántas fracciones de la criptomoneda se compran con [montoUsd].
  double fraccionesPorUsd(double montoUsd) {
    if (montoUsd <= 0 || precioUsd <= 0) return 0;
    return montoUsd / precioUsd;
  }
}

class CryptoService {
  final http.Client _client;

  CryptoService({http.Client? client}) : _client = client ?? http.Client();

  static final Uri endpointCoinGecko = Uri.https(
    'api.coingecko.com',
    '/api/v3/simple/price',
    {
      'ids': 'bitcoin,ethereum,solana',
      'vs_currencies': 'usd',
      'include_24hr_change': 'true',
    },
  );

  static List<CotizacionCrypto> parsearCoinGecko(Map<String, dynamic> json) {
    const catalogo = [
      ('bitcoin', 'Bitcoin', 'BTC'),
      ('ethereum', 'Ethereum', 'ETH'),
      ('solana', 'Solana', 'SOL'),
    ];
    return [
      for (final (id, nombre, simbolo) in catalogo)
        if (json[id] is Map<String, dynamic>)
          CotizacionCrypto(
            id: id,
            nombre: nombre,
            simbolo: simbolo,
            precioUsd:
                (((json[id] as Map<String, dynamic>)['usd'] as num?) ?? 0)
                    .toDouble(),
            cambio24h:
                (((json[id] as Map<String, dynamic>)['usd_24h_change']
                            as num?) ??
                        0)
                    .toDouble(),
          ),
    ];
  }

  Future<List<CotizacionCrypto>> obtenerPrecios() async {
    final res = await _client.get(endpointCoinGecko);
    if (res.statusCode != 200) {
      throw Exception('Error consultando CoinGecko (${res.statusCode})');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return parsearCoinGecko(data);
  }
}
