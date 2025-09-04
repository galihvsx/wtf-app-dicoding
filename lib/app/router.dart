import 'package:flutter/material.dart';
import 'package:whatthefood/features/home/presentation/pages/camera_feed_page.dart';
import 'package:whatthefood/features/picker/presentation/photo_picker_page.dart';
import 'package:whatthefood/features/food_recognition/presentation/result_page.dart';
import 'package:whatthefood/features/food_details/presentation/detail_page.dart';

class AppRouter {
  const AppRouter._();

  static const cameraFeed = '/camera';
  static const picker = '/picker';
  static const result = '/result';
  static const detail = '/detail';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case cameraFeed:
        return MaterialPageRoute(builder: (_) => const CameraFeedPage());
      case picker:
        return MaterialPageRoute(
          builder: (_) =>
              PhotoPickerPage(initialImagePath: settings.arguments as String?),
        );
      case result:
        return MaterialPageRoute(
          builder: (_) => ResultPage(imagePath: settings.arguments as String?),
        );
      case detail:
        return MaterialPageRoute(
          builder: (_) =>
              DetailPage(foodName: (settings.arguments ?? '') as String),
        );
      default:
        return null;
    }
  }
}
