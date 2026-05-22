import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:climate_rice/screens/splash_screen.dart';
import 'package:climate_rice/state/app_state.dart';
import 'package:climate_rice/theme/app_theme.dart';

class RiceAdvisorApp extends StatelessWidget {
  const RiceAdvisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..initialize(),
      child: MaterialApp(
        title: 'RiceAdvisor PH',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const SplashScreen(),
      ),
    );
  }
}
