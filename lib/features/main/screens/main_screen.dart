import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/services/security_service.dart';
import '../../../features/security/screens/unlock_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../home/viewmodels/home_viewmodel.dart';
import '../../transaction/screens/transactions_screen.dart';
import '../../transaction/viewmodels/transactions_viewmodel.dart';
import '../../budget/screens/budget_list_screen.dart';
import '../../budget/viewmodels/budget_viewmodel.dart';
import '../../settings/screens/settings_screen.dart';

/// Main screen with persistent bottom navigation
class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  late int _currentIndex;
  late PageController _pageController;
  final SecurityService _securityService = SecurityService();
  bool _isLocked = false;
  bool _isShowingUnlockScreen = false;
  
  // Cache ViewModels to prevent recreation on every build
  late final HomeViewModel _homeViewModel;
  late final TransactionsViewModel _transactionsViewModel;
  late final BudgetViewModel _budgetViewModel;
  bool _viewModelsInitialized = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    WidgetsBinding.instance.addObserver(this);
    
    // Initialize ViewModels once
    _homeViewModel = HomeViewModel();
    _transactionsViewModel = TransactionsViewModel();
    _budgetViewModel = BudgetViewModel();
    _viewModelsInitialized = true;
    
    // Initialize data after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _homeViewModel.initialize();
      _transactionsViewModel.initialize();
      _budgetViewModel.initialize();
    });
    
    _checkSecurityOnStart();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    // Lock app when it goes to background
    if (state == AppLifecycleState.paused) {
      _checkAndLock();
    }
    
    // Show unlock screen when app resumes
    if (state == AppLifecycleState.resumed) {
      _checkAndShowUnlock();
    }
  }

  Future<void> _checkAndLock() async {
    if (await _securityService.isSecurityEnabled() && !_securityService.isSecurityPaused) {
      _isLocked = true;
    }
  }

  Future<void> _checkAndShowUnlock() async {
    if (_isLocked && await _securityService.isSecurityEnabled() && !_isShowingUnlockScreen) {
      _showUnlockScreen();
    }
  }

  Future<void> _checkSecurityOnStart() async {
    // Small delay to let the screen build first
    await Future.delayed(const Duration(milliseconds: 300));
    
    if (await _securityService.isSecurityEnabled() && mounted && !_isShowingUnlockScreen) {
      _showUnlockScreen();
    }
  }

  Future<void> _showUnlockScreen() async {
    if (_isShowingUnlockScreen) return; // Prevent multiple unlock screens
    
    _isShowingUnlockScreen = true;
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const UnlockScreen(),
        fullscreenDialog: true,
      ),
    );
    _isShowingUnlockScreen = false;
    
    if (result == true) {
      setState(() {
        _isLocked = false;
      });
    } else {
      // If unlock was not successful, try again
      if (await _securityService.isSecurityEnabled() && mounted) {
        _showUnlockScreen();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onNavItemTapped(int index) {
    if (index == 2) {
      // Add button - navigate to add transaction
      Navigator.pushNamed(context, AppRoutes.addTransaction).then((_) {
        // Refresh the current page after adding transaction
        // Use cached ViewModels instead of context.read
        if (_currentIndex == 0 && _viewModelsInitialized) {
          _homeViewModel.refresh();
        } else if (_currentIndex == 1 && _viewModelsInitialized) {
          _transactionsViewModel.refresh();
        }
      });
    } else {
      // Adjust index for PageView (skip index 2 which is the add button)
      final pageIndex = index > 2 ? index - 1 : index;
      _pageController.animateToPage(
        pageIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _viewModelsInitialized
          ? PageView(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              physics: const NeverScrollableScrollPhysics(), // Disable swipe
              children: [
                // Home Tab
                ChangeNotifierProvider.value(
                  value: _homeViewModel,
                  child: const HomeScreen(showBottomNav: false),
                ),
                
                // Transactions Tab
                ChangeNotifierProvider.value(
                  value: _transactionsViewModel,
                  child: const TransactionsScreen(showBottomNav: false),
                ),
                
                // Budget Tab
                ChangeNotifierProvider.value(
                  value: _budgetViewModel,
                  child: const BudgetListScreen(),
                ),
                
                // Settings Tab
                const SettingsScreen(),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(Icons.home, 'Home', 0),
              _buildNavItem(Icons.receipt_long, 'Transactions', 1),
              _buildAddButton(),
              _buildNavItem(Icons.pie_chart, 'Budget', 3),
              _buildNavItem(Icons.settings, 'Settings', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    // Adjust index for PageView (skip index 2 which is the add button)
    final pageIndex = index > 2 ? index - 1 : index;
    final isActive = _currentIndex == pageIndex;
    
    return Expanded(
      child: InkWell(
        onTap: () => _onNavItemTapped(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isActive ? AppColors.primary : Colors.grey,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? AppColors.primary : Colors.grey,
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: () => _onNavItemTapped(2),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}
