import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/constants/app_themes.dart';
import 'core/routes/app_routes.dart';
import 'features/splash/screens/splash_screen.dart';

/// Main application widget that configures the YaBike Flutter app
/// 
/// This widget sets up:
/// - App-wide theming (light/dark themes)
/// - System UI styling (status bar, navigation bar)
/// - Routing configuration
/// - Initial screen (SplashScreen)
class YaBikeApp extends StatelessWidget {
  const YaBikeApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Configure system UI overlay style for a modern look
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // Transparent status bar
        statusBarIconBrightness: Brightness.dark, // Dark icons on light background
        systemNavigationBarColor: Colors.white, // White navigation bar
        systemNavigationBarIconBrightness: Brightness.dark, // Dark navigation icons
      ),
    );

    return MaterialApp(
      title: 'YaBike - Personal Finance Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: ThemeMode.light, // TODO: Make this dynamic based on user preference
      
      // App configuration
      home: const SplashScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
      
      // Performance and accessibility improvements
      builder: (context, child) {
        // Ensure text scaling doesn't break UI
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.of(context).textScaler.clamp(
              minScaleFactor: 0.8,
              maxScaleFactor: 1.2,
            ),
          ),
          child: child!,
        );
      },
    );
  }
}
