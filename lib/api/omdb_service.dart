import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie_app/api/omdb_api.dart';

// Search movies by title
Future<List<dynamic>> searchMovies(String query) async {
  final uri = Uri.parse(
    '$omdbBaseUrl/?apikey=$omdbApiKey&s=$query',
  );

  final response = await http.get(uri);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    // OMDb returns results in "Search" array
    if (data['Response'] == 'True' && data['Search'] != null) {
      return data['Search']; // list of movie maps
    } else {
      return [];
    }
  } else {
    throw Exception('Failed to load movies');
  }
}



Future<Map<String, dynamic>> getMovieDetailsById(String imdbID) async {
  final uri = Uri.parse(
    '$omdbBaseUrl/?apikey=$omdbApiKey&i=$imdbID&plot=full',
  );

  final response = await http.get(uri);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data['Response'] == 'True') {
      return data as Map<String, dynamic>;
    } else {
      throw Exception('Movie not found');
    }
  } else {
    throw Exception('Failed to load the details');
  }
}
