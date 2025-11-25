import 'package:flutter/material.dart';
import 'package:myflix/models/movie.dart';
import '../services/movie_service.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final MovieService _movieService = MovieService();

  @override
  void initState() {
    super.initState();
    _initializeApp(); // start loading movies as soon as the app starts
  }


  Future<void> _initializeApp() async {
    final List<Movie> movies = await _movieService.loadMovies();

    if (!mounted) return; // This is supposedly good practice on async functions

    // pushReplacement prevents the user from going back to the splash screen.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        // Redirect user to the home screen
        builder: (context) => HomeScreen(initialMovies: movies), 
      ),
    );
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/img/logo.png",
              width: 400,
              height: 400,
              fit: BoxFit.contain,
            ),

            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}