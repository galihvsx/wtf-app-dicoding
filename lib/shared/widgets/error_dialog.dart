import 'package:flutter/material.dart';

class ErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? retryButtonText;
  final VoidCallback? onRetry;
  final String? cancelButtonText;
  final VoidCallback? onCancel;
  final IconData? icon;

  const ErrorDialog({
    super.key,
    required this.title,
    required this.message,
    this.retryButtonText,
    this.onRetry,
    this.cancelButtonText,
    this.onCancel,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(icon ?? Icons.error_outline, color: colorScheme.error, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: TextStyle(color: colorScheme.onSurface, fontSize: 14),
          ),
        ],
      ),
      actions: [
        if (onCancel != null)
          TextButton(
            onPressed: onCancel,
            child: Text(
              cancelButtonText ?? 'Tutup',
              style: TextStyle(color: colorScheme.outline),
            ),
          ),
        if (onRetry != null)
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(retryButtonText ?? 'Coba Lagi'),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
          ),
      ],
    );
  }

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required String message,
    String? retryButtonText,
    VoidCallback? onRetry,
    String? cancelButtonText,
    VoidCallback? onCancel,
    IconData? icon,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => ErrorDialog(
        title: title,
        message: message,
        retryButtonText: retryButtonText,
        onRetry: onRetry,
        cancelButtonText: cancelButtonText,
        onCancel: onCancel,
        icon: icon,
      ),
    );
  }
}

class ErrorDialogHelper {
  static Future<void> showModelError({
    required BuildContext context,
    required String error,
    required VoidCallback onRetry,
  }) {
    String title = 'AI Model Problem';
    String message = _getModelErrorMessage(error);

    return ErrorDialog.show(
      context: context,
      title: title,
      message: message,
      retryButtonText: 'Coba Lagi',
      onRetry: () {
        Navigator.of(context).pop();
        onRetry();
      },
      cancelButtonText: 'Back',
      onCancel: () {
        Navigator.of(context).pop();
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      },
      icon: Icons.smart_toy_outlined,
    );
  }

  static Future<void> showApiError({
    required BuildContext context,
    required String apiName,
    required String error,
    required VoidCallback onRetry,
  }) {
    String title = '$apiName Service Problem';
    String message = _getApiErrorMessage(apiName, error);

    return ErrorDialog.show(
      context: context,
      title: title,
      message: message,
      retryButtonText: 'Coba Lagi',
      onRetry: () {
        Navigator.of(context).pop();
        onRetry();
      },
      cancelButtonText: 'Back to Home',
      onCancel: () {
        Navigator.of(context).pop();
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      },
      icon: Icons.cloud_off_outlined,
    );
  }

  static Future<void> showNetworkError({
    required BuildContext context,
    required VoidCallback onRetry,
  }) {
    return ErrorDialog.show(
      context: context,
      title: 'Koneksi Bermasalah',
      message: 'Periksa koneksi internet Anda dan coba lagi.',
      retryButtonText: 'Coba Lagi',
      onRetry: () {
        Navigator.of(context).pop();
        onRetry();
      },
      cancelButtonText: 'Back',
      onCancel: () => Navigator.of(context).pop(),
      icon: Icons.wifi_off_outlined,
    );
  }

  static String _getModelErrorMessage(String error) {
    final errorLower = error.toLowerCase();

    if (errorLower.contains('permission') || errorLower.contains('akses')) {
      return 'App does not have permission to download AI model. Check internet connection and try again.';
    } else if (errorLower.contains('network') ||
        errorLower.contains('connection')) {
      return 'Failed to download AI model due to connection issues. Make sure you are connected to the internet.';
    } else if (errorLower.contains('storage') || errorLower.contains('space')) {
      return 'Not enough storage space to download AI model. Clear storage and try again.';
    } else if (errorLower.contains('timeout')) {
      return 'AI model download timeout. Try again with a more stable connection.';
    }
    return 'An error occurred while preparing the AI model. Please try again.';
  }

  static String _getApiErrorMessage(String apiName, String error) {
    final errorLower = error.toLowerCase();

    if (errorLower.contains('403') || errorLower.contains('forbidden')) {
      return 'API key is invalid or quota exceeded. Please contact administrator.';
    } else if (errorLower.contains('429') || errorLower.contains('too many')) {
      return 'Too many requests. Wait a moment and try again.';
    } else if (errorLower.contains('500') || errorLower.contains('server')) {
      return '$apiName server is having issues. Try again in a few minutes.';
    } else if (errorLower.contains('network') ||
        errorLower.contains('connection')) {
      return 'Failed to connect to $apiName service. Check your internet connection.';
    } else if (errorLower.contains('timeout')) {
      return 'Request to $apiName timed out. Try again with a more stable connection.';
    }
    return '$apiName service is currently unavailable. Please try again later.';
  }
}
