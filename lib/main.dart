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
      title: 'تحدي الشام والثقافة',
      theme: ThemeData(
        fontFamily: 'Cairo',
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
  String _playerName = 'ضيف';
  String? _playerEmail;
  bool _isGuest = true;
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

  Future<List<QuizCategory>> _loadBundleAsset(String path) async {
    try {
      final raw = await rootBundle.loadString(path);
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return QuizDataBundle.fromJson(decoded).categories;
      }
      if (decoded is List) {
        return QuizDataBundle.fromJson({'categories': decoded}).categories;
      }
    } catch (_) {}
    return [];
  }

  Future<void> _loadQuizzes() async {
    try {
      final baseCats = await _loadBundleAsset('assets/data/all_quizzes.json');
      final fathalCats =
          await _loadBundleAsset('assets/data/converted_challenges.json');

      final merged = <QuizCategory>[...baseCats, ...fathalCats];

      setState(() {
        _categories = merged;
        for (var i = 0; i < _categories.length; i++) {
          final key = _categoryKey(_categories[i], i);
          _unlockedByCategory.putIfAbsent(key, () => 1);
        }
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  String _categoryKey(QuizCategory cat, int index) {
    return cat.categoryId.isNotEmpty ? '${cat.categoryId}_$index' : 'cat_$index';
  }

  void _showMsg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _buyOneHeart() {
    if (_hearts >= 3) {
      _showMsg('قلوبك مكتملة بالفعل (3/3)');
      return;
    }
    if (_coins < 100) {
      _showMsg('تحتاج 100 كوينز لشراء قلب واحد');
      return;
    }
    setState(() {
      _coins -= 100;
      _hearts += 1;
    });
    _showMsg('تمت إضافة قلب (+1)');
  }

  void _refillHearts() {
    if (_hearts >= 3) return;
    if (_coins < 200) {
      _showMsg('تحتاج 200 كوينز لتعبئة القلوب');
      return;
    }
    setState(() {
      _coins -= 200;
      _hearts = 3;
    });
    _showMsg('تمت تعبئة جميع القلوب (3/3)');
  }

  void _claimBonusCoins() {
    setState(() => _coins += 150);
    _showMsg('حصلت على +150 كوينز مكافأة');
  }

  void _openCoinsStore() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'متجر القلوب والكوينز',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.redAccent),
                  title: const Text('شراء قلب إضافي (+1)'),
                  subtitle: Text('الرصيد الحالي: $_hearts/3 قلوب'),
                  trailing: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _buyOneHeart();
                    },
                    child: const Text('100 كوينز'),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.favorite_border, color: Color(0xFF1E6B4B)),
                  title: const Text('تعبئة كاملة للقلوب (3/3)'),
                  subtitle: const Text('استعادة جميع القلوب دفعة واحدة'),
                  trailing: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _refillHearts();
                    },
                    child: const Text('200 كوينز'),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.monetization_on, color: Color(0xFFE7A922)),
                  title: const Text('مكافأة كوينز سريعة'),
                  subtitle: Text('كوينزك الحالية: $_coins'),
                  trailing: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _claimBonusCoins();
                    },
                    child: const Text('+150'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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

  Color _accentForCategory(String id) {
    switch (id) {
      case 'syrian_series':
        return const Color(0xFFD97706);
      case 'religious':
        return const Color(0xFF1E6B4B);
      case 'sports':
        return const Color(0xFF1D4ED8);
      case 'syrian_history':
        return const Color(0xFF9A3412);
      default:
        return const Color(0xFF1E6B4B);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loggedIn) {
      return LoginScreen(
        initialName: _playerName,
        initialEmail: _playerEmail,
        onLoginSuccess: ({required name, email, required isGuest}) {
          setState(() {
            _playerName = name;
            _playerEmail = email;
            _isGuest = isGuest;
            _loggedIn = true;
          });
        },
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFBF5E8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E6B4B),
          foregroundColor: Colors.white,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أهلاً $_playerName',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                _isGuest ? 'حساب ضيف' : (_playerEmail ?? 'حساب بريد'),
                style: const TextStyle(fontSize: 11, color: Color(0xFFDDF3E8)),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'المتجر',
              icon: const Icon(Icons.storefront_rounded),
              onPressed: _openCoinsStore,
            ),
            IconButton(
              tooltip: 'تغيير الحساب',
              icon: const Icon(Icons.switch_account_rounded),
              onPressed: () => setState(() => _loggedIn = false),
            ),
            InkWell(
              onTap: _openCoinsStore,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.redAccent, size: 18),
                    const SizedBox(width: 4),
                    Text('$_hearts', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 10),
                    const Icon(Icons.monetization_on, color: Color(0xFFFFD166), size: 18),
                    const SizedBox(width: 4),
                    Text('$_coins', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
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
                            borderRadius: BorderRadius.circular(14),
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
                            childAspectRatio: 0.92,
                          ),
                          itemCount: _categories.length,
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            final accent = _accentForCategory(cat.categoryId);
                            final catKey = _categoryKey(cat, index);
                            return InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => StagesScreen(
                                      category: cat,
                                      hearts: _hearts,
                                      coins: _coins,
                                      unlockedStage:
                                          _unlockedByCategory[catKey] ?? 1,
                                      onStageFinished: (result) {
                                        setState(() {
                                          _coins = (result['coins'] as int?) ?? _coins;
                                          _hearts =
                                              (result['hearts'] as int?) ?? _hearts;
                                          final done =
                                              result['completed_stage'] as int?;
                                          final currentUnlocked =
                                              _unlockedByCategory[catKey] ?? 1;
                                          if (done != null &&
                                              done >= currentUnlocked &&
                                              done < cat.stages.length) {
                                            _unlockedByCategory[catKey] = done + 1;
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
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: accent.withOpacity(0.28),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundColor: accent.withOpacity(0.12),
                                      child: Icon(
                                        _iconForCategory(cat.categoryId),
                                        size: 32,
                                        color: accent,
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
