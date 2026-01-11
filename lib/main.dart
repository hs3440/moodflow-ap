import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MoodFlowApp());
}

// --- TEMA ---
class AppColors {
  static const Color background = Color(0xFF1A1B2F);
  static const Color cardDark = Color(0xFF242542);
  static const Color primary = Color(0xFF6C63FF);
  static const Color accent = Color(0xFF00D1FF);
}

class MoodFlowApp extends StatelessWidget {
  const MoodFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Segoe UI',
      ),
      home: const HomeScreen(),
    );
  }
}

// --- VERİ MODELİ ---
class JournalEntry {
  final String note;
  final int moodScore;
  final DateTime date;

  JournalEntry(this.note, this.moodScore, this.date);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedMoodIndex = -1;
  final TextEditingController _noteController = TextEditingController();

  // Rastgele Sözler Listesi
  final List<String> quotes = [
    "Kodunu temiz tut, kafanı rahat tut.",
    "Bir hata, yeni bir tecrübedir.",
    "Mükemmel kod yoktur, çalışan kod vardır.",
    "Bugün harika işler başaracaksın!",
    "Sadece yazmaya başla, gerisi gelir."
  ];
  String currentQuote = "";

  // Kayıtlı Günlükler (Normalde veritabanından gelir)
  final List<JournalEntry> entries = [
    JournalEntry("Bugün algoritma ödevini bitirdim!", 5, DateTime.now().subtract(const Duration(days: 1))),
    JournalEntry("Biraz yorgunum ama projeyi ilerlettim.", 3, DateTime.now().subtract(const Duration(days: 2))),
  ];

  final List<Map<String, dynamic>> moodIcons = [
    {'icon': Icons.sentiment_very_dissatisfied, 'color': Colors.redAccent, 'label': 'Kötü'},
    {'icon': Icons.sentiment_dissatisfied, 'color': Colors.orange, 'label': 'Eh işte'},
    {'icon': Icons.sentiment_neutral, 'color': Colors.amber, 'label': 'Normal'},
    {'icon': Icons.sentiment_satisfied, 'color': Colors.lightGreen, 'label': 'İyi'},
    {'icon': Icons.sentiment_very_satisfied, 'color': AppColors.accent, 'label': 'Harika'},
  ];

  @override
  void initState() {
    super.initState();
    currentQuote = quotes[Random().nextInt(quotes.length)];
  }

  void _addEntry() {
    if (selectedMoodIndex == -1) return; // Mood seçilmediyse işlem yapma

    setState(() {
      entries.insert(0, JournalEntry(
        _noteController.text.isEmpty ? "Not yok" : _noteController.text,
        selectedMoodIndex + 1,
        DateTime.now(),
      ));
      // Formu temizle
      selectedMoodIndex = -1;
      _noteController.clear();
      // Klavye kapat
      FocusScope.of(context).unfocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HEADER & MOTİVASYON
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("MoodFlow", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(currentQuote, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.person, color: Colors.white),
                  )
                ],
              ),

              const SizedBox(height: 30),

              // 2. YENİ GİRİŞ ALANI (Input Section)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Bugün nasıl geçti?", style: TextStyle(fontSize: 16, color: Colors.white)),
                    const SizedBox(height: 15),
                    
                    // Mood İkonları
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(moodIcons.length, (index) {
                        return GestureDetector(
                          onTap: () => setState(() => selectedMoodIndex = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: selectedMoodIndex == index ? moodIcons[index]['color'] : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(moodIcons[index]['icon'], 
                              color: selectedMoodIndex == index ? Colors.white : Colors.grey, size: 28),
                          ),
                        );
                      }),
                    ),
                    
                    const SizedBox(height: 15),
                    
                    // Not Yazma Alanı
                    TextField(
                      controller: _noteController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Kısa bir not ekle...",
                        hintStyle: TextStyle(color: Colors.grey.shade600),
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                    
                    const SizedBox(height: 15),
                    
                    // Kaydet Butonu
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _addEntry,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("Günlüğe Kaydet", style: TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // 3. GEÇMİŞ LİSTESİ (ListView)
              const Text("Geçmiş Kayıtlar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              Expanded(
                child: ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final moodInfo = moodIcons[entry.moodScore - 1]; // Score 1-5, Index 0-4
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(16),
                        border: Border(left: BorderSide(color: moodInfo['color'], width: 4)),
                      ),
                      child: Row(
                        children: [
                          Icon(moodInfo['icon'], color: moodInfo['color']),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(entry.note, style: const TextStyle(color: Colors.white, fontSize: 15)),
                                const SizedBox(height: 4),
                                Text(
                                  "${entry.date.day}/${entry.date.month} • ${entry.date.hour}:${entry.date.minute}",
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Text("${entry.moodScore}/5", style: TextStyle(color: moodInfo['color'], fontWeight: FontWeight.bold)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}