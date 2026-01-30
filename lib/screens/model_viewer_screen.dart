import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../models/product.dart';

class ModelViewerScreen extends StatefulWidget {
  final Product product;

  const ModelViewerScreen({super.key, required this.product});

  @override
  State<ModelViewerScreen> createState() => _ModelViewerScreenState();
}

class _ModelViewerScreenState extends State<ModelViewerScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  bool _modelReady = false;
  
  late AnimationController _pulseController;
  Timer? _loadTimer;
  Timer? _readyTimer;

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
    super.dispose();
  }

  void _startLoading() {
    _loadTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _modelReady = true);
      }
    });

    _readyTimer = Timer(const Duration(milliseconds: 3500), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          // 3D Model Viewer with .glb
          if (_modelReady)
            Positioned.fill(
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
                shadowIntensity: 1,
                shadowSoftness: 1,
                exposure: 1.0,
              ),
            ),

          // Loading Overlay
          if (_isLoading)
            Positioned.fill(
              child: _buildLoadingOverlay(isDark),
            ),

          // Top Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopBar(isDark),
          ),

          // Bottom Info
          if (!_isLoading)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomInfo(isDark),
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
            // Animated Icon
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (_pulseController.value * 0.12),
                  child: Container(
                    padding: const EdgeInsets.all(28),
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
                      size: 45,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),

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

  Widget _buildTopBar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            (isDark ? const Color(0xFF0D1117) : Colors.white).withOpacity(0.95),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back Button
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
                    border: Border.all(
                      color: isDark ? Colors.white12 : Colors.black.withOpacity(0.05),
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    color: isDark ? Colors.white : AppColors.textDark,
                    size: 20,
                  ),
                ),
              ),

              // 3D Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Iconsax.d_cube_scan, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      '3D Model',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              // Placeholder for alignment
              const SizedBox(width: 44),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomInfo(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            (isDark ? const Color(0xFF0D1117) : Colors.white).withOpacity(0.95),
            Colors.transparent,
          ],
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Instructions
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Iconsax.finger_scan, size: 18, color: AppColors.accentBlue),
                  const SizedBox(width: 10),
                  Text(
                    'Drag to rotate',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : AppColors.textMuted,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    color: isDark ? Colors.white24 : Colors.black12,
                  ),
                  Icon(Iconsax.maximize_4, size: 18, color: AppColors.accentBlue),
                  const SizedBox(width: 10),
                  Text(
                    'Pinch to zoom',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Product Info
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${widget.product.price}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}