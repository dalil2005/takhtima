// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/surah.dart';
import '../services/storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storageService = StorageService();
  
  int _currentSurahIndex = 0;
  int _currentAyah = 1;
  int _khatmaCount = 0;
  
  int _selectedSurahIndex = 0;
  int _selectedAyah = 1;
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final data = await _storageService.loadProgress();
    setState(() {
      _currentSurahIndex = data['surahIndex']!;
      _currentAyah = data['ayah']!;
      _khatmaCount = data['khatmaCount']!;
      _selectedSurahIndex = _currentSurahIndex;
      _selectedAyah = _currentAyah;
      _isLoading = false;
    });
  }

  double _calculateProgress() {
    int totalVersesBefore = 0;
    for (int i = 0; i < _currentSurahIndex; i++) {
      totalVersesBefore += surahList[i].verses;
    }
    int totalVersesRead = totalVersesBefore + _currentAyah;
    return (totalVersesRead / totalQuranVerses) * 100;
  }

  Future<void> _updateProgress() async {
    // Check if completing a khatma
    if (_selectedSurahIndex == surahList.length - 1 && 
        _selectedAyah == surahList.last.verses) {
      setState(() {
        _khatmaCount++;
        _currentSurahIndex = 0;
        _currentAyah = 1;
        _selectedSurahIndex = 0;
        _selectedAyah = 1;
      });
      await _storageService.saveKhatmaCount(_khatmaCount);
      await _storageService.resetProgress();
      
      _showCompletionDialog();
    } else {
      setState(() {
        _currentSurahIndex = _selectedSurahIndex;
        _currentAyah = _selectedAyah;
      });
      await _storageService.saveProgress(_selectedSurahIndex, _selectedAyah);
    }
  }

  Future<void> _addPage() async {
    int newAyah = _currentAyah + 15;
    int newSurahIndex = _currentSurahIndex;
    
    while (newSurahIndex < surahList.length && 
           newAyah > surahList[newSurahIndex].verses) {
      newAyah -= surahList[newSurahIndex].verses;
      newSurahIndex++;
    }
    
    if (newSurahIndex >= surahList.length) {
      // Completed a khatma
      setState(() {
        _khatmaCount++;
        _currentSurahIndex = 0;
        _currentAyah = 1;
        _selectedSurahIndex = 0;
        _selectedAyah = 1;
      });
      await _storageService.saveKhatmaCount(_khatmaCount);
      await _storageService.resetProgress();
      _showCompletionDialog();
    } else {
      setState(() {
        _currentSurahIndex = newSurahIndex;
        _currentAyah = newAyah;
        _selectedSurahIndex = newSurahIndex;
        _selectedAyah = newAyah;
      });
      await _storageService.saveProgress(newSurahIndex, newAyah);
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('🎉 مبارك! 🎉'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('You have completed a Khatma!'),
            const SizedBox(height: 10),
            Text(
              'Total Khatma Completed: $_khatmaCount',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    double progress = _calculateProgress();
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // App Header with Crescent Moon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Takhtima',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        Text(
                          'تختيمة',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.green.shade700,
                            fontFamily: 'Arabic',
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.nightlight_round,
                      size: 40,
                      color: Colors.amber.shade700,
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Progress Display
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 200,
                            height: 200,
                            child: CircularProgressIndicator(
                              value: progress / 100,
                              strokeWidth: 12,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.green.shade700,
                              ),
                            ),
                          ),
                          Column(
                            children: [
                              Text(
                                '${progress.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade800,
                                ),
                              ),
                              const Text(
                                'Completed',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Currently at: Surah ${surahList[_currentSurahIndex].name}, Ayah $_currentAyah',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Khatma Counter
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.emoji_events,
                        color: Colors.amber,
                        size: 32,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Khatma Completed: $_khatmaCount',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Divider(),
                
                // Progress Input Section
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      // Surah Dropdown
                      DropdownButtonFormField<int>(
                        value: _selectedSurahIndex,
                        decoration: InputDecoration(
                          labelText: 'Select Surah',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        items: List.generate(
                          surahList.length,
                          (index) => DropdownMenuItem(
                            value: index,
                            child: Text(
                              '${index + 1}. ${surahList[index].name}',
                            ),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _selectedSurahIndex = value!;
                            _selectedAyah = 1;
                          });
                        },
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Ayah Dropdown
                      DropdownButtonFormField<int>(
                        value: _selectedAyah,
                        decoration: InputDecoration(
                          labelText: 'Select Ayah',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        items: List.generate(
                          surahList[_selectedSurahIndex].verses,
                          (index) => DropdownMenuItem(
                            value: index + 1,
                            child: Text('Ayah ${index + 1}'),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _selectedAyah = value!;
                          });
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Update Progress Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _updateProgress,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Update Progress',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Add 1 Page Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _addPage,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.green,
                            side: BorderSide(color: Colors.green.shade300),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            '+ Add 1 Page (15 Ayat)',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}