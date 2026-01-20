import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/theme.dart';
import 'screens/home_screen.dart';

class AppleStrudelApp extends StatelessWidget {
  const AppleStrudelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'Apple Strudel',
        debugShowCheckedModeBanner: false,
        theme: CookbookTheme.theme,
        home: const HomeScreen(),
      ),
    );
  }
}
