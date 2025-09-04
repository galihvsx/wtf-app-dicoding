import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:whatthefood/features/food_details/presentation/detail_page.dart';
import 'package:whatthefood/shared/models/nutrition.dart';
import 'package:whatthefood/shared/providers/recognition_provider.dart';
import 'package:whatthefood/shared/services/services.dart';
import 'package:whatthefood/shared/widgets/error_dialog.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({super.key, this.imagePath});

  final String? imagePath;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  Nutrition? _nutrition;
  bool _loadingNutrition = false;
  String? _nutritionError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkGeminiAndLoadNutrition();
    });
  }

  void _checkGeminiAndLoadNutrition() async {
    final prov = context.read<RecognitionProvider>();
    final result = prov.last;

    if (result != null) {
      final isEnabled = await Services.nutrition.isEnabled;
      if (isEnabled) {
        _loadNutritionInfo(result.label);
      } else {
        setState(() {
          _nutritionError = 'Gemini AI not available';
        });
      }
    }
  }

  Future<void> _loadNutritionInfo(String foodName) async {
    final isEnabled = await Services.nutrition.isEnabled;
    if (!isEnabled) {
      _showApiErrorDialog('Gemini', 'API key not available');
      return;
    }

    setState(() {
      _loadingNutrition = true;
      _nutritionError = null;
    });

    try {
      final nutritionData = await Services.nutrition.getNutritionInfo(foodName);
      final nutrition = Nutrition.fromJson(nutritionData);
      if (mounted) {
        setState(() {
          _nutrition = nutrition;
          _loadingNutrition = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _nutritionError = e.toString();
          _loadingNutrition = false;
        });
        _showApiErrorDialog('Gemini', e.toString());
      }
    }
  }

  void _showApiErrorDialog(String apiName, String error) {
    ErrorDialogHelper.showApiError(
      context: context,
      apiName: apiName,
      error: error,
      onRetry: () {
        final result = context.read<RecognitionProvider>().last;
        if (result != null) {
          _loadNutritionInfo(result.label);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<RecognitionProvider>();
    final result = prov.last;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Result Page'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            tooltip: 'Back to Home',
          ),
        ],
      ),
      body: result == null
          ? const Center(child: Text('No results yet'))
          : SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.imagePath != null)
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            child: Image.file(
                              File(widget.imagePath!),
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                result.label,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(result.confidence * 100).toStringAsFixed(2)}%',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Nutrition Facts',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (prov.isBusy)
                                const LinearProgressIndicator()
                              else if (_loadingNutrition)
                                const Center(child: CircularProgressIndicator())
                              else if (_nutritionError != null)
                                Column(
                                  children: [
                                    Text(
                                      'Failed to load nutrition information',
                                      style: TextStyle(color: Colors.red[600]),
                                    ),
                                    const SizedBox(height: 8),
                                    ElevatedButton(
                                      onPressed: () => _showApiErrorDialog(
                                        'Gemini',
                                        _nutritionError!,
                                      ),
                                      child: const Text('View Error Details'),
                                    ),
                                  ],
                                )
                              else if (_nutrition != null)
                                _buildNutritionTable()
                              else
                                Text(
                                  'No nutrition information available',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 8),
                              const Text(
                                'Reference',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.grey[300],
                                    ),
                                    child: widget.imagePath != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Image.file(
                                              File(widget.imagePath!),
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.image,
                                            color: Colors.grey,
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      result.label,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.only(
                                  left: 12,
                                  right: 12,
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        DetailPage(foodName: result.label),
                                  ),
                                );
                              },
                              child: const Text("View Detail"),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildNutritionTable() {
    if (_nutrition == null) return const SizedBox.shrink();

    return Column(
      children: [
        _buildNutritionRow('Calories', '${_nutrition!.calories} kcal'),
        _buildNutritionRow('Carbs', '${_nutrition!.carbohydrate} g'),
        _buildNutritionRow('Fat', '${_nutrition!.fat} g'),
        _buildNutritionRow('Fiber', '${_nutrition!.fiber} g'),
        _buildNutritionRow('Protein', '${_nutrition!.protein} g'),
      ],
    );
  }

  Widget _buildNutritionRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
