import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../models/product.dart';
import '../widgets/glow_button.dart';

class ARFullscreenView extends StatefulWidget {
  final Product product;

  const ARFullscreenView({super.key, required this.product});

  @override
  State<ARFullscreenView> createState() => _ARFullscreenViewState();
}

class _ARFullscreenViewState extends State<ARFullscreenView> with TickerProviderStateMixin {
  bool _showControls = true;
  bool _cameraPermissionGranted = false;
  bool _isLoading = true;
  bool _showModel = false;
  bool _hasError = false;
  String _loadingMessage = 'Initializing AR View...';
  
  late AnimationController _rotationController;
  Timer? _loadingTimer;
  Timer? _safetyTimer;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    _checkCameraPermission();
    _startLoading();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _loadingTimer?.cancel();
    _safetyTimer?.cancel();
    super.dispose();
  }

  void _startLoading() {
    // Stage 1
    _loadingTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _loadingMessage = 'Loading 3D model...');
    });

    // Stage 2
    Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _loadingMessage = 'Preparing AR environment...');
    });

    // Stage 3 - Show model
    Timer(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _showModel = true;
        });
      }
    });

    // Stage 4 - Complete loading
    Timer(const Duration(milliseconds: 3000), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadingMessage = '';
        });
      }
    });

    // Safety timeout
    _safetyTimer = Timer(const Duration(seconds: 20), () {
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
      _hasError = false;
      _showModel = false;
      _loadingMessage = 'Retrying...';
    });
    _startLoading();
  }

  Future<void> _checkCameraPermission() async {
    final status = await Permission.camera.status;
    if (mounted) {
      setState(() {
        _cameraPermissionGranted = status.isGranted;
      });
    }
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    
    if (mounted) {
      setState(() {
        _cameraPermissionGranted = status.isGranted;
      });
    }

    if (status.isPermanentlyDenied) {
      _showSettingsDialog();
    } else if (status.isGranted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Iconsax.tick_circle, color: Colors.white),
              SizedBox(width: 12),
              Text('Camera permission granted!'),
            ],
          ),
          backgroundColor: AppColors.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showSettingsDialog() {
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
              child: const Icon(Iconsax.setting, color: AppColors.accentOrange),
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
          'Camera permission was denied. Please enable it in settings to use AR.',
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
              backgroundColor: AppColors.accentOrange,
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

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: WillPopScope(
        onWillPop: () async {
          Navigator.pop(context);
          return false;
        },
        child: GestureDetector(
          onTap: () {
            if (!_isLoading && !_hasError) {
              setState(() => _showControls = !_showControls);
            }
          },
          child: Stack(
            children: [
              // Model Viewer
              if (_showModel && !_hasError)
                Positioned.fill(
                  child: _buildModelViewer(isDark),
                ),

              // Loading View
              if (_isLoading && !_hasError)
                Positioned.fill(
                  child: _buildLoadingView(isDark),
                ),

              // Error View
              if (_hasError)
                Positioned.fill(
                  child: _buildErrorView(isDark),
                ),

              // Top Controls
              if (_showControls && !_isLoading && !_hasError)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _buildTopControls(isDark),
                ),

              // Bottom Controls
              if (_showControls && !_isLoading && !_hasError)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildBottomControls(isDark),
                ),

              // Always show close button during loading
              if (_isLoading || _hasError)
                Positioned(
                  top: 0,
                  left: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: _buildControlButton(
                        icon: Icons.close,
                        isDark: isDark,
                        onTap: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModelViewer(bool isDark) {
    return Container(
      color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      child: ModelViewer(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        src: widget.product.model3D,
        alt: widget.product.title,
        ar: true,
        arModes: const ['scene-viewer', 'webxr', 'quick-look'],
        arScale: ArScale.auto,
        autoRotate: true,
        cameraControls: true,
        loading: Loading.lazy,
        poster: widget.product.image,
        scale: '1 1 1',
        minFieldOfView: '25deg',
        maxFieldOfView: '45deg',
      ),
    );
  }

  Widget _buildLoadingView(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.backgroundDark, AppColors.surfaceDark]
              : [AppColors.backgroundLight, Colors.white],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Logo
            RotationTransition(
              turns: _rotationController,
              child: Container(
                padding: const EdgeInsets.all(28),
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
                  size: 44,
                ),
              ),
            ),
            const SizedBox(height: 36),
            
            // Product Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                widget.product.title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 16),
            
            // Loading Message
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _loadingMessage,
                key: ValueKey(_loadingMessage),
                style: TextStyle(
                  fontSize: 15,
                  color: isDark ? Colors.white70 : AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Progress Bar
            SizedBox(
              width: 180,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  backgroundColor: isDark ? Colors.white12 : Colors.black12,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentBlue),
                  minHeight: 5,
                ),
              ),
            ),
            const SizedBox(height: 40),
            
            // Tip
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Iconsax.info_circle, color: AppColors.accentCyan, size: 20),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'Use good lighting for best AR experience',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.white60 : AppColors.textMuted,
                      ),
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

  Widget _buildErrorView(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.backgroundDark, AppColors.surfaceDark]
              : [AppColors.backgroundLight, Colors.white],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentRed.withOpacity(0.1),
              ),
              child: Icon(
                Iconsax.warning_2,
                color: AppColors.accentRed,
                size: 50,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Unable to Load AR View',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: Text(
                'There was an error loading the 3D model. Please try again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white54 : AppColors.textMuted,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Go Back'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? Colors.white70 : AppColors.textDark,
                    side: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Iconsax.refresh, size: 18),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopControls(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            (isDark ? Colors.black : Colors.white).withOpacity(0.7),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildControlButton(
                icon: Icons.close,
                isDark: isDark,
                onTap: () => Navigator.pop(context),
              ),
              _buildControlButton(
                icon: Iconsax.info_circle,
                isDark: isDark,
                onTap: () => _showProductInfo(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            (isDark ? AppColors.backgroundDark : Colors.white).withOpacity(0.95),
          ],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Instructions
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Iconsax.finger_scan, color: AppColors.accentCyan, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Drag to rotate • Pinch to zoom',
                    style: TextStyle(color: isDark ? Colors.white70 : AppColors.textMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Product Info and AR Button
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '\$${widget.product.price}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                GlowButton(
                  text: 'View in AR',
                  icon: Iconsax.d_cube_scan,
                  onPressed: () {
                    if (!_cameraPermissionGranted) {
                      _requestCameraPermission();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Row(
                            children: [
                              Icon(Iconsax.info_circle, color: Colors.white),
                              SizedBox(width: 12),
                              Expanded(child: Text('Tap the AR icon on the model to place it in your space')),
                            ],
                          ),
                          backgroundColor: AppColors.accentBlue,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          duration: const Duration(seconds: 4),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? Colors.black.withOpacity(0.5) : Colors.white.withOpacity(0.9),
          border: Border.all(color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
        ),
        child: Icon(icon, color: isDark ? Colors.white : AppColors.textDark, size: 22),
      ),
    );
  }

  void _showProductInfo() {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.product.title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.product.category,
                    style: const TextStyle(color: AppColors.accentBlue, fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Iconsax.star5, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text(
                  '${widget.product.rating}',
                  style: TextStyle(color: isDark ? Colors.white : AppColors.textDark, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '\$${widget.product.price}',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.accentBlue,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.product.description,
              style: TextStyle(fontSize: 14, height: 1.6, color: isDark ? Colors.white70 : AppColors.textMuted),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}