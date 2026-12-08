import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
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
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _currentIndex = 0;
  late int _hearts;
  late int _coins;
  int? _selectedOption;
  bool _answered = false;
  bool _isPlayingAudio = false;
  bool _isLoadingAudio = false;
  String? _audioError;

  @override
  void initState() {
    super.initState();
    _hearts = widget.initialHearts;
    _coins = widget.initialCoins;

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlayingAudio = state == PlayerState.playing;
        if (state != PlayerState.playing) {
          _isLoadingAudio = false;
        }
      });
    });
  }

  QuizQuestion get _question => widget.stage.questions[_currentIndex];

  Future<void> _toggleAudio() async {
    final sourcePath = _question.audioUrl;
    if (sourcePath == null || sourcePath.isEmpty) {
      setState(() {
        _audioError = 'لا يوجد ملف أو رابط صوتي مرفق بهذا السؤال حالياً';
      });
      return;
    }

    if (_isPlayingAudio) {
      await _audioPlayer.pause();
      return;
    }

    setState(() {
      _isLoadingAudio = true;
      _audioError = null;
    });

    try {
      if (sourcePath.startsWith('http://') || sourcePath.startsWith('https://')) {
        await _audioPlayer.play(UrlSource(sourcePath));
      } else {
        final cleanedAsset = sourcePath.startsWith('assets/')
            ? sourcePath.replaceFirst('assets/', '')
            : sourcePath;
        await _audioPlayer.play(AssetSource(cleanedAsset));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingAudio = false;
        _isPlayingAudio = false;
        _audioError = 'تعذر تشغيل المقطع الصوتي (تأكد من وجود الملف أو الرابط).';
      });
    }
  }

  void _selectOption(int index) {
    if (_answered || _hearts <= 0) return;
    final isCorrect = index == _question.correctIndex;

    setState(() {
      _selectedOption = index;
      _answered = true;
      if (isCorrect) {
        _coins += 10;
      } else {
        _hearts = (_hearts - 1).clamp(0, 99);
      }
    });
  }

  Future<void> _nextQuestion() async {
    await _audioPlayer.stop();
    if (_hearts <= 0) {
      if (!mounted) return;
      Navigator.pop(context, {'coins': _coins, 'hearts': _hearts});
      return;
    }

    if (_currentIndex + 1 < widget.stage.questions.length) {
      setState(() {
        _currentIndex += 1;
        _selectedOption = null;
        _answered = false;
        _audioError = null;
      });
    } else {
      if (!mounted) return;
      Navigator.pop(context, {
        'coins': _coins + widget.stage.rewardCoins,
        'hearts': _hearts,
        'completed_stage': widget.stage.stageNumber,
      });
    }
  }

  Widget _buildImageBox(String imagePath) {
    final isNet =
        imagePath.startsWith('http://') || imagePath.startsWith('https://');
    return Container(
      margin: const EdgeInsets.only(top: 12),
      height: 170,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6F4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB7DEC9)),
      ),
      child: isNet
          ? Image.network(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Center(
                child: Text('الصورة غير متوفرة حالياً'),
              ),
            )
          : Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Center(
                child: Text('ارفع ملف الصورة في مجلد assets/images/'),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _question;
    final total = widget.stage.questions.length;
    final progress = total == 0 ? 0.0 : (_currentIndex + 1) / total;
    final isAudioQuestion =
        q.type.toLowerCase().contains('audio') || q.audioUrl != null;
    final isImageQuestion =
        q.type.toLowerCase().contains('image') || q.imageUrl != null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFBF5E8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E6B4B),
          foregroundColor: Colors.white,
          title: Text(
            widget.stage.stageTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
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
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'السؤال ${_currentIndex + 1} من $total',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    widget.categoryTitle,
                    style: const TextStyle(color: Color(0xFF1E6B4B)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade300,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Color(0xFF1E6B4B)),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFB7DEC9), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      q.prompt,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                      ),
                    ),
                    if (isImageQuestion && q.imageUrl != null)
                      _buildImageBox(q.imageUrl!),
                    if (isAudioQuestion) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F9F5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF1E6B4B).withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E6B4B),
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: _isLoadingAudio ? null : _toggleAudio,
                                  icon: _isLoadingAudio
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Icon(
                                          _isPlayingAudio
                                              ? Icons.pause_rounded
                                              : Icons.volume_up_rounded,
                                        ),
                                  label: Text(
                                    _isLoadingAudio
                                        ? 'تحميل...'
                                        : _isPlayingAudio
                                            ? 'إيقاف'
                                            : 'استمع للمقطع',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _isPlayingAudio
                                        ? 'المقطع قيد التشغيل...'
                                        : 'اضغط لتشغيل المقطع الصوتي',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            if (_audioError != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                _audioError!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.builder(
                  itemCount: q.options.length,
                  itemBuilder: (context, idx) {
                    final isSelected = _selectedOption == idx;
                    final isCorrect = idx == q.correctIndex;

                    Color borderColor = Colors.grey.shade300;
                    Color bgColor = Colors.white;

                    if (_answered) {
                      if (isCorrect) {
                        borderColor = Colors.green;
                        bgColor = const Color(0xFFE8F7EE);
                      } else if (isSelected) {
                        borderColor = Colors.redAccent;
                        bgColor = const Color(0xFFFDECEC);
                      }
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _answered ? null : () => _selectOption(idx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor, width: 1.5),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor:
                                    const Color(0xFF1E6B4B).withOpacity(0.12),
                                child: Text(
                                  '${idx + 1}',
                                  style: const TextStyle(
                                    color: Color(0xFF1E6B4B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  q.options[idx],
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (_answered && isCorrect)
                                const Icon(Icons.check_circle, color: Colors.green),
                              if (_answered && isSelected && !isCorrect)
                                const Icon(Icons.cancel, color: Colors.redAccent),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_answered) ...[
                if (q.explanation != null && q.explanation!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      q.explanation!,
                      style: const TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                  ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E6B4B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _nextQuestion,
                  child: Text(
                    _hearts <= 0
                        ? 'إنهاء الجولة'
                        : (_currentIndex + 1 < total ? 'السؤال التالي' : 'إنهاء المرحلة'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
