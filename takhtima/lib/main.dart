// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'models/surah.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const TakhtimaApp());
}

class TakhtimaApp extends StatelessWidget {
  const TakhtimaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تختيمة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        fontFamily: 'SF Pro',
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}