import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'movie_detail_screen.dart';

class WatchlistScreen extends StatefulWidget {
  final List<Movie> watchlistMovies;
  final Function(String) onRemove; // Función para avisar al Home que elimine

  const WatchlistScreen({
    super.key,
    required this.watchlistMovies,
    required this.onRemove,
  });

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  // Usamos una lista local para poder eliminar visualmente el item al instante
  late List<Movie> _localList;

  @override
  void initState() {
    super.initState();
    _localList = List.from(widget.watchlistMovies);
  }

  // Función para eliminar de la lista local y avisar al padre
  void _removeFromList(Movie movie) {
    setState(() {
      _localList.removeWhere((m) => m.id == movie.id);
    });
    // Avisamos a HomeScreen para que actualice la base de datos real
    widget.onRemove(movie.id);

    // Feedback visual (SnackBar)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${movie.title} eliminada de la lista"),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ver más Tarde"),
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: _localList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.access_time, size: 80, color: Colors.grey[800]),
                  const SizedBox(height: 20),
                  const Text("Tu lista está vacía", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _localList.length,
              itemBuilder: (context, index) {
                final movie = _localList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: theme.colorScheme.surface,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    // 1. IMAGEN
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        movie.posterUrl,
                        width: 50,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_,__,___) => Container(width: 50, color: Colors.grey),
                      ),
                    ),
                    // 2. DATOS
                    title: Text(movie.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      "${movie.releaseYear} • ${movie.rating} ★", 
                      style: const TextStyle(color: Colors.grey)
                    ),
                    
                    // 3. NAVEGACIÓN A DETALLES (Al presionar la tarjeta)
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MovieDetailScreen(
                            movie: movie,
                            isInitiallySaved: true, // Obvio es true, estamos en la lista
                            onToggleSave: (id) {
                              // Si en la pantalla de detalles le quitan el check,
                              // la eliminamos de esta lista también.
                              _removeFromList(movie);
                            },
                          ),
                        ),
                      );
                    },

                    // 4. BOTÓN ELIMINAR (Icono de basura)
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () {
                        // Confirmación opcional o borrado directo
                         _removeFromList(movie);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}