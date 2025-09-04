import 'package:camera/camera.dart';

class CameraFeedService {
  CameraFeedService._();
  static final instance = CameraFeedService._();

  CameraController? _controller;

  CameraController? get controller => _controller;

  Future<List<CameraDescription>> availableCamerasSafe() async {
    return await availableCameras();
  }

  Future<void> initialize(CameraDescription description) async {
    _controller = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    await _controller!.initialize();
  }

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }
}
