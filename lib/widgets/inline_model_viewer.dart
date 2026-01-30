import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../models/product.dart';

class InlineModelViewer extends StatefulWidget {
  final Product product;

  const InlineModelViewer({
    super.key,
    required this.product,
  });

  @override
  State<InlineModelViewer> createState() => _InlineModelViewerState();
}

class _InlineModelViewerState extends State<InlineModelViewer>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  bool _hasError = false;
  bool _modelReady = false;
  
  late AnimationController _pulseController;
  Timer? _loadTimer;
  Timer? _readyTimer;
  Timer? _errorTimer;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);

    _startLoading();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _loadTimer?.cancel();
    _readyTimer?.cancel();
    _errorTimer?.cancel();
    super.dispose();
  }

  void _startLoading() {
    // Show model after delay (let WebView initialize)
    _loadTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _modelReady = true);
      }
    });

    // Hide loading overlay
    _readyTimer = Timer(const Duration(milliseconds: 3500), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });

    // Error timeout (if still loading after 25 seconds)
    _errorTimer = Timer(const Duration(seconds: 25), () {
      if (mounted && _isLoading) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;

    if (_hasError) {
      return _buildErrorView(isDark);
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FA),
      child: Stack(
        children: [
          // Real 3D Model Viewer with .glb
          if (_modelReady)
            Positioned.fill(
              child: ClipRRect(
                child: ModelViewer(
                  backgroundColor: isDark 
                      ? const Color(0xFF0D1117) 
                      : const Color(0xFFF8F9FA),
                  src: widget.product.model3D,
                  alt: widget.product.title,
                  ar: false,
                  autoRotate: true,
                  autoRotateDelay: 0,
                  rotationPerSecond: '25deg',
                  cameraControls: true,
                  disableZoom: false,
                  disablePan: false,
                  loading: Loading.lazy,
                  reveal: Reveal.auto,
                  cameraOrbit: '0deg 75deg 105%',
                  minCameraOrbit: 'auto 0deg auto',
                  maxCameraOrbit: 'auto 180deg auto',
                  interpolationDecay: 100,
                  shadowIntensity: 1,
                  shadowSoftness: 1,
                  exposure: 1.0,
                ),
              ),
            ),

          // Loading Overlay
          if (_isLoading)
            Positioned.fill(
              child: _buildLoadingOverlay(isDark),
            ),

          // 3D Badge
          if (!_isLoading)
            Positioned(
              top: 55,
              right: 16,
              child: _build3DBadge(),
            ),

          // Interaction Hint
          if (!_isLoading)
            Positioned(
              bottom: 75,
              left: 0,
              right: 0,
              child: _buildInteractionHint(isDark),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay(bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FA),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated 3D Icon
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (_pulseController.value * 0.12),
                  child: Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.accentGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentBlue.withOpacity(
                            0.35 + (_pulseController.value * 0.25),
                          ),
                          blurRadius: 35 + (_pulseController.value * 15),
                          spreadRadius: 8 + (_pulseController.value * 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Iconsax.d_cube_scan,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 35),

            // Loading Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final delay = index * 0.25;
                    final value = ((_pulseController.value + delay) % 1.0);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accentBlue.withOpacity(0.25 + (value * 0.75)),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build3DBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Iconsax.d_cube_scan, color: Colors.white, size: 15),
          SizedBox(width: 6),
          Text(
            '3D Model',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionHint(bool isDark) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: (isDark ? Colors.black : Colors.white).withOpacity(0.85),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconsax.finger_scan, size: 16, color: AppColors.accentBlue),
            const SizedBox(width: 8),
            Text(
              'Drag to rotate',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : AppColors.textMuted,
              ),
            ),
            Container(
              width: 1,
              height: 14,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: isDark ? Colors.white24 : Colors.black12,
            ),
            Icon(Iconsax.maximize_4, size: 16, color: AppColors.accentBlue),
            const SizedBox(width: 8),
            Text(
              'Pinch to zoom',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FA),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentOrange.withOpacity(0.1),
              ),
              child: Icon(
                Iconsax.warning_2,
                color: AppColors.accentOrange,
                size: 45,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '3D Model Unavailable',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please check your connection',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white54 : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}