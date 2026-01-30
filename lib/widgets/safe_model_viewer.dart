import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../models/product.dart';

class SafeModelViewer extends StatefulWidget {
  final Product product;
  final VoidCallback? onError;
  final VoidCallback? onBack;

  const SafeModelViewer({
    super.key,
    required this.product,
    this.onError,
    this.onBack,
  });

  @override
  State<SafeModelViewer> createState() => _SafeModelViewerState();
}

class _SafeModelViewerState extends State<SafeModelViewer> {
  bool _isLoading = true;
  bool _showModel = false;
  bool _hasError = false;
  String _loadingText = 'Preparing 3D Model...';
  Timer? _loadingTimer;
  Timer? _showModelTimer;
  Timer? _errorTimer;

  @override
  void initState() {
    super.initState();
    _startLoadingSequence();
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    _showModelTimer?.cancel();
    _errorTimer?.cancel();
    super.dispose();
  }

  void _startLoadingSequence() {
    // Step 1: Update loading text
    _loadingTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _loadingText = 'Loading 3D assets...');
      }
    });

    // Step 2: Show model after delay (gives WebView time to initialize)
    _showModelTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _loadingText = 'Rendering model...';
          _showModel = true;
        });
      }
    });

    // Step 3: Hide loading overlay
    Timer(const Duration(milliseconds: 3500), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });

    // Safety: If still loading after 20 seconds, show error
    _errorTimer = Timer(const Duration(seconds: 20), () {
      if (mounted && _isLoading) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    });
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _showModel = false;
      _hasError = false;
      _loadingText = 'Retrying...';
    });
    
    _loadingTimer?.cancel();
    _showModelTimer?.cancel();
    _errorTimer?.cancel();
    
    _startLoadingSequence();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;

    if (_hasError) {
      return _buildErrorView(isDark);
    }

    return Container(
      color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      child: Stack(
        children: [
          // 3D Model - Only render when ready
          if (_showModel)
            Positioned.fill(
              child: _build3DModel(isDark),
            ),

          // Loading Overlay
          if (_isLoading)
            Positioned.fill(
              child: _buildLoadingOverlay(isDark),
            ),

          // Back Button (always visible)
          Positioned(
            top: 50,
            left: 16,
            child: _buildBackButton(isDark),
          ),

          // 3D Badge
          if (!_isLoading)
            Positioned(
              top: 50,
              right: 16,
              child: _build3DBadge(),
            ),

          // Instructions (show after loading)
          if (!_isLoading && !_hasError)
            Positioned(
              bottom: 80,
              left: 20,
              right: 20,
              child: _buildInstructions(isDark),
            ),
        ],
      ),
    );
  }

  Widget _build3DModel(bool isDark) {
    return ModelViewer(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      src: widget.product.model3D,
      alt: widget.product.title,
      ar: false, // Disable AR to prevent crashes
      autoRotate: true,
      autoRotateDelay: 0,
      rotationPerSecond: '30deg',
      cameraControls: true,
      disableZoom: false,
      disablePan: false,
      disableTap: false,
      loading: Loading.lazy, // Lazy loading to prevent memory issues
      reveal: Reveal.auto,
      poster: widget.product.image,
      innerModelViewerHtml: '''
        <style>
          model-viewer {
            --poster-color: transparent;
            --progress-bar-color: #6C63FF;
          }
        </style>
      ''',
    );
  }

  Widget _buildLoadingOverlay(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            (isDark ? AppColors.backgroundDark : Colors.white),
            (isDark ? AppColors.surfaceDark : Colors.grey.shade100),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated 3D Icon
            _buildAnimatedIcon(),
            const SizedBox(height: 32),

            // Loading Text
            Text(
              _loadingText,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),

            // Progress Bar
            SizedBox(
              width: 200,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  backgroundColor: isDark ? Colors.white12 : Colors.black12,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentBlue),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Cancel Button
            TextButton.icon(
              onPressed: widget.onBack,
              icon: Icon(
                Icons.arrow_back,
                size: 18,
                color: isDark ? Colors.white54 : AppColors.textMuted,
              ),
              label: Text(
                'Back to Photo',
                style: TextStyle(
                  color: isDark ? Colors.white54 : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value * 2 * 3.14159,
          child: child,
        );
      },
      onEnd: () {
        if (mounted && _isLoading) {
          setState(() {}); // Restart animation
        }
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.accentGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.4),
              blurRadius: 30,
              spreadRadius: 10,
            ),
          ],
        ),
        child: const Icon(
          Iconsax.d_cube_scan,
          color: Colors.white,
          size: 40,
        ),
      ),
    );
  }

  Widget _buildErrorView(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            (isDark ? AppColors.backgroundDark : Colors.white),
            (isDark ? AppColors.surfaceDark : Colors.grey.shade100),
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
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
                  size: 50,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '3D Model Loading Issue',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'The 3D model is taking too long to load. This might be due to slow connection or device limitations.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white54 : AppColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: widget.onBack,
                    icon: const Icon(Iconsax.image, size: 18),
                    label: const Text('View Photo'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white70 : AppColors.textDark,
                      side: BorderSide(
                        color: isDark ? Colors.white24 : Colors.black12,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Iconsax.refresh, size: 18),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton(bool isDark) {
    return GestureDetector(
      onTap: widget.onBack,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? Colors.black.withOpacity(0.5) : Colors.white.withOpacity(0.9),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(
          Icons.arrow_back_ios_new,
          color: isDark ? Colors.white : AppColors.textDark,
          size: 20,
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
            color: AppColors.accentBlue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Iconsax.d_cube_scan, color: Colors.white, size: 16),
          SizedBox(width: 6),
          Text(
            '3D Model',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? Colors.black.withOpacity(0.6) : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildInstruction(
            icon: Iconsax.finger_scan,
            text: 'Drag to rotate',
            isDark: isDark,
          ),
          Container(
            width: 1,
            height: 30,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: isDark ? Colors.white24 : Colors.black12,
          ),
          _buildInstruction(
            icon: Iconsax.maximize_4,
            text: 'Pinch to zoom',
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildInstruction({
    required IconData icon,
    required String text,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.accentBlue,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white70 : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}