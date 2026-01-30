import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../providers/cart_provider.dart';
import 'home_screen.dart';
import 'categories_screen.dart';
import 'ar_scanner_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const HomeScreen(),
    const CategoriesScreen(),
    const ARScannerScreen(),  // Changed from ARViewScreen
    const FavoritesScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;
    final cartProvider = Provider.of<CartProvider>(context);
    
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(isDark, cartProvider),
    );
  }

  Widget _buildBottomNav(bool isDark, CartProvider cartProvider) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: isDark 
            ? Colors.black.withOpacity(0.8)
            : Colors.white.withOpacity(0.9),
        border: Border.all(
          color: isDark 
              ? Colors.white.withOpacity(0.1)
              : Colors.black.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Iconsax.home_2, 'Home', 0, isDark),
          _buildNavItem(Iconsax.category_2, 'Categories', 1, isDark),
          _buildCenterNavItem(isDark),
          _buildNavItem(Iconsax.heart, 'Favorites', 3, isDark),
          _buildNavItem(Iconsax.user, 'Profile', 4, isDark),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, bool isDark) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isSelected 
              ? AppColors.accentBlue.withOpacity(0.2)
              : Colors.transparent,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected 
                  ? AppColors.accentBlue
                  : isDark 
                      ? Colors.white.withOpacity(0.5)
                      : AppColors.textMuted,
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(height: 4),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accentBlue,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCenterNavItem(bool isDark) {
    final isSelected = _currentIndex == 2;
    
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = 2),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isSelected 
              ? AppColors.accentGradient
              : null,
          color: isSelected ? null : AppColors.accentBlue.withOpacity(0.2),
          boxShadow: isSelected ? [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ] : null,
        ),
        child: Icon(
          Iconsax.d_cube_scan,
          color: isSelected ? Colors.white : AppColors.accentBlue,
          size: 28,
        ),
      ),
    );
  }
}