import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:climate_rice/theme/app_theme.dart';

void main() {
  testWidgets('App theme renders with Poppins styling', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const Scaffold(
          body: Text(
            'RiceAdvisor PH',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              color: AppTheme.forest,
            ),
          ),
        ),
      ),
    );

    expect(find.text('RiceAdvisor PH'), findsOneWidget);
    expect(AppTheme.forest, const Color(0xFF1B4332));
    expect(AppTheme.gold, const Color(0xFFFFB703));
  });
}
