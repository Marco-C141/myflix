/// Class "Movie" to model each object in the JSON //
class Movie {
  final String id;
  final String title;
  final String originalTitle;
  final String overview;
  final String posterUrl;
  final String director;
  final int releaseYear;
  final int runtimeMinutes;
  final double rating;
  final int numVotes;
  final List<String> genres;

  // Default constructor
  const Movie({
    required this.id,
    required this.title,
    required this.originalTitle,
    required this.overview,
    required this.posterUrl,
    required this.director,
    required this.releaseYear,
    required this.runtimeMinutes,
    required this.rating,
    required this.numVotes,
    required this.genres
  });

  /// Process all attributes from the JSON and handle possible null fields by setting
  /// default values //
  factory Movie.fromJSON(Map<String, dynamic> json) {
    return Movie(
      id : json["imdbId"] as String? ?? "",
      title : json["title"] as String? ?? "Sín titulo",
      originalTitle: json["originalTitle"] as String? ?? "",
      overview: json["overview"] as String? ?? "No hay descripción disponible",
      posterUrl: json["posterUrl"] as String? ?? "",
      director: json["director"] as String? ?? "Desconocido",

      releaseYear: (json["releaseYear"] as num?)?.toInt() ?? 0,
      runtimeMinutes: int.tryParse(json["runtimeMinutes"].toString()) ?? 0,      
      rating: (json["rating"] as num?)?.toDouble() ?? 0.0,
      numVotes: (json["numVotes"] as num?)?.toInt() ?? 0,

      genres: (json["genres"] as List<dynamic>?)
        ?.map((genre) => genre.toString())
        .toList() 
        ?? []
    );
  }
}