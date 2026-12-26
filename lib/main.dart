
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/latihan_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'services/database_service.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LatihanProvider(DatabaseService())..muatData(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
      ],
      child: const FitScheduleApp(),
    ),
  );
}

class FitScheduleApp extends StatelessWidget {
  const FitScheduleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'FitSchedule',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,

          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepOrange,
              brightness: Brightness.light,
            ),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepOrange,
              brightness: Brightness.dark,
            ),
          ),

          home: const HomeScreen(),
        );
      },
    );
  }
}
