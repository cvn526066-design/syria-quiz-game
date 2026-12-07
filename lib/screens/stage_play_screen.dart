import 'dart:async';
import 'package:flutter/material.dart';
import '../models/quiz_models.dart';

class StagePlayScreen extends StatefulWidget {
  final String categoryTitle;
  final QuizStage stage;
  final int initialHearts;
  final int initialCoins;

  const StagePlayScreen({
    super.key,
    required this.categoryTitle,
    required this.stage,
    required this.initialHearts,
    required this.initialCoins,
  });

  @override
  State<StagePlayScreen> createState() => _StagePlayScreenState();
}

class _StagePlayScreenState extends State<StagePlayScreen> {
  int _questionIndex = 0;
  late int _hearts;
  late int _coins;
  int _score = 0;
  late int _secondsLeft;
  Timer? _timer;
  int? _selectedOption;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _hearts = widget.initialHearts;
    _coins = widget.initialCoins;
    _startQuestionTimer();
  }

  QuizQuestion get _currentQuestion => widget.stage.questions[_questionIndex];

  void _startQuestionTimer() {
    _timer?.cancel();
    _secondsLeft = _currentQuestion.timeLimit;
    _selectedOption = null;
    _answered = false;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        _handleWrongOrTimeout();
      }
    });
  }

  void _handleWrongOrTimeout() {
    if (_answered) return;
    _timer?.cancel();
    setState(() {
      _answered = true;
      _hearts = (_hearts > 0) ? _hearts - 1 : 0;
    });
  }

  void _selectOption(int index) {
    if (_answered) return;
    _timer?.cancel();
    final isCorrect = index == _currentQuestion.correctIndex;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (isCorrect) {
        _score += 10;
      } else {
        _hearts = (_hearts > 0) ? _hearts - 1 : 0;
      }
    });
  }

  void _nextStep() {
    if (_hearts <= 0) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('خلصت القلوب'),
          content: Text('رصيدك الحالي: $_coins كوينز'),
          actions: [
            if (_coins >= 500)
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _coins -= 500;
                    _hearts = 1;
                    _answered = false;
                  });
                  _startQuestionTimer();
                },
                child: const Text('شراء قلب مقابل 500 كوينز'),
              ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context, {'coins': _coins, 'hearts': _hearts});
              },
              child: const Text('الرئيسية'),
            ),
          ],
        ),
      );
      return;
    }

    if (_questionIndex + 1 < widget.stage.questions.length) {
      setState(() => _questionIndex++);
      _startQuestionTimer();
    } else {
      _coins += widget.stage.rewardCoins;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('برافو! أنهيت المرحلة'),
          content: Text(
            'نقاط المرحلة: $_score\nمكافأة المرحلة: +${widget.stage.rewardCoins} كوينز',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context, {
                  'coins': _coins,
                  'hearts': _hearts,
                  'completed_stage': widget.stage.stageNumber,
                });
              },
              child: const Text('العودة للمراحل'),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _currentQuestion;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFBF5E8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E6B4B),
          foregroundColor: Colors.white,
          title: Text('${widget.categoryTitle} - ${widget.stage.stageTitle}'),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('♥ $_hearts  |  🪙 $_coins'),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'سؤال ${_questionIndex + 1} من ${widget.stage.questions.length}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Chip(label: Text(q.badge)),
              const SizedBox(height: 12),
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFFE7A922),
                child: Text(
                  '$_secondsLeft',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E6B4B),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFB7DEC9)),
                ),
                child: Text(
                  q.prompt,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(q.options.length, (i) {
                Color? bg;
                if (_answered) {
                  if (i == q.correctIndex) {
                    bg = Colors.green.shade100;
                  } else if (i == _selectedOption) {
                    bg = Colors.red.shade100;
                  }
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: bg ?? Colors.white,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                          side: const BorderSide(color: Color(0xFFB7DEC9)),
                        ),
                      ),
                      onPressed: () => _selectOption(i),
                      child: Text(q.options[i], style: const TextStyle(fontSize: 16)),
                    ),
                  ),
                );
              }),
              const Spacer(),
              if (_answered)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E6B4B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _nextStep,
                    child: Text(_hearts <= 0 ? 'متابعة' : 'السؤال التالي'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

