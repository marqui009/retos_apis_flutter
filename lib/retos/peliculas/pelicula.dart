class Pelicula {
  final String titulo;
  final String anio;
  final String sinopsis;
  final double calificacion;
  final String posterUrl;
  final String animo;

  const Pelicula({
    required this.titulo,
    required this.anio,
    required this.sinopsis,
    required this.calificacion,
    required this.posterUrl,
    required this.animo,
  });

  factory Pelicula.fromTmdbJson(Map<String, dynamic> json, String animo) {
    final fecha = (json['release_date'] as String?) ?? '';
    final posterPath = json['poster_path'] as String?;
    return Pelicula(
      titulo: (json['title'] as String?) ?? 'Sin título',
      anio: fecha.length >= 4 ? fecha.substring(0, 4) : 'N/A',
      sinopsis: ((json['overview'] as String?) ?? '').isEmpty
          ? 'Sin sinopsis disponible.'
          : json['overview'] as String,
      calificacion: ((json['vote_average'] as num?) ?? 0).toDouble(),
      posterUrl: posterPath != null
          ? 'https://image.tmdb.org/t/p/w500$posterPath'
          : '',
      animo: animo,
    );
  }

  factory Pelicula.fromOmdbJson(Map<String, dynamic> json, String animo) {
    final poster = (json['Poster'] as String?) ?? '';
    return Pelicula(
      titulo: (json['Title'] as String?) ?? 'Sin título',
      anio: (json['Year'] as String?) ?? 'N/A',
      sinopsis: (json['Plot'] as String?) ?? 'Sin sinopsis disponible.',
      calificacion: double.tryParse((json['imdbRating'] as String?) ?? '') ?? 0,
      posterUrl: poster == 'N/A' ? '' : poster,
      animo: animo,
    );
  }

  factory Pelicula.fromItunesJson(Map<String, dynamic> json, String animo) {
    final fecha = (json['releaseDate'] as String?) ?? '';
    final artwork = ((json['artworkUrl100'] as String?) ?? '')
        .replaceAll('100x100bb', '400x400bb');
    return Pelicula(
      titulo: (json['trackName'] as String?) ?? 'Sin título',
      anio: fecha.length >= 4 ? fecha.substring(0, 4) : 'N/A',
      sinopsis: (json['longDescription'] as String?) ??
          (json['shortDescription'] as String?) ??
          'Sin sinopsis disponible.',
      calificacion: 8.0,
      posterUrl: artwork,
      animo: animo,
    );
  }
}
