import 'dart:io';

import 'package:flutter/material.dart';
import 'package:whatthefood/shared/services/services.dart';
import 'package:whatthefood/shared/services/firebase_model_service.dart';
import 'package:whatthefood/shared/widgets/error_dialog.dart';

class RecognitionResult {
  final String label;
  final double confidence;
  const RecognitionResult({required this.label, required this.confidence});
}

class RecognitionProvider extends ChangeNotifier {
  bool _busy = false;
  String? _error;
  RecognitionResult? _last;
  late final FirebaseModelService _modelService;

  RecognitionProvider() {
    _modelService = Services.firebaseModel;
    _modelService.addListener(_onModelServiceChanged);
  }

  bool get isBusy => _busy;
  String? get error => _error;
  RecognitionResult? get last => _last;

  ModelDownloadState get modelState => _modelService.state;
  double get downloadProgress => _modelService.progress;
  String? get modelError => _modelService.error;
  bool get isModelReady => _modelService.isReady;
  bool get isModelDownloading => _modelService.isDownloading;
  bool get hasModelError => _modelService.hasError;

  void _onModelServiceChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _modelService.removeListener(_onModelServiceChanged);
    super.dispose();
  }

  Future<void> ensureModelReady() async {
    if (_modelService.isReady) return;

    final file = await _modelService.downloadLatestModel(
      modelName: 'food_classifier',
    );
    await Services.tflite.warmUp(file.path);
  }

  Future<RecognitionResult?> analyze(
    File imageFile, {
    BuildContext? context,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await ensureModelReady();
      final scores = await Services.tflite.classifyImage(imageFile.path);
      if (scores.isEmpty) {
        _last = const RecognitionResult(label: 'Unknown', confidence: 0.0);
      } else {
        final top = scores.entries.reduce((a, b) => a.value >= b.value ? a : b);
        _last = RecognitionResult(label: top.key, confidence: top.value);
      }
      return _last;
    } catch (e) {
      debugPrint('Recognition error: $e');
      _error = e.toString();
      _last = const RecognitionResult(label: 'Error occurred', confidence: 0.0);

      if (context != null && context.mounted) {
        _showRecognitionErrorDialog(context, e.toString());
      }

      return null;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void _showRecognitionErrorDialog(BuildContext context, String error) {
    if (_isModelError(error)) {
      ErrorDialogHelper.showModelError(
        context: context,
        error: error,
        onRetry: () => retryModelDownload(),
      );
    } else {
      ErrorDialogHelper.showApiError(
        context: context,
        apiName: 'Image Analysis',
        error: error,
        onRetry: () {
          // Retry will be handled by the calling page
        },
      );
    }
  }

  bool _isModelError(String error) {
    final errorLower = error.toLowerCase();
    return errorLower.contains('model') ||
        errorLower.contains('tflite') ||
        errorLower.contains('firebase') ||
        errorLower.contains('download');
  }

  void retryModelDownload() {
    _modelService.retry();
  }

  void initializeModel() {
    if (_modelService.state == ModelDownloadState.idle) {
      ensureModelReady().catchError((e) {
        debugPrint('Model initialization error: $e');
      });
    }
  }
}
