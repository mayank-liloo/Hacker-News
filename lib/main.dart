import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const HackerNewsApp());
}

class HackerNewsApp extends StatelessWidget {
  const HackerNewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hacker News',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        scaffoldBackgroundColor: const Color(0xFFF6F6EF), // HN background color
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFF6600), // HN Orange
          foregroundColor: Colors.black, // Text color on app bar
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
