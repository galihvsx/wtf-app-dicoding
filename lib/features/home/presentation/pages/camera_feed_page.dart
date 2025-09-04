import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:whatthefood/shared/services/services.dart';

class CameraFeedPage extends StatefulWidget {
  const CameraFeedPage({super.key});

  @override
  State<CameraFeedPage> createState() => _CameraFeedPageState();
}

class _CameraFeedPageState extends State<CameraFeedPage>
    with WidgetsBindingObserver {
  CameraDescription? _selected;
  String? _error;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  Future<void> _init() async {
    try {
      final cams = await Services.camera.availableCamerasSafe();
      if (cams.isEmpty) {
        setState(() => _error = 'No cameras available');
        return;
      }
      _selected = cams.first;
      await Services.camera.initialize(_selected!);
      if (mounted) setState(() {});
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = Services.camera.controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed && _selected != null) {
      Services.camera.initialize(_selected!);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Services.camera.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    if (_isCapturing) return;

    final controller = Services.camera.controller;
    if (controller == null || !controller.value.isInitialized) return;

    setState(() => _isCapturing = true);

    try {
      final image = await controller.takePicture();
      if (!mounted) return;

      // Navigate to photo picker with captured image
      Navigator.of(
        context,
      ).pushReplacementNamed('/picker', arguments: image.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to capture photo: $e')));
    } finally {
      if (mounted) {
        setState(() => _isCapturing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Services.camera.controller;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Camera'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          // Camera Preview
          if (_error != null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else if (controller == null || !controller.value.isInitialized)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller.value.previewSize!.height,
                  height: controller.value.previewSize!.width,
                  child: CameraPreview(controller),
                ),
              ),
            ),

          // Camera Controls Overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: _buildCameraControls(colorScheme),
            ),
          ),

          // Top Controls
          Positioned(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
            left: 16,
            right: 16,
            child: _buildTopControls(),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraControls(ColorScheme colorScheme) {
    final controller = Services.camera.controller;
    final canCapture =
        controller != null && controller.value.isInitialized && !_isCapturing;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Gallery Button
        _buildControlButton(
          onPressed: () {
            Navigator.of(context).pushReplacementNamed('/picker');
          },
          icon: Icons.photo_library_outlined,
          size: 48,
        ),

        // Shutter Button
        GestureDetector(
          onTap: canCapture ? _capturePhoto : null,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: canCapture ? Colors.white : Colors.grey[600],
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: _isCapturing
                ? const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    ),
                  )
                : const Icon(Icons.camera_alt, color: Colors.black, size: 32),
          ),
        ),

        // Settings/Switch Camera Button
        _buildControlButton(
          onPressed: canCapture ? _switchCamera : null,
          icon: Icons.flip_camera_ios_outlined,
          size: 48,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required double size,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withValues(alpha: 0.5),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: size * 0.5),
      ),
    );
  }

  Widget _buildTopControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.black.withValues(alpha: 0.5),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.flash_off, color: Colors.white, size: 16),
              SizedBox(width: 4),
              Text('Auto', style: TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.black.withValues(alpha: 0.5),
          ),
          child: const Text(
            'Food Recognition',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _switchCamera() async {
    try {
      final cameras = await Services.camera.availableCamerasSafe();
      if (cameras.length < 2) return;

      final currentIndex = cameras.indexOf(_selected!);
      final nextIndex = (currentIndex + 1) % cameras.length;
      _selected = cameras[nextIndex];

      await Services.camera.dispose();
      await Services.camera.initialize(_selected!);

      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    }
  }
}
