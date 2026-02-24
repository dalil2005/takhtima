// lib/services/storage_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _currentSurahIndexKey = 'currentSurahIndex';
  static const String _currentAyahKey = 'currentAyah';
  static const String _khatmaCountKey = 'khatmaCount';

  Future<void> saveProgress(int surahIndex, int ayah) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentSurahIndexKey, surahIndex);
    await prefs.setInt(_currentAyahKey, ayah);
  }

  Future<void> saveKhatmaCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_khatmaCountKey, count);
  }

  Future<Map<String, int>> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'surahIndex': prefs.getInt(_currentSurahIndexKey) ?? 0,
      'ayah': prefs.getInt(_currentAyahKey) ?? 1,
      'khatmaCount': prefs.getInt(_khatmaCountKey) ?? 0,
    };
  }

  Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentSurahIndexKey, 0);
    await prefs.setInt(_currentAyahKey, 1);
  }
}