import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import 'selfie_image.dart';
import 'selfie_types.dart';

class _CameraPackageSelfie implements SelfieCamera {
  _CameraPackageSelfie(
    this._controller,
    this._cameras,
    this._description,
  );

  final CameraController _controller;
  final List<CameraDescription> _cameras;
  CameraDescription _description;

  @override
  bool get canSwitchCamera =>
      _cameras.any(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      ) &&
      _cameras.any(
        (camera) => camera.lensDirection == CameraLensDirection.back,
      );

  @override
  bool get isFrontCamera =>
      _description.lensDirection == CameraLensDirection.front;

  @override
  Widget buildPreview() => CameraPreview(_controller);

  @override
  Future<SelfieShot> capture() async {
    final file = await _controller.takePicture();
    final bytes = await file.readAsBytes();
    return SelfieShot(
      bytes: isFrontCamera ? mirrorSelfieImage(bytes) : bytes,
    );
  }

  @override
  Future<void> switchCamera() async {
    final targetDirection = isFrontCamera
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    final target = _cameras.firstWhere(
      (camera) => camera.lensDirection == targetDirection,
    );

    try {
      await _controller.setDescription(target);
      _description = target;
    } on CameraException catch (error) {
      debugPrint('Failed to switch selfie camera: $error');
      throw SelfieCameraException('Kamera gagal diganti. Silakan coba lagi.');
    }
  }

  @override
  Future<void> dispose() => _controller.dispose();
}

Future<SelfieCamera> openSelfieCamera({bool preferFrontCamera = true}) async {
  final cameras = await availableCameras();
  if (cameras.isEmpty) {
    throw SelfieCameraException('Tidak ada kamera di perangkat ini.');
  }

  final preferredDirection = preferFrontCamera
      ? CameraLensDirection.front
      : CameraLensDirection.back;
  final selected = cameras.firstWhere(
    (camera) => camera.lensDirection == preferredDirection,
    orElse: () => cameras.first,
  );

  final controller = CameraController(
    selected,
    ResolutionPreset.medium,
    enableAudio: false,
  );
  try {
    await controller.initialize();
  } on CameraException catch (error) {
    debugPrint('Failed to initialize selfie camera: $error');
    await _disposeAfterFailedInitialization(controller);
    throw SelfieCameraException(
      error.code == 'permissionDenied' || error.code == 'cameraPermission'
          ? 'Izin kamera belum diberikan. Absen butuh foto selfie.'
          : 'Kamera tidak bisa dibuka (${error.code}).',
    );
  } catch (error, stackTrace) {
    debugPrint('Unexpected selfie camera initialization failure: $error');
    debugPrintStack(stackTrace: stackTrace);
    await _disposeAfterFailedInitialization(controller);
    throw SelfieCameraException(
      'Kamera gagal dibuka. Tutup aplikasi lain yang memakai kamera, lalu coba lagi.',
    );
  }

  return _CameraPackageSelfie(controller, cameras, selected);
}

Future<void> _disposeAfterFailedInitialization(
  CameraController controller,
) async {
  try {
    await controller.dispose();
  } catch (error, stackTrace) {
    debugPrint(
      'Failed to dispose selfie camera after initialization error: $error',
    );
    debugPrintStack(stackTrace: stackTrace);
  }
}
