import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/quiz_models.dart';
import 'screens/stage_play_screen.dart';

void main() {
  runApp(const SyriaQuizApp());
}

class SyriaQuizApp extends StatelessWidget {
  const SyriaQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مسابقات سوريا',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E6B4B)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  QuizCategory? _category;
  int _coins = 500;
  int _hearts = 3;
  int _unlockedStage = 1;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCategory();
  }

  Future<void> _loadCategory() async {
    try {
      final raw = await rootBundle.loadString('assets/data/syrian_series.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _category = QuizCategory.fromJson(decoded);
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _openStage(QuizStage stage) async {
    if (_category == null) return;
    final rawResult = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StagePlayScreen(
          categoryTitle: _category!.categoryTitle,
          stage: stage,
          initialHearts: _hearts,
          initialCoins: _coins,
        ),
      ),
    );

    if (rawResult is Map && mounted) {
      final result = Map<String, dynamic>.from(rawResult);
      setState(() {
        _coins = (result['coins'] as int?) ?? _coins;
        _hearts = (result['hearts'] as int?) ?? _hearts;
        final completed = result['completed_stage'] as int?;
        if (completed != null && completed >= _unlockedStage) {
          _unlockedStage = completed + 1;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFBF5E8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E6B4B),
          foregroundColor: Colors.white,
          title: Text(_category?.categoryTitle ?? 'التحديات'),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('♥ $_hearts  |  🪙 $_coins'),
              ),
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _category == null
                ? const Center(child: Text('تعذر تحميل ملف الأسئلة'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _category!.stages.length,
                    itemBuilder: (context, index) {
                      final stage = _category!.stages[index];
                      final isUnlocked = stage.stageNumber <= _unlockedStage;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Icon(
                            isUnlocked ? Icons.play_circle_fill : Icons.lock,
                            color: isUnlocked
                                ? const Color(0xFF1E6B4B)
                                : Colors.grey,
                          ),
                          title: Text(stage.stageTitle),
                          subtitle: Text(
                            '${stage.questions.length} أسئلة  •  مكافأة ${stage.rewardCoins} كوينز',
                          ),
                          onTap: isUnlocked ? () => _openStage(stage) : null,
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
