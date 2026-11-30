import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/repositories/user_settings_repository.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';
// import 'package:southsea_cinema/views/movie_listing.dart';

void main() {
  runApp(const SouthseaCinemaApp());
}

class SouthseaCinemaApp extends StatefulWidget {
  const SouthseaCinemaApp({
    super.key,
    this.cinemaDatabase,
  });

  final CinemaDatabase? cinemaDatabase;

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final themeMode = await UserSettingsRepository.instance.loadThemeMode();
    if (!mounted) return;

    setState(() {
      _themeMode = themeMode;
    });
  }

  void _updateThemeMode(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Southsea Cinema & Arts Centre",
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeView(),
        '/basket': (context) => BasketView(
              cinemaDatabase: widget.cinemaDatabase,
            ),
        '/settings': (context) => SettingsView(
              onThemeModeChanged: _updateThemeMode,
            ),

        // '/listing': (context) => const MovieListing(),
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: cinemaBrand,
      brightness: brightness,
    ).copyWith(
      primary: cinemaBrand,
      surface: isDark ? cinemaSurface : Colors.white,
      onSurface: isDark ? cinemaFontWhite : const Color(0xFF202431),
      onSurfaceVariant: isDark ? cinemaFontMuted : const Color(0xFF565D6B),
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isDark ? cinemaBackground : const Color(0xFFF2F4F7),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? cinemaSurface : Colors.white,
        iconTheme: const IconThemeData(color: cinemaBrand),
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: isDark ? cinemaBackground : Colors.white,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return cinemaBrand;
          return null;
        }),
      ),
    );
  }
}
