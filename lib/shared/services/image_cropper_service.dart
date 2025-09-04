import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';

class ImageCropperService {
  ImageCropperService._();
  static final instance = ImageCropperService._();
  final _cropper = ImageCropper();
  bool _isCropping = false;

  Future<File?> cropImage({
    required String path,
    double? ratioX,
    double? ratioY,
  }) async {
    if (_isCropping) {
      return null;
    }

    try {
      _isCropping = true;
      final result = await _cropper.cropImage(
        sourcePath: path,
        aspectRatio: ratioX != null && ratioY != null
            ? CropAspectRatio(ratioX: ratioX, ratioY: ratioY)
            : null,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: const Color(0xFF2E7D32),
            toolbarWidgetColor: Colors.white,
            backgroundColor: Colors.black,
            activeControlsWidgetColor: Colors.white,
            dimmedLayerColor: Colors.black54,
            cropFrameColor: const Color(0xFF2E7D32),
            cropGridColor: Colors.white70,
            showCropGrid: true,
            lockAspectRatio: ratioX != null && ratioY != null,
            hideBottomControls: false,
          ),
          IOSUiSettings(
            title: 'Crop Image',
            doneButtonTitle: 'Done',
            cancelButtonTitle: 'Cancel',
          ),
        ],
      );
      if (result == null) return null;
      return File(result.path);
    } catch (e) {
      return null;
    } finally {
      _isCropping = false;
    }
  }
}
