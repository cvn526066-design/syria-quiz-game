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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E6B4B),
          primary: const Color(0xFF1E6B4B),
          secondary: const Color(0xFFE7A922),
        ),
        scaffoldBackgroundColor: const Color(0xFFFBF5E8),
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

  void _refillHearts() {
    if (_hearts >= 3) return;
    if (_coins < 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تحتاج 200 كوينز لتعبئة القلوب')),
      );
      return;
    }
    setState(() {
      _coins -= 200;
      _hearts = 3;
    });
  }

  Future<void> _openStage(QuizStage stage) async {
    if (_category == null) return;
    if (_hearts <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('القلوب 0! عبّئ القلوب أولاً للبدء')),
      );
      return;
    }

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
          elevation: 0,
          title: Text(
            _category?.categoryTitle ?? 'مسابقات سوريا',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.favorite, color: Colors.redAccent, size: 18),
                  const SizedBox(width: 4),
                  Text('$_hearts', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 10),
                  const Icon(Icons.monetization_on, color: Color(0xFFE7A922), size: 18),
                  const SizedBox(width: 4),
                  Text('$_coins', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _category == null
                ? const Center(child: Text('تعذر تحميل ملف الأسئلة'))
                : Column(
                    children: [
                      if (_hearts < 3)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3D6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE7A922)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'قلوبك ناقصة! عبّئها لتلعب براحة',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1E6B4B),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: _refillHearts,
                                child: const Text('تعبئة (200)'),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _category!.stages.length,
                          itemBuilder: (context, index) {
                            final stage = _category!.stages[index];
                            final isUnlocked = stage.stageNumber <= _unlockedStage;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isUnlocked
                                      ? const Color(0xFFB7DEC9)
                                      : Colors.grey.shade300,
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                leading: CircleAvatar(
                                  radius: 24,
                                  backgroundColor: isUnlocked
                                      ? const Color(0xFF1E6B4B)
                                      : Colors.grey.shade300,
                                  child: Icon(
                                    isUnlocked ? Icons.play_arrow_rounded : Icons.lock,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                title: Text(
                                  stage.stageTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '${stage.questions.length} أسئلة  •  مكافأة ${stage.rewardCoins} كوينز',
                                  ),
                                ),
                                trailing: isUnlocked
                                    ? const Icon(
                                        Icons.arrow_back_ios_new,
                                        size: 16,
                                        color: Color(0xFF1E6B4B),
                                      )
                                    : null,
                                onTap: isUnlocked ? () => _openStage(stage) : null,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
