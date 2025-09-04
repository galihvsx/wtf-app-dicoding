import 'package:whatthefood/shared/services/camera_feed_service.dart';
import 'package:whatthefood/shared/services/firebase_model_service.dart';
import 'package:whatthefood/shared/services/gemini_service.dart';
import 'package:whatthefood/shared/services/image_cropper_service.dart';
import 'package:whatthefood/shared/services/image_picker_service.dart';
import 'package:whatthefood/shared/services/mealdb_service.dart';
import 'package:whatthefood/shared/services/tflite_service.dart';

class Services {
  Services._();
  static final picker = ImagePickerService.instance;
  static final cropper = ImageCropperService.instance;
  static final camera = CameraFeedService.instance;
  static final firebaseModel = FirebaseModelService.instance;
  static final tflite = TfliteService.instance;
  static final mealDb = MealDbService.instance;
  static final nutrition = GeminiService.instance;
}
