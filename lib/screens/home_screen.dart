import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'movie_detail_screen.dart'; // Pantalla de detalles
import 'watchlist_screen.dart';   // Pantalla de lista de espera

class HomeScreen extends StatefulWidget {
  final List<Movie> initialMovies;

  const HomeScreen({super.key, required this.initialMovies});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- VARIABLES DE ESTADO ---
  
  // 1. Lista que se muestra en pantalla (filtrada)
  List<Movie> _filteredMovies = [];

  // 2. IDs de las películas guardadas en "Ver más tarde"
  final Set<String> _watchlistIds = {};

  // 3. Estado de los filtros
  bool _isFiltersExpanded = true;
  final List<String> _includedGenres = [];
  final List<String> _excludedGenres = [];
  
  // 4. Lista maestra de géneros (se llena dinámicamente)
  List<String> _allGenres = [];

  // 5. Controladores para los Inputs
  final _minRatingController = TextEditingController();
  final _maxRatingController = TextEditingController();
  final _minVotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Al inicio, mostramos todas las películas
    _filteredMovies = widget.initialMovies;
    _extractUniqueGenres();
  }

  @override
  void dispose() {
    _minRatingController.dispose();
    _maxRatingController.dispose();
    _minVotesController.dispose();
    super.dispose();
  }

  // --- LÓGICA DE DATOS ---

  // Extrae los géneros únicos del JSON cargado
  void _extractUniqueGenres() {
    final Set<String> uniqueGenres = {};
    for (var movie in widget.initialMovies) {
      uniqueGenres.addAll(movie.genres);
    }
    setState(() {
      _allGenres = uniqueGenres.toList()..sort();
    });
  }

  // Agrega o quita una película de la lista de marcadores (NO borra de la lista principal)
  void _toggleWatchlist(String movieId) {
    setState(() {
      if (_watchlistIds.contains(movieId)) {
        _watchlistIds.remove(movieId);
      } else {
        _watchlistIds.add(movieId);
      }
    });
  }

  // Aplica los filtros a la lista original
  void _applyFilters() {
    final double? minRating = double.tryParse(_minRatingController.text);
    final double? maxRating = double.tryParse(_maxRatingController.text);
    final int? minVotes = int.tryParse(_minVotesController.text);

    setState(() {
      _filteredMovies = widget.initialMovies.where((movie) {
        // Filtro Géneros Incluidos (OR)
        if (_includedGenres.isNotEmpty) {
           bool hasMatch = false;
           for (var genre in _includedGenres) {
             if (movie.genres.contains(genre)) {
               hasMatch = true;
               break;
             }
           }
           if (!hasMatch) return false;
        }

        // Filtro Géneros Excluidos (NOT)
        if (_excludedGenres.isNotEmpty) {
          for (var genre in _excludedGenres) {
            if (movie.genres.contains(genre)) return false;
          }
        }

        // Filtro Rating
        if (minRating != null && movie.rating < minRating) return false;
        if (maxRating != null && movie.rating > maxRating) return false;

        // Filtro Votos
        if (minVotes != null && movie.numVotes < minVotes) return false;

        return true;
      }).toList();
    });
  }

  // --- LÓGICA DE UI AUXILIAR ---

  // Muestra el diálogo para seleccionar géneros
  void _showGenreSelector(BuildContext context, List<String> activeList) {
    final availableGenres = _allGenres
        .where((genre) => !activeList.contains(genre))
        .toList();

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          title: Text("Seleccionar Género", style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: availableGenres.length,
              itemBuilder: (context, index) {
                final genre = availableGenres[index];
                return ListTile(
                  title: Text(genre, style: const TextStyle(color: Colors.white)),
                  onTap: () {
                    setState(() {
                      activeList.add(genre);
                    });
                    _applyFilters();
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            )
          ],
        );
      },
    );
  }

  // --- BUILD UI ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 20),
                // HEADER
                Text(
                  "RECOMENDACIONES",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 15),

                // SECCIÓN DE FILTROS
                _buildFilterSection(theme),

                const SizedBox(height: 10),

                // LISTA DE PELÍCULAS
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 100),
                    itemCount: _filteredMovies.length, 
                    itemBuilder: (context, index) {
                      final movie = _filteredMovies[index];
                      return _buildMovieCard(theme, movie);
                    },
                  ),
                ),
              ],
            ),

            // NAVEGACIÓN FLOTANTE (Home / Watchlist)
            Align(
              alignment: Alignment.bottomCenter,
              child: _buildBottomNavBar(theme),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS CONSTRUCTORES ---

  Widget _buildFilterSection(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isFiltersExpanded = !_isFiltersExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "FILTROS",
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Icon(
                    _isFiltersExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),

          if (_isFiltersExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGenreRow(theme, "Géneros:", _includedGenres, theme.colorScheme.primary),
                  const SizedBox(height: 10),
                  _buildGenreRow(theme, "Excluir géneros:", _excludedGenres, theme.colorScheme.error),
                  const SizedBox(height: 10),

                  // Rating Row
                  Row(
                    children: [
                      Text("Calificación: ", style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                      const SizedBox(width: 10),
                      Text("Min", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(width: 5),
                      _buildSmallInput(theme, _minRatingController, width: 50),
                      const SizedBox(width: 10),
                      Text("Max", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(width: 5),
                      _buildSmallInput(theme, _maxRatingController, width: 50),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Votes Row
                  Row(
                    children: [
                      Text("Número de votos: ", style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildSmallInput(theme, _minVotesController)),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGenreRow(ThemeData theme, String label, List<String> activeList, Color chipColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ...activeList.map((genre) => _buildChip(theme, genre, chipColor, () {
                setState(() => activeList.remove(genre));
                _applyFilters();
              })),
              
              InkWell(
                onTap: () => _showGenreSelector(context, activeList),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: chipColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(Icons.add, size: 16, color: chipColor),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChip(ThemeData theme, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.close, size: 12, color: Colors.black54)
          ],
        ),
      ),
    );
  }

  Widget _buildSmallInput(ThemeData theme, TextEditingController controller, {double? width}) {
    return SizedBox(
      width: width,
      height: 30,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        onChanged: (_) => _applyFilters(),
        style: const TextStyle(fontSize: 12, color: Colors.white),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.grey),
            borderRadius: BorderRadius.circular(6),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: theme.colorScheme.primary),
            borderRadius: BorderRadius.circular(6),
          ),
          filled: true,
          fillColor: Colors.transparent,
        ),
      ),
    );
  }

  Widget _buildMovieCard(ThemeData theme, Movie movie) {
    // Tarjeta de película con navegación al presionar
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MovieDetailScreen(
              movie: movie,
              isInitiallySaved: _watchlistIds.contains(movie.id),
              onToggleSave: _toggleWatchlist, // Pasamos el callback
            ),
          ),
        ).then((_) {
            // Refrescamos estado al volver por si cambió algo en detalle
            setState(() {});
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 80,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            // Imagen
            Container(
              width: 80,
              decoration: const BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
              ),
              child: movie.posterUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), bottomLeft: Radius.circular(10)),
                      child: Image.network(movie.posterUrl, fit: BoxFit.cover),
                    )
                  : const Icon(Icons.image, color: Colors.black26),
            ),
            
            // Título y Año
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      "${movie.releaseYear}",
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

            // Rating
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Row(
                children: [
                  Icon(Icons.star, color: theme.colorScheme.primary, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    movie.rating.toString(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      width: 200,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: Icon(Icons.home, color: theme.colorScheme.surface, size: 30),
            onPressed: () {
              // Ya estamos en home
            },
          ),
          
          Container(width: 1, height: 24, color: Colors.black26),
          
          // NAVEGACIÓN A WATCHLIST
          IconButton(
            icon: Icon(Icons.access_time, color: theme.colorScheme.surface, size: 28),
            onPressed: () {
              // Filtramos las películas que están guardadas en el Set
              final savedMovies = widget.initialMovies
                  .where((m) => _watchlistIds.contains(m.id))
                  .toList();

              // Navegamos a la lista, pasando la función onRemove
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WatchlistScreen(
                    watchlistMovies: savedMovies,
                    onRemove: _toggleWatchlist, // IMPORTANTE: Pasamos la función para eliminar
                  ),
                ),
              ).then((_) {
                 // Al volver de la lista, actualizamos la UI para refrescar cualquier cambio
                 setState(() {});
              });
            },
          ),
        ],
      ),
    );
  }
}