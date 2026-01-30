import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart'; // Added import

import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../models/product.dart';

class ARCameraScreen extends StatefulWidget {
  final Product product;

  const ARCameraScreen({super.key, required this.product});

  @override
  State<ARCameraScreen> createState() => _ARCameraScreenState();
}

class _ARCameraScreenState extends State<ARCameraScreen>
    with TickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraReady = false;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  // Product transform
  Offset _position = Offset.zero;
  double _scale = 1.0;
  Offset _lastFocalPoint = Offset.zero;
  double _lastScale = 1.0;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);

    _initializeCamera();
  }

  @override
  void dispose() {
    _disposeCamera();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _disposeCamera() async {
    if (_cameraController != null) {
      if (_cameraController!.value.isInitialized) {
        await _cameraController!.dispose();
      }
      _cameraController = null;
    }
  }

  Future<void> _initializeCamera() async {
    try {
      // Request camera permission
      final status = await Permission.camera.request();

      if (!status.isGranted) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _errorMessage = 'Camera permission is required';
            _isLoading = false;
          });
        }
        return;
      }

      // Get cameras
      _cameras = await availableCameras();

      if (_cameras == null || _cameras!.isEmpty) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _errorMessage = 'No camera found on device';
            _isLoading = false;
          });
        }
        return;
      }

      // Find back camera
      CameraDescription? backCamera;
      for (var camera in _cameras!) {
        if (camera.lensDirection == CameraLensDirection.back) {
          backCamera = camera;
          break;
        }
      }
      backCamera ??= _cameras!.first;

      // Initialize camera with lower resolution to prevent crash
      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.medium, // Use medium to prevent memory issues
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();

      // Set focus mode
      if (_cameraController!.value.isInitialized) {
        await _cameraController!.setFocusMode(FocusMode.auto);
      }

      if (mounted) {
        setState(() {
          _isCameraReady = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Camera error: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Failed to start camera';
          _isLoading = false;
        });
      }
    }
  }

  void _resetPosition() {
    setState(() {
      _position = Offset.zero;
      _scale = 1.0;
    });
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _lastFocalPoint = details.focalPoint;
    _lastScale = _scale;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Move
      _position += details.focalPoint - _lastFocalPoint;
      _lastFocalPoint = details.focalPoint;

      // Scale
      _scale = (_lastScale * details.scale).clamp(0.4, 2.5);
    });
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    _lastScale = _scale;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera or Error/Loading
          Positioned.fill(
            child: _buildMainView(),
          ),

          // Product Overlay (only when camera is ready)
          if (_isCameraReady && !_isLoading && !_hasError)
            Positioned.fill(
              child: GestureDetector(
                onScaleStart: _handleScaleStart,
                onScaleUpdate: _handleScaleUpdate,
                onScaleEnd: _handleScaleEnd,
                behavior: HitTestBehavior.translucent,
                child: Stack(
                  children: [
                    // AR Grid
                    Positioned.fill(
                      child: CustomPaint(painter: _ARGridPainter()),
                    ),

                    // 3D Model - NO SHADOW, NO AUTO-ROTATE
                    Positioned(
                      left: size.width / 2 - 100 + _position.dx,
                      top: size.height / 2 - 100 + _position.dy,
                      child: Transform.scale(
                        scale: _scale,
                        child: _buildProductWidget(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Top Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopBar(),
          ),

          // Bottom Controls
          if (_isCameraReady && !_isLoading && !_hasError)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomControls(),
            ),

          // Instructions
          if (_isCameraReady && !_isLoading && !_hasError)
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: _buildInstructions(),
            ),
        ],
      ),
    );
  }

  Widget _buildMainView() {
    if (_isLoading) {
      return _buildLoading();
    }

    if (_hasError) {
      return _buildError();
    }

    if (!_isCameraReady || _cameraController == null || !_cameraController!.value.isInitialized) {
      return _buildLoading();
    }

    return CameraPreview(_cameraController!);
  }

  // 3D Model widget - Clean, no shadow, static (user moves it)
  // 3D Model widget - Transparent background, no shadow, static (user moves it)
Widget _buildProductWidget() {
  return SizedBox(
    width: 200,
    height: 200,
    child: ModelViewer(
      backgroundColor: Colors.transparent, // Transparent background
      src: widget.product.model3D,
      alt: widget.product.title,
      ar: false,
      autoRotate: false,
      autoRotateDelay: 0,
      cameraControls: true,
      disableZoom: true,
      loading: Loading.lazy,
      reveal: Reveal.auto,
      shadowIntensity: 0,
      shadowSoftness: 0,
    ),
  );
}

  Widget _buildLoading() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 0.9 + (_pulseController.value * 0.15),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.accentGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentBlue.withOpacity(
                            0.4 + (_pulseController.value * 0.3),
                          ),
                          blurRadius: 35,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Iconsax.camera,
                      color: Colors.white,
                      size: 45,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 35),
            const Text(
              'Starting Camera',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final value = ((_pulseController.value + index * 0.25) % 1.0);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accentBlue.withOpacity(0.3 + (value * 0.7)),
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

  Widget _buildError() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accentRed.withOpacity(0.15),
                ),
                child: Icon(
                  Iconsax.camera_slash,
                  color: AppColors.accentRed,
                  size: 50,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Camera Unavailable',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _hasError = false;
                  });
                  _initializeCamera();
                },
                icon: const Icon(Iconsax.refresh, size: 20),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Go Back',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.7),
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
              _buildTopButton(
                icon: Icons.close,
                onTap: () => Navigator.pop(context),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.camera, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'AR View',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              _buildTopButton(
                icon: Iconsax.refresh,
                onTap: _resetPosition,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.5),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withOpacity(0.85),
            Colors.black.withOpacity(0.5),
            Colors.transparent,
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Product Info Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 55,
                      height: 55,
                      color: Colors.white,
                      padding: const EdgeInsets.all(6),
                      child: Image.asset(
                        widget.product.image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Iconsax.image,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.product.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${widget.product.price}',
                          style: const TextStyle(
                            color: AppColors.accentBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Scale Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildScaleButton(
                  icon: Icons.remove,
                  onTap: () {
                    setState(() {
                      _scale = (_scale - 0.15).clamp(0.4, 2.5);
                    });
                  },
                ),
                const SizedBox(width: 18),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(_scale * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                _buildScaleButton(
                  icon: Icons.add,
                  onTap: () {
                    setState(() {
                      _scale = (_scale + 0.15).clamp(0.4, 2.5);
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScaleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.accentGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildInstructions() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.55),
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconsax.finger_scan, color: Colors.white70, size: 16),
            SizedBox(width: 8),
            Text(
              'Drag to move',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(width: 14),
            Icon(Iconsax.maximize_4, color: Colors.white70, size: 16),
            SizedBox(width: 8),
            Text(
              'Pinch to resize',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// AR Grid Painter
class _ARGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;

    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Focus corners
    final cornerPaint = Paint()
      ..color = AppColors.accentBlue.withOpacity(0.6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final cy = size.height / 2;
    const s = 95.0;
    const l = 22.0;

    // Top-left
    canvas.drawLine(Offset(cx - s, cy - s), Offset(cx - s + l, cy - s), cornerPaint);
    canvas.drawLine(Offset(cx - s, cy - s), Offset(cx - s, cy - s + l), cornerPaint);

    // Top-right
    canvas.drawLine(Offset(cx + s, cy - s), Offset(cx + s - l, cy - s), cornerPaint);
    canvas.drawLine(Offset(cx + s, cy - s), Offset(cx + s, cy - s + l), cornerPaint);

    // Bottom-left
    canvas.drawLine(Offset(cx - s, cy + s), Offset(cx - s + l, cy + s), cornerPaint);
    canvas.drawLine(Offset(cx - s, cy + s), Offset(cx - s, cy + s - l), cornerPaint);

    // Bottom-right
    canvas.drawLine(Offset(cx + s, cy + s), Offset(cx + s - l, cy + s), cornerPaint);
    canvas.drawLine(Offset(cx + s, cy + s), Offset(cx + s, cy + s - l), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}