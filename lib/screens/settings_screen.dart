import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _cameraPermission = false;
  bool _locationPermission = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final cameraStatus = await Permission.camera.status;
    final locationStatus = await Permission.location.status;

    if (mounted) {
      setState(() {
        _cameraPermission = cameraStatus.isGranted;
        _locationPermission = locationStatus.isGranted;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleCameraPermission() async {
    if (_cameraPermission) {
      // Already granted - open settings to revoke if needed
      await openAppSettings();
    } else {
      // Request permission
      final status = await Permission.camera.request();

      if (status.isPermanentlyDenied) {
        _showOpenSettingsDialog('Camera');
      } else {
        setState(() => _cameraPermission = status.isGranted);
        if (status.isGranted) {
          _showSuccessSnackbar('Camera permission granted!');
        }
      }
    }
    _checkPermissions(); // Refresh status
  }

  Future<void> _handleLocationPermission() async {
    if (_locationPermission) {
      await openAppSettings();
    } else {
      final status = await Permission.location.request();

      if (status.isPermanentlyDenied) {
        _showOpenSettingsDialog('Location');
      } else {
        setState(() => _locationPermission = status.isGranted);
        if (status.isGranted) {
          _showSuccessSnackbar('Location permission granted!');
        }
      }
    }
    _checkPermissions();
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Iconsax.tick_circle, color: Colors.white),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: AppColors.accentGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showOpenSettingsDialog(String permission) {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.accentOrange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Iconsax.warning_2, color: AppColors.accentOrange),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Permission Required',
                style: TextStyle(color: isDark ? Colors.white : AppColors.textDark, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          '$permission permission was denied. Please enable it in your device settings.',
          style: TextStyle(color: isDark ? Colors.white70 : AppColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: isDark ? Colors.white54 : AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Open Settings', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.primaryGradientDark : AppColors.primaryGradientLight,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(isDark),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          _buildSectionTitle('Appearance', isDark),
                          _buildThemeCard(isDark, themeProvider),
                          const SizedBox(height: 24),
                          _buildSectionTitle('Permissions', isDark),
                          _buildPermissionCard(
                            icon: Iconsax.camera,
                            title: 'Camera Access',
                            subtitle: 'Required for AR features',
                            isEnabled: _cameraPermission,
                            onTap: _handleCameraPermission,
                            isDark: isDark,
                            gradient: AppColors.cyanGradient,
                          ),
                          const SizedBox(height: 12),
                          _buildPermissionCard(
                            icon: Iconsax.location,
                            title: 'Location Access',
                            subtitle: 'For nearby stores',
                            isEnabled: _locationPermission,
                            onTap: _handleLocationPermission,
                            isDark: isDark,
                            gradient: AppColors.greenGradient,
                          ),
                          const SizedBox(height: 24),
                          _buildSectionTitle('Notifications', isDark),
                          _buildNotificationCard(isDark),
                          const SizedBox(height: 24),
                          _buildSectionTitle('About', isDark),
                          _buildAboutCard(isDark),
                          const SizedBox(height: 40),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
              ),
              child: Icon(Icons.arrow_back_ios_new, color: isDark ? Colors.white : AppColors.textDark, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Settings',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textDark),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white38 : AppColors.textMuted,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildThemeCard(bool isDark, ThemeProvider themeProvider) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
        boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildThemeOption(
              icon: Iconsax.sun_1,
              title: 'Light',
              isSelected: !isDark,
              onTap: () => themeProvider.setTheme(ThemeMode.light),
              isDark: isDark,
            ),
          ),
          Expanded(
            child: _buildThemeOption(
              icon: Iconsax.moon,
              title: 'Dark',
              isSelected: isDark,
              onTap: () => themeProvider.setTheme(ThemeMode.dark),
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isSelected ? AppColors.accentGradient : null,
          boxShadow: isSelected
              ? [BoxShadow(color: AppColors.accentBlue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))]
              : null,
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? Colors.white : isDark ? Colors.white54 : AppColors.textMuted, size: 28),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : isDark ? Colors.white70 : AppColors.textMuted,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ FIXED: Permission button is ALWAYS clickable
  Widget _buildPermissionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isEnabled,
    required VoidCallback onTap,
    required bool isDark,
    required LinearGradient gradient,
  }) {
    return GestureDetector(
      onTap: onTap,  // ✅ Always clickable
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          border: Border.all(
            color: isEnabled
                ? AppColors.accentGreen.withOpacity(0.5)
                : isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
            width: isEnabled ? 2 : 1,
          ),
          boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: gradient),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(fontSize: 13, color: isDark ? Colors.white54 : AppColors.textMuted)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: isEnabled ? AppColors.accentGreen.withOpacity(0.2) : AppColors.accentBlue.withOpacity(0.2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isEnabled ? Iconsax.tick_circle : Iconsax.add_circle,
                    color: isEnabled ? AppColors.accentGreen : AppColors.accentBlue,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isEnabled ? 'Enabled' : 'Enable',
                    style: TextStyle(
                      color: isEnabled ? AppColors.accentGreen : AppColors.accentBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
        boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: AppColors.pinkGradient),
            child: const Icon(Iconsax.notification, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Push Notifications',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textDark),
                ),
                const SizedBox(height: 4),
                Text('Receive order updates', style: TextStyle(fontSize: 13, color: isDark ? Colors.white54 : AppColors.textMuted)),
              ],
            ),
          ),
          Switch(
            value: _notificationsEnabled,
            onChanged: (value) => setState(() => _notificationsEnabled = value),
            activeColor: AppColors.accentBlue,
            activeTrackColor: AppColors.accentBlue.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: AppColors.accentGradient,
        boxShadow: [BoxShadow(color: AppColors.accentBlue.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
            child: const Icon(Iconsax.d_cube_scan, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 16),
          const Text(
            'Fusionar',
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
          const SizedBox(height: 4),
          Text('Version 1.0.0', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
          const SizedBox(height: 16),
          Text(
            'Experience shopping in Augmented Reality',
            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}