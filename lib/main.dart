import 'package:flutter/material.dart';
import 'calculator_screen.dart';

final ValueNotifier<ThemeMode> currentTheme = ValueNotifier(ThemeMode.light);

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: currentTheme,
      builder: (context, themeMode, child) {
        return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'BMI Calculator',

            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.light),
              useMaterial3: true,
              scaffoldBackgroundColor: Colors.white,
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
            ),

            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
              useMaterial3: true,
              scaffoldBackgroundColor: Colors.black,
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
            ),

            themeMode: themeMode,

            home: CalculatorScreen()
        );
      },
    );
  }
}