import 'dart:io';
import 'package:image_picker/image_picker.dart';

class ImagePickerService {
  ImagePickerService._();
  static final instance = ImagePickerService._();
  final _picker = ImagePicker();

  Future<XFile?> pickFromGallery() =>
      _picker.pickImage(source: ImageSource.gallery, imageQuality: 95);
  Future<XFile?> pickFromCamera() =>
      _picker.pickImage(source: ImageSource.camera, imageQuality: 95);

  Future<File?> pickAsFileFromGallery() async {
    final x = await pickFromGallery();
    return x != null ? File(x.path) : null;
  }

  Future<File?> pickAsFileFromCamera() async {
    final x = await pickFromCamera();
    return x != null ? File(x.path) : null;
  }
}
