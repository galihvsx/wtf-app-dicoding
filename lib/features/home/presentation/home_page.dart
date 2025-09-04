import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:whatthefood/services/api_key_service.dart';
import 'package:whatthefood/shared/providers/recognition_provider.dart';
import 'package:whatthefood/shared/services/firebase_model_service.dart';
import 'package:whatthefood/shared/services/gemini_service.dart';
import 'package:whatthefood/shared/services/services.dart';
import 'package:whatthefood/shared/widgets/error_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecognitionProvider>().initializeModel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WhatTheFood'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 0,
      ),
      body: Consumer<RecognitionProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(),
                const SizedBox(height: 24),
                _buildStatusChecklist(provider),
                const SizedBox(height: 24),
                _buildActionButtons(context, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primaryFixedDim,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Identify food with AI and get complete nutrition information',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChecklist(RecognitionProvider provider) {
    final geminiService = GeminiService.instance;
    final isModelReady = provider.isModelReady;

    return FutureBuilder<bool>(
      future: geminiService.isEnabled,
      builder: (context, snapshot) {
        final isGeminiReady = snapshot.data ?? false;

        return _buildStatusCard(provider, isModelReady, isGeminiReady);
      },
    );
  }

  Widget _buildStatusCard(
    RecognitionProvider provider,
    bool isModelReady,
    bool isGeminiReady,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.checklist,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'System Status',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildChecklistItem(
              title: 'Model AI',
              subtitle: _getModelStatusText(provider),
              isReady: isModelReady,
              icon: Icons.psychology,
              onTap: !isModelReady ? () => provider.retryModelDownload() : null,
              isDownloading: provider.isModelDownloading,
            ),
            const SizedBox(height: 12),
            _buildChecklistItem(
              title: 'Gemini API Key',
              subtitle: isGeminiReady
                  ? 'API key available and ready to use'
                  : 'API key not found or invalid',
              isReady: isGeminiReady,
              icon: Icons.key,
              onTap: () => isGeminiReady
                  ? _showReplaceApiKeyDialog()
                  : _showGeminiApiInfo(),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (isModelReady && isGeminiReady)
                    ? Colors.green[50]
                    : Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: (isModelReady && isGeminiReady)
                      ? Colors.green[200]!
                      : Colors.orange[200]!,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    (isModelReady && isGeminiReady)
                        ? Icons.check_circle
                        : Icons.warning,
                    color: (isModelReady && isGeminiReady)
                        ? Colors.green[600]
                        : Colors.orange[600],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      (isModelReady && isGeminiReady)
                          ? 'All systems ready! You can start identifying food.'
                          : 'Some features may not be available. Check status above.',
                      style: TextStyle(
                        fontSize: 12,
                        color: (isModelReady && isGeminiReady)
                            ? Colors.green[700]
                            : Colors.orange[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistItem({
    required String title,
    required String subtitle,
    required bool isReady,
    required IconData icon,
    VoidCallback? onTap,
    bool isDownloading = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isReady ? Colors.green[200]! : Colors.red[200]!,
          ),
          color: isReady ? Colors.green[50] : Colors.red[50],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isReady ? Colors.green[100] : Colors.red[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isReady
                    ? Theme.of(context).colorScheme.primary
                    : Colors.red[600],
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isDownloading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Icon(
                          isReady ? Icons.check_circle : Icons.cancel,
                          color: isReady ? Colors.green[600] : Colors.red[600],
                          size: 16,
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  String _getModelStatusText(RecognitionProvider provider) {
    switch (provider.modelState) {
      case ModelDownloadState.idle:
        return 'Preparing AI model...';
      case ModelDownloadState.downloading:
        return 'Downloading model (${(provider.downloadProgress * 100).toInt()}%)';
      case ModelDownloadState.ready:
        return 'Model ready to use';
      case ModelDownloadState.error:
        return 'Error: ${provider.modelError ?? "Unknown error"}';
    }
  }

  void _showGeminiApiInfo() {
    _showApiKeyDialog();
  }

  void _showReplaceApiKeyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.key, color: Colors.green),
            SizedBox(width: 8),
            Text('API Key Available'),
          ],
        ),
        content: const Text(
          'Gemini API key is already available and active. Do you want to replace it with a new one?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showApiKeyDialog();
            },
            child: const Text('Replace API Key'),
          ),
        ],
      ),
    );
  }

  void _showApiKeyDialog() {
    final TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.key, color: Colors.orange),
            SizedBox(width: 8),
            Text('Gemini API Key'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter Gemini API key to enable nutrition analysis features:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'API Key',
                hintText: 'AIza...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.vpn_key),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 8),
            Text(
              'Get free API key at Google AI Studio',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final apiKey = controller.text.trim();
              if (apiKey.isNotEmpty) {
                final navigator = Navigator.of(context);
                await _saveApiKey(apiKey);
                if (mounted) {
                  navigator.pop();
                  setState(() {}); // Refresh UI
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveApiKey(String apiKey) async {
    try {
      await ApiKeyService.instance.saveGeminiApiKey(apiKey);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('API key saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save API key: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _navigateToGallery(RecognitionProvider provider) {
    if (_validateModelStatus(provider)) {
      Navigator.of(context).pushNamed('/picker');
    }
  }

  void _navigateToCamera(RecognitionProvider provider) async {
    if (_validateModelStatus(provider)) {
      final cams = await Services.camera.availableCamerasSafe();
      if (cams.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Camera not available')));
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pushNamed('/camera');
    }
  }

  bool _validateModelStatus(RecognitionProvider provider) {
    if (provider.hasModelError) {
      ErrorDialogHelper.showModelError(
        context: context,
        error: provider.modelError ?? 'Unknown error',
        onRetry: () => provider.retryModelDownload(),
      );
      return false;
    }

    if (!provider.isModelReady) {
      _showModelNotReadyDialog(provider);
      return false;
    }

    return true;
  }

  void _showModelNotReadyDialog(RecognitionProvider provider) {
    String message;
    String title;

    if (provider.modelState == ModelDownloadState.downloading) {
      title = 'AI Model Downloading';
      message =
          'AI model is downloading (${(provider.downloadProgress * 100).toInt()}%). Please wait until the process is complete.';
    } else {
      title = 'AI Model Not Ready';
      message = 'AI model is not ready to use. Please wait or try again.';
    }

    if (mounted) {
      ErrorDialog.show(
        context: context,
        title: title,
        message: message,
        retryButtonText: 'Try Again',
        onRetry: () {
          if (mounted) {
            Navigator.of(context).pop();
            provider.retryModelDownload();
          }
        },
        cancelButtonText: 'Close',
        onCancel: () {
          if (mounted) {
            Navigator.of(context).pop();
          }
        },
        icon: Icons.hourglass_empty,
      );
    }
  }

  Widget _buildActionButtons(
    BuildContext context,
    RecognitionProvider provider,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _navigateToGallery(provider),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose Image'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _navigateToCamera(provider),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Open Camera'),
              ),
            ),
          ],
        ),
        if (!provider.isModelReady)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Wait until AI model is ready to use',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ),
      ],
    );
  }
}
