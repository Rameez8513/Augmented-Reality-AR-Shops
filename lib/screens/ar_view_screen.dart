import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../models/product.dart';
import '../widgets/glow_button.dart';
import '../widgets/safe_model_viewer.dart';

class ARViewScreen extends StatefulWidget {
  final Product product;

  const ARViewScreen({super.key, required this.product});

  @override
  State<ARViewScreen> createState() => _ARViewScreenState();
}

class _ARViewScreenState extends State<ARViewScreen> {
  bool _showFullscreen3D = false;

  void _openFullscreen3D() {
    setState(() {
      _showFullscreen3D = true;
    });
  }

  void _closeFullscreen3D() {
    setState(() {
      _showFullscreen3D = false;
    });
  }

  void _tryLaunchAR() {
    _showAROptionsDialog();
  }

  void _showAROptionsDialog() {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            // Warning Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentOrange.withOpacity(0.1),
              ),
              child: Icon(
                Iconsax.info_circle,
                color: AppColors.accentOrange,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'AR Experience',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),

            Text(
              'AR (Augmented Reality) requires Google Play Services for AR (ARCore) which may not be available on all devices.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white54 : AppColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            // Options
            _buildOptionTile(
              icon: Iconsax.d_cube_scan,
              title: 'View 3D Model',
              subtitle: 'Interactive 3D view (Works on all devices)',
              color: AppColors.accentBlue,
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                _openFullscreen3D();
              },
            ),
            const SizedBox(height: 12),

            _buildOptionTile(
              icon: Iconsax.camera,
              title: 'Try AR Anyway',
              subtitle: 'Requires ARCore (May not work on all devices)',
              color: AppColors.accentGreen,
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                _launchGoogleAR();
              },
            ),
            const SizedBox(height: 12),

            _buildOptionTile(
              icon: Iconsax.document_download,
              title: 'Install ARCore',
              subtitle: 'Download from Google Play Store',
              color: AppColors.accentPurple,
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                _openARCorePlayStore();
              },
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white54 : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  void _launchGoogleAR() {
    final modelUrl = 'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Duck/glTF-Binary/Duck.glb';
    final arUrl = Uri.parse(
      'https://arvr.google.com/scene-viewer/1.0?file=${Uri.encodeComponent(modelUrl)}&mode=ar_preferred&title=${Uri.encodeComponent(widget.product.title)}',
    );

    canLaunchUrl(arUrl).then((canLaunch) {
      if (canLaunch) {
        launchUrl(arUrl, mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackbar('Could not launch AR. Please install ARCore.');
      }
    });
  }

  void _openARCorePlayStore() {
    final url = Uri.parse('https://play.google.com/store/apps/details?id=com.google.ar.core');
    canLaunchUrl(url).then((canLaunch) {
      if (canLaunch) {
        launchUrl(url, mode: LaunchMode.externalApplication);
      }
    });
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Iconsax.warning_2, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.accentOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show fullscreen 3D viewer
    if (_showFullscreen3D) {
      return Scaffold(
        body: SafeModelViewer(
          product: widget.product,
          onBack: _closeFullscreen3D,
          onError: _closeFullscreen3D,
        ),
      );
    }

    final isDark = Provider.of<ThemeProvider>(context).isDark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.primaryGradientDark : AppColors.primaryGradientLight,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: isDark ? Colors.white : AppColors.textDark,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'View in Your Space',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Product Preview
                      Container(
                        height: 250,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentBlue.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Image.asset(
                                widget.product.image,
                                fit: BoxFit.contain,
                                height: 180,
                                errorBuilder: (_, __, ___) => Icon(
                                  Iconsax.image,
                                  size: 60,
                                  color: isDark ? Colors.white24 : Colors.black26,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 16,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: AppColors.accentGradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Iconsax.d_cube_scan, color: Colors.white, size: 14),
                                    SizedBox(width: 6),
                                    Text(
                                      '3D Ready',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Product Info
                      Text(
                        widget.product.title,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textDark,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${widget.product.price}',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentBlue,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // View 3D Button
                      SizedBox(
                        width: double.infinity,
                        child: GlowButton(
                          text: 'View 3D Model',
                          icon: Iconsax.d_cube_scan,
                          onPressed: _openFullscreen3D,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // AR Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _tryLaunchAR,
                          icon: const Icon(Iconsax.camera),
                          label: const Text('Try AR Experience'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accentBlue,
                            side: const BorderSide(color: AppColors.accentBlue, width: 2),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Info Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.05) : Colors.blue.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.accentBlue.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Iconsax.info_circle,
                              color: AppColors.accentBlue,
                              size: 32,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'About AR Experience',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'AR uses your camera to place 3D models in your real environment. If AR is not supported on your device, you can still enjoy the interactive 3D model view.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark ? Colors.white54 : AppColors.textMuted,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}