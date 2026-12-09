/// Construye la URL dinámica para la API pública Cataas (Cats as a Service).
Uri construirUrlCataas({
  String texto = '',
  String filtro = '',
  int? semilla,
}) {
  final limpio = texto.trim();
  final segments = limpio.isEmpty ? ['cat'] : ['cat', 'says', limpio];

  final query = <String, String>{};
  if (limpio.isNotEmpty) {
    query['fontSize'] = '44';
    query['fontColor'] = 'white';
  }
  if (filtro.isNotEmpty) {
    query['filter'] = filtro;
  }
  if (semilla != null) {
    query['t'] = '$semilla';
  }

  return Uri(
    scheme: 'https',
    host: 'cataas.com',
    pathSegments: segments,
    queryParameters: query.isEmpty ? null : query,
  );
}
