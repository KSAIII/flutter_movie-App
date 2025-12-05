import 'package:flutter/material.dart';
import 'package:movie_app/api/omdb_service.dart';

class MovieDetailScreen extends StatefulWidget {
  final String imdbId;
  final String titlePreview;

  const MovieDetailScreen({
    super.key,
    required this.imdbId,
    required this.titlePreview,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  Map<String, dynamic>? _movie;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetails();  // FIXED: moved outside super()
  }

  Future<void> _loadDetails() async {
    try {
      final data = await getMovieDetailsById(widget.imdbId);
      setState(() {
        _movie = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load details';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _movie?['Title'] ?? widget.titlePreview;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.red[800],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_movie!['Poster'] != null &&
                          _movie!['Poster'] != 'N/A') // FIXED key capitalization
                        Center(
                          child: ClipRect(
                            child: Image.network(
                              _movie!['Poster'], // FIXED
                              height: 300,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                      const SizedBox(height: 16),

                      Text(
                        '${_movie!['Title']} (${_movie!['Year']})',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text('Genre: ${_movie!['Genre'] ?? '-'}'),
                      Text('Runtime: ${_movie!['Runtime'] ?? '-'}'),
                      Text('IMDb Rating: ${_movie!['imdbRating'] ?? '-'}'),

                      const SizedBox(height: 16),

                      const Text(
                        'Plot',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(_movie!['Plot'] ?? 'No plot available'), // FIXED
                    ],
                  ),
                ),
    );
  }
}
