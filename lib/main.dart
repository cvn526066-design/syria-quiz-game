import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/quiz_models.dart';
import 'screens/login_screen.dart';
import 'screens/stages_screen.dart';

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
      home: const RootFlowScreen(),
    );
  }
}

class RootFlowScreen extends StatefulWidget {
  const RootFlowScreen({super.key});

  @override
  State<RootFlowScreen> createState() => _RootFlowScreenState();
}

class _RootFlowScreenState extends State<RootFlowScreen> {
  List<QuizCategory> _categories = [];
  String _playerName = 'لاعب';
  bool _loggedIn = false;
  int _coins = 500;
  int _hearts = 3;
  final Map<String, int> _unlockedByCategory = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    try {
      final raw = await rootBundle.loadString('assets/data/all_quizzes.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final bundle = QuizDataBundle.fromJson(decoded);
      setState(() {
        _categories = bundle.categories;
        for (final c in _categories) {
          _unlockedByCategory.putIfAbsent(c.categoryId, () => 1);
        }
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

  IconData _iconForCategory(String id) {
    switch (id) {
      case 'syrian_series':
        return Icons.tv_rounded;
      case 'religious':
        return Icons.mosque_rounded;
      case 'sports':
        return Icons.sports_soccer_rounded;
      case 'syrian_history':
        return Icons.account_balance_rounded;
      default:
        return Icons.quiz_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loggedIn) {
      return LoginScreen(
        initialName: _playerName,
        onNameSaved: (name) => setState(() => _playerName = name),
        onContinue: () => setState(() => _loggedIn = true),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFBF5E8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E6B4B),
          foregroundColor: Colors.white,
          title: Text(
            'أهلاً $_playerName',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          actions: [
            IconButton(
              tooltip: 'تغيير الاسم',
              icon: const Icon(Icons.person),
              onPressed: () => setState(() => _loggedIn = false),
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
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
            : _categories.isEmpty
                ? const Center(child: Text('تعذر تحميل بنك الأسئلة'))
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
                                'قلوبك ناقصة! عبّئها لتلعب',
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
                        child: GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.95,
                          ),
                          itemCount: _categories.length,
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            return InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => StagesScreen(
                                      category: cat,
                                      hearts: _hearts,
                                      coins: _coins,
                                      unlockedStage:
                                          _unlockedByCategory[cat.categoryId] ?? 1,
                                      onStageFinished: (result) {
                                        setState(() {
                                          _coins = (result['coins'] as int?) ?? _coins;
                                          _hearts =
                                              (result['hearts'] as int?) ?? _hearts;
                                          final done =
                                              result['completed_stage'] as int?;
                                          final currentUnlocked =
                                              _unlockedByCategory[cat.categoryId] ?? 1;
                                          if (done != null &&
                                              done >= currentUnlocked &&
                                              done < cat.stages.length) {
                                            _unlockedByCategory[cat.categoryId] =
                                                done + 1;
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: const Color(0xFFB7DEC9),
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundColor:
                                          const Color(0xFF1E6B4B).withOpacity(0.12),
                                      child: Icon(
                                        _iconForCategory(cat.categoryId),
                                        size: 32,
                                        color: const Color(0xFF1E6B4B),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      cat.categoryTitle,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${cat.stages.length} مراحل',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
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
