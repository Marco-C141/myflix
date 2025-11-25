import 'package:flutter/material.dart';
import '../models/movie.dart'; // Ensure this import exists

class HomeScreen extends StatefulWidget {
  final List<Movie> initialMovies;

  // Get the movies from the splash screen through the constructor
  const HomeScreen({super.key, required this.initialMovies});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Flag to handle the collapse/expand of filters
  bool _isFiltersExpanded = true;
  
  // Holds the current movies to display. Modified by filters
  List<Movie> _filteredMovies = []; 

  // The data users have selected
  final List<String> _includedGenres = [];
  final List<String> _excludedGenres = [];

  // List of all available genres
  List<String> _allGenres = [];


  // Controllers for text inputs
  final _minRatingController = TextEditingController();
  final _maxRatingController = TextEditingController();
  final _minVotesController = TextEditingController();



  // -----------------< FUNCTIONS >-------------------------

  void _extractUniqueGenres() {
    final Set<String> uniqueGenres = {}; // Prevent duplicates with Set
    for (var movie in widget.initialMovies) {
      uniqueGenres.addAll(movie.genres);
    }

    setState(() {
      _allGenres = uniqueGenres.toList()..sort();
    });
  }


  void _applyFilters() {
    // Parse Inputs (Handle empty text as null)
    final double? minRating = double.tryParse(_minRatingController.text);
    final double? maxRating = double.tryParse(_maxRatingController.text);
    final int? minVotes = int.tryParse(_minVotesController.text);

    setState(() {
      _filteredMovies = widget.initialMovies.where((movie) {
        // --- Excluded Genres (NOT Logic) ---
        // If "Horror" is selected, hide matches.
        // (First we try to exclude the movie so even if it has other desired attributes,
        // this one weighs more)
        if (_excludedGenres.isNotEmpty) {
          for (var genre in _excludedGenres) {
            // Found a excluded genre
            if (movie.genres.contains(genre)) return false; 
          }
        }
        
        
        // --- Included Genres (OR Logic) ---
        // If "Action" AND "Comedy" are selected, show movies that have EITHER.
        if (_includedGenres.isNotEmpty) {
           bool hasMatch = false;
           for (var genre in _includedGenres) {
             if (movie.genres.contains(genre)) {
               hasMatch = true;
               break;
             }
           }
           // Movie doesn't have any of the required genres
           if (!hasMatch) return false; 
        }
      

        // --- Rating Range ---
        if (minRating != null && movie.rating < minRating) return false;
        if (maxRating != null && movie.rating > maxRating) return false;

        // --- Vote Count ---
        if (minVotes != null && movie.numVotes < minVotes) return false;

        // If it survived all checks, keep it!
        return true;
      }).toList();
    });
  }

  // -----------------< OVERRIDES >-------------------------

  @override
  void initState() {
    super.initState();
    _filteredMovies = widget.initialMovies; // Start with filtered movies as all movies
    _extractUniqueGenres(); // Run extraction as soon as this screen loads
  }

  @override
  void dispose() {
    // Always clean up controllers
    _minRatingController.dispose();
    _maxRatingController.dispose();
    _minVotesController.dispose();
    super.dispose();
  }

  // -----------------< MAIN STRUCTURE >-------------------------

  @override
  Widget build(BuildContext context) {
    // Access theme colors for easier usage
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      // Stack allows to put a floating nav bar in the bottom
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 20),
                // 1. HEADER
                Text(
                  "RECOMENDACIONES",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.primary, // Gold color
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 15),

                // 2. COLLAPSIBLE FILTER SECTION
                _buildFilterSection(theme),
                const SizedBox(height: 10),


                // 3. MOVIE LIST
                Expanded(
                  child: ListView.builder(
                    // Add padding at bottom so the list isn't hidden by the nav bar
                    padding: const EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 100),
                    itemCount: _filteredMovies.isEmpty ? 0 : _filteredMovies.length, 
                    itemBuilder: (context, index) {
                      if (_filteredMovies.isEmpty) return const SizedBox();
                      final movie = _filteredMovies[index];
                      return _buildMovieCard(theme, movie);
                    },
                  ),
                ),
              ],
            ),

            // 4. FLOATING NAVIGATION BAR
            Align(
              alignment: Alignment.bottomCenter,
              child: _buildBottomNavBar(theme),
            ),
          ],
        ),
      ),
    );
  }

  // -----------------< WIDGET BUILDERS >-------------------------


  // 
  //    0. HELPER FOR GENRE SELECTOR POPUP 
  //

  void _showGenreSelector(BuildContext context, List<String> activeList) {
    // 1. Calculate which genres are available to add (exclude ones already picked)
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
                    // 2. Add the genre and close dialog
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


  //
  //   1. FILTERS SECTION
  //

  Widget _buildFilterSection(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface, // Dark Grey Surface
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Filter Header (Always visible)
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
                      color: colorScheme.primary, // Gold
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Icon(
                    // Dynamically change the icon based on the flag
                    _isFiltersExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),

          // Filters section Body (Collapsible)
          if (_isFiltersExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGenreRow(theme, "Géneros:", _includedGenres, theme.colorScheme.primary),
                  const SizedBox(height: 10),
                  
                  _buildGenreRow(theme, "Excluir géneros:", _excludedGenres, theme.colorScheme.error),
                  const SizedBox(height: 15),

                  // Row 3: Rating (Calificación)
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

                  // Row 4: Num Votes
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


  // Builds the whole row from the label to the dynamically changing genre tags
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
              // Map the active list to chips
              ...activeList.map((genre) => _buildChip(theme, genre, chipColor, () {
                setState(() {
                  activeList.remove(genre);
                });
                _applyFilters();
              })),

              // The "+" Add Button
              InkWell(
                onTap: () {
                  _showGenreSelector(context, activeList);
                }, 
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(Icons.add, size: 16, color: theme.colorScheme.primary),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  // Build the tag for each genre
  Widget _buildChip(ThemeData theme, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap, // Tapping creates the removal action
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
            // Tiny 'X' icon to indicate it is removable
            const Icon(Icons.close, size: 12, color: Colors.black54)
          ],
        ),
      ),
    );
  }


  // InputFields builder
  Widget _buildSmallInput(ThemeData theme, TextEditingController controller, {double? width}) {
    return SizedBox(
      width: width,
      height: 30,
      child: TextField(
        controller: controller, // <--- Connect controller
        keyboardType: TextInputType.number, // <--- Numeric keyboard
        onChanged: (_) => _applyFilters(), // <--- Trigger filter on every keystroke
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

  //
  //   2. MOVIE CARDS
  //
  Widget _buildMovieCard(ThemeData theme, Movie? movie) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 80,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          // Left: Image Placeholder
          Container(
            width: 80,
            decoration: const BoxDecoration(
              color: Colors.grey, // Placeholder color
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                bottomLeft: Radius.circular(10),
              ),
            ),
            child: movie != null && movie.posterUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), bottomLeft: Radius.circular(10)),
                    child: Image.network(movie.posterUrl, fit: BoxFit.cover),
                  )
                : const Icon(Icons.image, color: Colors.black26),
          ),
          
          // Center: Title
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie?.title ?? "Sín datos",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right: Rating
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                Icon(Icons.star, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 4),
                Text(
                  movie?.rating.toString() ?? "0.0",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  //
  // 3. NAVIGATION BAR
  //

  Widget _buildBottomNavBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      width: 200,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary, // Gold background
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
          Icon(Icons.home, color: theme.colorScheme.surface, size: 30), // Home Icon
          Container(width: 1, height: 24, color: Colors.black26), // Separator line
          Icon(Icons.access_time, color: theme.colorScheme.surface, size: 28), // Watchlist Icon
        ],
      ),
    );
  }
}