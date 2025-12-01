import 'package:flutter/material.dart';
import '../models/movie.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;
  final bool isInitiallySaved;
  final Function(String) onToggleSave; // Callback para avisar a HomeScreen

  const MovieDetailScreen({
    super.key,
    required this.movie,
    required this.isInitiallySaved,
    required this.onToggleSave,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late bool _isSaved;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.isInitiallySaved;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      // Appbar transparente para que la imagen llegue arriba si quisieras, 
      // pero usaremos una estándar por simplicidad.
      appBar: AppBar(
        title: Text(widget.movie.title),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. IMAGEN GRANDE
            SizedBox(
              width: double.infinity,
              height: 300,
              child: Image.network(
                widget.movie.posterUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, _) => Container(color: Colors.grey),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. TÍTULO Y META DATOS
                  Text(
                    widget.movie.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: colorScheme.primary, // Dorado
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star, color: colorScheme.primary, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        "${widget.movie.rating}  •  ${widget.movie.releaseYear}  •  ${widget.movie.runtimeMinutes} min",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 3. BOTÓN VER MÁS TARDE (ESTILO PREMIUM)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isSaved ? Colors.grey[800] : colorScheme.primary,
                        foregroundColor: _isSaved ? Colors.white : Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        setState(() {
                          _isSaved = !_isSaved;
                        });
                        // Llamamos a la función que nos pasó HomeScreen
                        widget.onToggleSave(widget.movie.id);
                      },
                      icon: Icon(_isSaved ? Icons.check : Icons.access_time),
                      label: Text(
                        _isSaved ? "Agregado a Ver más Tarde" : "Ver más Tarde",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),

                  // 4. GÉNEROS
                  Wrap(
                    spacing: 8,
                    children: widget.movie.genres.map((g) => Chip(
                      label: Text(g),
                      backgroundColor: colorScheme.surface,
                      labelStyle: const TextStyle(color: Colors.white),
                    )).toList(),
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 10),

                  // 5. SINOPSIS
                  Text(
                    "SINOPSIS",
                    style: TextStyle(
                      color: colorScheme.secondary, // Rosa pálido
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.movie.overview,
                    style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
                  ),
                  
                  const SizedBox(height: 20),
                  Text("Director: ${widget.movie.director}", style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}