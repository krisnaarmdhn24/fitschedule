import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/latihan_provider.dart';
import 'screens/home_screen.dart';
import 'services/database_service.dart';

void main() {
  runApp(
    // Provider diletakkan paling atas agar bisa dipakai semua halaman.
    ChangeNotifierProvider(
      create: (_) => LatihanProvider(DatabaseService())..muatData(),
      child: const FitScheduleApp(),
    ),
  );
}

class FitScheduleApp extends StatelessWidget {
  const FitScheduleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitSchedule',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: const HomeScreen(),
    );
  }
}