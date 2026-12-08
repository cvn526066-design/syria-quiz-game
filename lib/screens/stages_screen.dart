import 'package:flutter/material.dart';
import '../models/quiz_models.dart';
import 'stage_play_screen.dart';

class StagesScreen extends StatelessWidget {
  final QuizCategory category;
  final int hearts;
  final int coins;
  final int unlockedStage;
  final void Function(Map<String, dynamic> result) onStageFinished;

  const StagesScreen({
    super.key,
    required this.category,
    required this.hearts,
    required this.coins,
    required this.unlockedStage,
    required this.onStageFinished,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFBF5E8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E6B4B),
          foregroundColor: Colors.white,
          title: Text(
            category.categoryTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.favorite, color: Colors.redAccent, size: 18),
                  const SizedBox(width: 4),
                  Text('$hearts', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 10),
                  const Icon(Icons.monetization_on, color: Color(0xFFE7A922), size: 18),
                  const SizedBox(width: 4),
                  Text('$coins', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: category.stages.length,
          itemBuilder: (context, index) {
            final stage = category.stages[index];
            final isUnlocked = stage.stageNumber <= unlockedStage;

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isUnlocked ? const Color(0xFFB7DEC9) : Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor:
                      isUnlocked ? const Color(0xFF1E6B4B) : Colors.grey.shade300,
                  child: Icon(
                    isUnlocked ? Icons.play_arrow_rounded : Icons.lock,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                title: Text(
                  stage.stageTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text(
                  '${stage.questions.length} أسئلة  •  مكافأة ${stage.rewardCoins} كوينز',
                ),
                onTap: !isUnlocked
                    ? null
                    : () async {
                        if (hearts <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('القلوب 0! ارجع للشاشة الرئيسية لتعبئتها'),
                            ),
                          );
                          return;
                        }
                        final res = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StagePlayScreen(
                              categoryTitle: category.categoryTitle,
                              stage: stage,
                              initialHearts: hearts,
                              initialCoins: coins,
                            ),
                          ),
                        );
                        if (res is Map) {
                          onStageFinished(Map<String, dynamic>.from(res));
                        }
                      },
              ),
            );
          },
        ),
      ),
    );
  }
}
