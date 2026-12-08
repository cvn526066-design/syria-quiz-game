class QuizQuestion {
  final String id;
  final String type;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String? audioUrl;
  final String? imageUrl;
  final String? explanation;

  QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.audioUrl,
    this.imageUrl,
    this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    final parsedAudio =
        (json['audio_url'] ?? json['audioUrl'] ?? json['audio'])?.toString();
    final parsedImage =
        (json['image_url'] ?? json['imageUrl'] ?? json['image'])?.toString();

    return QuizQuestion(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? 'text').toString(),
      prompt: (json['prompt'] ?? json['question'] ?? '').toString(),
      options: rawOptions,
      correctIndex: (json['correct_index'] as int?) ??
          (json['correctIndex'] as int?) ??
          0,
      audioUrl: (parsedAudio != null && parsedAudio.trim().isNotEmpty)
          ? parsedAudio.trim()
          : null,
      imageUrl: (parsedImage != null && parsedImage.trim().isNotEmpty)
          ? parsedImage.trim()
          : null,
      explanation: json['explanation']?.toString(),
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
    final rawQuestions = (json['questions'] as List<dynamic>? ?? [])
        .where((e) => e is Map)
        .map((e) => QuizQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return QuizStage(
      stageNumber: (json['stage_number'] as int?) ??
          (json['stageNumber'] as int?) ??
          1,
      stageTitle:
          (json['stage_title'] ?? json['stageTitle'] ?? 'مرحلة').toString(),
      rewardCoins: (json['reward_coins'] as int?) ??
          (json['rewardCoins'] as int?) ??
          50,
      questions: rawQuestions,
    );
  }
}

class QuizCategory {
  final String categoryId;
  final String categoryTitle;
  final List<QuizStage> stages;

  QuizCategory({
    required this.categoryId,
    required this.categoryTitle,
    required this.stages,
  });

  factory QuizCategory.fromJson(Map<String, dynamic> json) {
    final rawStages = (json['stages'] as List<dynamic>? ?? [])
        .where((e) => e is Map)
        .map((e) => QuizStage.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return QuizCategory(
      categoryId: (json['category_id'] ?? json['categoryId'] ?? '').toString(),
      categoryTitle:
          (json['category_title'] ?? json['categoryTitle'] ?? 'مسابقات')
              .toString(),
      stages: rawStages,
    );
  }
}

class QuizDataBundle {
  final List<QuizCategory> categories;

  QuizDataBundle({required this.categories});

  factory QuizDataBundle.fromJson(Map<String, dynamic> json) {
    if (json['categories'] is List) {
      final cats = (json['categories'] as List<dynamic>)
          .where((e) => e is Map)
          .map((e) => QuizCategory.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return QuizDataBundle(categories: cats);
    }
    return QuizDataBundle(categories: [QuizCategory.fromJson(json)]);
  }
}
