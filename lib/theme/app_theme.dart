import 'package:flutter/material.dart';

/// This class defines the colors for the app following Material Design guidelines //
class AppTheme {
  static const Color _darkBackground = Color(0xFF2B2A2B); // Dark Charcoal
  static const Color _surfaceColor = Color(0xFF3E3D3E);   // Lighter Charcoal (Cards)
  static const Color _primaryGold = Color(0xFFC9A95C);    // Pale Gold
  static const Color _secondaryPink = Color(0xFFD1A6AD);  // Pale Pink
  static const Color _textPrimary = Color(0xFFF2F2F2);    // Off-White
  static const Color _textSecondary = Color(0xFFA9A9A9);  // Light Gray


  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark, // Set to dark mode
      
      scaffoldBackgroundColor: _darkBackground,

      // The mapping of colors to material slots
      colorScheme: const ColorScheme.dark(
        primary: _primaryGold,      // Used for buttons, active states, sliders
        onPrimary: Colors.black,    // Text color ON TOP of gold buttons (for contrast)
        
        secondary: _secondaryPink,  // Used for floating buttons, accents, selection
        onSecondary: Colors.black,  // Text color ON TOP of pink elements

        surface: _surfaceColor,     // Used for Cards, BottomSheets, Dialogs
        onSurface: _textPrimary,    // Text color ON TOP of surfaces
        
        error: Colors.redAccent,    // Default error color
      ),

      // Predefine some themes for texts, cards, and the appbar so it is easier
      // to code the widgets on each screens  

      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: _textPrimary),    // Standard text
        bodyMedium: TextStyle(color: _textPrimary),
        labelLarge: TextStyle(color: _primaryGold),   // Button text usually
        bodySmall: TextStyle(color: _textSecondary),  // Captions/Subtitles
      ),


      cardTheme: const CardThemeData(
        color: _surfaceColor,
        elevation: 0, // Flat design looks better with this palette
        margin: EdgeInsets.all(8),
      ),
      

      appBarTheme: const AppBarTheme(
        backgroundColor: _primaryGold,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: _darkBackground, 
          fontSize: 20, 
          fontWeight: FontWeight.bold
        ),
      ),
    );
  }
}