import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/movie.dart';

class MovieService {
  static const String _jsonPath = "assets/data/movies.json";

  // Returns a Future because file loading is asynchronous
  // This allows us to load movies while we're in the splash screen
  Future<List<Movie>> loadMovies() async {
    try {
      final String jsonString = await rootBundle.loadString(_jsonPath);
      Future.delayed(const Duration(seconds: 2));
      // Decode and turn each json object into a movie
      final List<dynamic> jsonList = json.decode(jsonString);
      final List<Movie> movies = jsonList.map((jsonItem) {
        return Movie.fromJSON(jsonItem);
      }).toList();
      
      return movies;
    } catch (e) {
      print("MovieService Error: Could not load movies. $e");
      return [];
    }
  }
}