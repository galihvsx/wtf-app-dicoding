import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:whatthefood/shared/providers/recognition_provider.dart';
import 'package:whatthefood/shared/services/services.dart';

class PhotoPickerPage extends StatefulWidget {
  final String? initialImagePath;

  const PhotoPickerPage({super.key, this.initialImagePath});

  @override
  State<PhotoPickerPage> createState() => _PhotoPickerPageState();
}

class _PhotoPickerPageState extends State<PhotoPickerPage> {
  File? _image;

  @override
  void initState() {
    super.initState();
    if (widget.initialImagePath != null) {
      _image = File(widget.initialImagePath!);
    }
  }

  Future<void> _pick() async {
    final file = await Services.picker.pickAsFileFromGallery();
    if (!mounted) return;
    setState(() => _image = file);
  }

  Future<void> _cropAndSet() async {
    if (_image == null) return;
    final cropped = await Services.cropper.cropImage(path: _image!.path);
    if (!mounted) return;
    setState(() => _image = cropped ?? _image);
  }

  Future<void> _analyze({bool cropFirst = false}) async {
    if (_image == null) return;

    final prov = context.read<RecognitionProvider>();
    final navigator = Navigator.of(context);

    if (cropFirst) {
      await _cropAndSet();
      if (_image == null) return;
    }

    if (!mounted) return;
    final result = await prov.analyze(
      _image!,
      context: mounted ? context : null,
    );
    if (!mounted) return;

    // Only navigate to result page if analysis was successful
    if (result != null && prov.error == null) {
      navigator.pushNamed('/result', arguments: _image!.path);
    } else if (prov.error != null) {
      // Error dialog is already shown by RecognitionProvider
      // Stay on current page
      debugPrint('Analysis failed: ${prov.error}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<RecognitionProvider>().isBusy;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Food Recognition'),
        backgroundColor: colorScheme.surface,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Image Preview Card
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: colorScheme.surfaceContainerHighest,
                    border: Border.all(
                      color: colorScheme.outline.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: _image == null
                      ? _buildEmptyState(colorScheme)
                      : _buildImagePreview(),
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              _buildActionButtons(busy, colorScheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.primary.withValues(alpha: 0.1),
          ),
          child: Icon(
            Icons.add_photo_alternate_outlined,
            size: 64,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Select an Image',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose a photo to identify the food',
          style: TextStyle(
            fontSize: 14,
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.file(
        _image!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  Widget _buildActionButtons(bool busy, ColorScheme colorScheme) {
    return Column(
      children: [
        // Primary Actions Row
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                onPressed: busy ? null : _pick,
                icon: Icons.photo_library_outlined,
                label: 'Gallery',
                isOutlined: true,
                colorScheme: colorScheme,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildActionButton(
                onPressed: busy || _image == null
                    ? null
                    : () => _analyze(cropFirst: false),
                icon: Icons.analytics_outlined,
                label: 'Analyze',
                isOutlined: false,
                colorScheme: colorScheme,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Secondary Action
        SizedBox(
          width: double.infinity,
          child: _buildActionButton(
            onPressed: busy || _image == null
                ? null
                : () => _analyze(cropFirst: true),
            icon: Icons.crop_outlined,
            label: 'Crop & Analyze',
            isOutlined: true,
            colorScheme: colorScheme,
          ),
        ),

        // Loading Indicator
        if (busy) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: colorScheme.primaryContainer,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Analyzing image...',
                  style: TextStyle(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
    required bool isOutlined,
    required ColorScheme colorScheme,
  }) {
    if (isOutlined) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
        ),
      );
    } else {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
}
