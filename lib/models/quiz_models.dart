class QuizCategory {
  final String categoryId;
  final String categoryTitle;
  final int totalStages;
  final int questionsPerStage;
  final List<QuizStage> stages;

  QuizCategory({
    required this.categoryId,
    required this.categoryTitle,
    required this.totalStages,
    required this.questionsPerStage,
    required this.stages,
  });

  factory QuizCategory.fromJson(Map<String, dynamic> json) {
    return QuizCategory(
      categoryId: json['category_id'] ?? '',
      categoryTitle: json['category_title'] ?? '',
      totalStages: json['total_stages'] ?? 50,
      questionsPerStage: json['questions_per_stage'] ?? 10,
      stages: ((json['stages'] as List?) ?? [])
          .map((e) => QuizStage.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class QuizStage {
  final int stageNumber;
  final String stageTitle;
  final int rewardCoins;
  final List<QuizQuestion> questions;

  QuizStage({
    required this.stageNumber,
    required this.stageTitle,
    required this.rewardCoins,
    required this.questions,
  });

  factory QuizStage.fromJson(Map<String, dynamic> json) {
    return QuizStage(
      stageNumber: json['stage_number'] ?? 1,
      stageTitle: json['stage_title'] ?? '',
      rewardCoins: json['reward_coins'] ?? 50,
      questions: ((json['questions'] as List?) ?? [])
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class QuizQuestion {
  final String id;
  final String type;
  final String badge;
  final String prompt;
  final String? mediaUrl;
  final List<String> options;
  final int correctIndex;
  final int timeLimit;

  QuizQuestion({
    required this.id,
    required this.type,
    required this.badge,
    required this.prompt,
    this.mediaUrl,
    required this.options,
    required this.correctIndex,
    required this.timeLimit,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] ?? '',
      type: json['type'] ?? 'mcq',
      badge: json['badge'] ?? 'سؤال وجواب',
      prompt: json['prompt'] ?? '',
      mediaUrl: json['media_url'],
      options: List<String>.from(json['options'] ?? const []),
      correctIndex: json['correct_index'] ?? 0,
      timeLimit: json['time_limit'] ?? 10,
    );
  }
}
