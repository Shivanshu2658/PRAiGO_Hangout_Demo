import 'package:flutter/material.dart';
import 'package:praigo_hangout/app/theme/app_theme.dart';
import 'package:praigo_hangout/features/hangouts/presentation/screens/hangout_feed_screen.dart';

// root app widget
class PraigoApp extends StatelessWidget {
  const PraigoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PRAiGO – Campus Hangouts',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: const HangoutFeedScreen(),
    );
  }
}
