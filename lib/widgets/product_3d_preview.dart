import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../models/product.dart';

class Product3DPreview extends StatefulWidget {
  final Product product;
  final VoidCallback? onARTap;

  const Product3DPreview({
    super.key,
    required this.product,
    this.onARTap,
  });

  @override
  State<Product3DPreview> createState() => _Product3DPreviewState();
}

class _Product3DPreviewState extends State<Product3DPreview>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _rotationX = 0;
  double _rotationY = 0;
  double _lastRotationX = 0;
  double _lastRotationY = 0;
  bool _isUserInteracting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _isUserInteracting = true;
      _lastRotationX = _rotationX;
      _lastRotationY = _rotationY;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _rotationY = _lastRotationY + details.localPosition.dx * 0.01;
      _rotationX = (_lastRotationX - details.localPosition.dy * 0.005)
          .clamp(-0.3, 0.3);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _isUserInteracting = false;
      _lastRotationX = _rotationX;
      _lastRotationY = _rotationY;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.accentBlue.withOpacity(0.08),
            AppColors.accentPurple.withOpacity(0.05),
            (isDark ? AppColors.backgroundDark : Colors.white).withOpacity(0.9),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Animated Background Grid
          Positioned.fill(
            child: CustomPaint(
              painter: _GridPainter(isDark: isDark),
            ),
          ),

          // 3D Product Image with rotation
          Center(
            child: GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final autoRotation = _isUserInteracting
                      ? 0.0
                      : _controller.value * 2 * math.pi;

                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001) // Perspective
                      ..rotateX(_rotationX)
                      ..rotateY(_rotationY + autoRotation * 0.1),
                    child: child,
                  );
                },
                child: _buildProductImage(isDark),
              ),
            ),
          ),

          // 3D Badge
          Positioned(
            top: 60,
            right: 20,
            child: _build3DBadge(isDark),
          ),

          // AR Button
          Positioned(
            bottom: 80,
            right: 20,
            child: _buildARButton(isDark),
          ),

          // Instructions
          Positioned(
            bottom: 80,
            left: 20,
            child: _buildInstructions(isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(bool isDark) {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: 280,
        maxHeight: 280,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.2),
            blurRadius: 30,
            spreadRadius: 5,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: (isDark ? Colors.black : Colors.grey).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          widget.product.image,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Iconsax.image,
              size: 60,
              color: isDark ? Colors.white24 : Colors.black26,
            ),
          ),
        ),
      ),
    );
  }

  Widget _build3DBadge(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
        children: [
          const Icon(Iconsax.d_cube_scan, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          const Text(
            '3D Preview',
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

  Widget _buildARButton(bool isDark) {
    return GestureDetector(
      onTap: widget.onARTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.accentGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Icon(
          Iconsax.camera,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildInstructions(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: (isDark ? Colors.black : Colors.white).withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Iconsax.finger_scan,
            size: 16,
            color: isDark ? Colors.white70 : AppColors.textMuted,
          ),
          const SizedBox(width: 6),
          Text(
            'Drag to rotate',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// Grid background painter
class _GridPainter extends CustomPainter {
  final bool isDark;

  _GridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.03)
      ..strokeWidth = 1;

    const spacing = 30.0;

    // Vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}