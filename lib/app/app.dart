import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:whatthefood/features/home/presentation/home_page.dart';
import 'package:whatthefood/shared/providers/recognition_provider.dart';

import 'router.dart';

class WhatTheFoodApp extends StatelessWidget {
  const WhatTheFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecognitionProvider(),
      child: MaterialApp(
        title: 'WhatTheFood',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
        home: const HomePage(),
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
