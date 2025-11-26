import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/services/auth_service.dart';

/// Splash screen displayed on app launch
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    // Check Firebase authentication status
    // Note: Firebase Auth automatically persists authentication state
    // The currentUser will be available after app restart if user was previously signed in
    final authService = AuthService();
    final user = authService.currentUser;
    
    if (user != null) {
      // User is signed in (auth state persisted), check email verification
      try {
        await user.reload(); // Refresh user data to get latest verification status
        final updatedUser = authService.currentUser;
        
        if (!mounted) return;
        
        if (updatedUser?.emailVerified ?? false) {
          // Email verified, go to main app
          Navigator.of(context).pushReplacementNamed(AppRoutes.main);
        } else {
          // Email not verified, go to verification screen
          Navigator.of(context).pushReplacementNamed(
            AppRoutes.verifyEmail,
            arguments: updatedUser?.email,
          );
        }
      } catch (e) {
        // If reload fails (e.g., token expired), treat as signed out
        final prefs = await SharedPreferences.getInstance();
        final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
        
        if (!mounted) return;
        
        if (hasSeenOnboarding) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
        }
      }
    } else {
      // User not signed in, check onboarding status
      final prefs = await SharedPreferences.getInstance();
      final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
      
      if (!mounted) return;
      
      if (hasSeenOnboarding) {
        // Navigate to login
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      } else {
        // Navigate to onboarding
        Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.primaryGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.whitePrimary,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.blackQuinary.withValues(alpha: 0.2),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Image.asset(
                  AppAssets.logo,
                  width: 80,
                  height: 80,
                ),
              ),
              
              SizedBox(height: AppSpacing.xl),
              
              // App name
              Text(
                'YaBike',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: AppColors.textWhite,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              
              SizedBox(height: AppSpacing.sm),
              
              // Tagline
              Text(
                'Smart Finance Management',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.whitePrimary.withValues(alpha: 0.9),
                    ),
              ),
              
              SizedBox(height: AppSpacing.xxxl),
              
              // Loading indicator
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.whitePrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
