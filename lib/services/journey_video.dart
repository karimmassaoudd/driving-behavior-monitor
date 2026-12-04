import 'dart:io';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';

/// A session may contain one optional, silent recording stored on the device.
class JourneyVideo {
  CameraController? _camera;
  String? savedPath;
  bool get recording => _camera?.value.isRecordingVideo ?? false;

  Future<void> start() async {
    if (savedPath != null) throw StateError('A recording already exists for this session.');
    final cameras = await availableCameras();
    if (cameras.isEmpty) throw StateError('No camera is available.');
    final description = cameras.firstWhere((camera) => camera.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);
    final camera = CameraController(description, ResolutionPreset.medium, enableAudio: false);
    _camera = camera;
    try {
      await camera.initialize();
      await camera.startVideoRecording();
    } catch (_) {
      await camera.dispose();
      _camera = null;
      rethrow;
    }
  }

  Future<void> stop() async {
    final camera = _camera;
    if (camera == null) return;
    _camera = null;
    try {
      if (camera.value.isRecordingVideo) {
        final recording = await camera.stopVideoRecording();
        final directory = await getApplicationDocumentsDirectory();
        final destination = '${directory.path}/journey_${DateTime.now().microsecondsSinceEpoch}.mp4';
        await File(recording.path).copy(destination);
        savedPath = destination;
      }
    } finally {
      await camera.dispose();
    }
  }
}
