import 'package:flutter/material.dart';
import 'package:movie_app/api/omdb_service.dart';
import 'package:movie_app/screens/moviedetail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _movies = [];
  bool _isLoading = false;
  Set<String> _favouriteIds = {};
  bool _showOnlyFavourites = false;

  // load favourites from local storage
  Future<void> _loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('favourite_ids') ?? [];
    setState(() {
      _favouriteIds = ids.toSet();
    });
  }

  // save / remove favourite and persist
  void _toogleFavourite(String imdbId) async {
    setState(() {
      if (_favouriteIds.contains(imdbId)) {
        _favouriteIds.remove(imdbId);
      } else {
        _favouriteIds.add(imdbId);
      }
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favourite_ids', _favouriteIds.toList());
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final results = await searchMovies(query);
      setState(() {
        _movies = results;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error loading Movies'),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.red[800],
        title: const Text(
          'Movie Browser',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _showOnlyFavourites = !_showOnlyFavourites;
              });
            },
            icon: Icon(
              _showOnlyFavourites
                  ? Icons.favorite_outline_outlined
                  : Icons.favorite_border,
              color: Colors.grey[900],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 19),

          // search row
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Search movies or shows...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _search,
                    child: const Text('Search'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // results
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _movies.isEmpty
                    ? const Center(
                        child: Text('No movies. Try searching.....'),
                      )
                    : Builder(
                        builder: (context) {
                          // apply favourites filter
                          final filtered = _showOnlyFavourites
                              ? _movies.where((movie) {
                                  final id = movie['imdbID'] ?? '';
                                  return _favouriteIds.contains(id);
                                }).toList()
                              : _movies;

                          if (filtered.isEmpty) {
                            return const Center(
                              child: Text('No movies in this view'),
                            );
                          }

                          return ListView.builder(
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final movie = filtered[index];
                              final poster = movie['Poster'];
                              final title =
                                  movie['Title'] ?? 'No title';
                              final year = movie['Year'] ?? '';
                              final imdbId = movie['imdbID'] ?? '';
                              final isFav =
                                  _favouriteIds.contains(imdbId);

                              return Card(
                                margin: const EdgeInsets.symmetric(
                                    vertical: 6),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  leading:
                                      poster != null && poster != 'N/A'
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius
                                                      .circular(8),
                                              child: Image.network(
                                                poster,
                                                width: 50,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          : const Icon(Icons.movie),
                                  title: Text(
                                    title,
                                    maxLines: 1,
                                    overflow:
                                        TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(year),
                                  trailing: IconButton(
                                    onPressed: imdbId.isEmpty
                                        ? null
                                        : () => _toogleFavourite(
                                            imdbId),
                                    icon: Icon(
                                      isFav
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isFav
                                          ? Colors.red
                                          : Colors.grey,
                                    ),
                                  ),
                                  onTap: imdbId.isEmpty
                                      ? null
                                      : () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  MovieDetailScreen(
                                                imdbId: imdbId,
                                                titlePreview:
                                                    title,
                                              ),
                                            ),
                                          );
                                        },
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
