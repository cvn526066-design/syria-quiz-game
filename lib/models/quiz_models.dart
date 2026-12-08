class QuizQuestion {
  final String id;
  final String type;
  final String prompt;
  final List<String> options;
  final List<String?> optionImages;
  final int correctIndex;
  final String? audioUrl;
  final String? imageUrl;
  final String? explanation;

  QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    required this.options,
    this.optionImages = const [],
    required this.correctIndex,
    this.audioUrl,
    this.imageUrl,
    this.explanation,
  });

  static String? _cleanNullable(dynamic val) {
    if (val == null) return null;
    final s = val.toString().trim();
    return s.isEmpty ? null : s;
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List<dynamic>? ?? []);
    final parsedOptions = <String>[];
    final parsedOptionImages = <String?>[];
    String? firstOptionImage;

    for (final opt in rawOptions) {
      if (opt is Map) {
        final mapOpt = Map<String, dynamic>.from(opt);
        final label = (mapOpt['label'] ??
                mapOpt['text'] ??
                mapOpt['name'] ??
                mapOpt['title'] ??
                '')
            .toString();
        final img = _cleanNullable(mapOpt['image_url'] ?? mapOpt['imageUrl']);
        parsedOptions.add(label);
        parsedOptionImages.add(img);
        firstOptionImage ??= img;
      } else {
        parsedOptions.add(opt.toString());
        parsedOptionImages.add(null);
      }
    }

    String promptText =
        (json['prompt'] ?? json['question'] ?? json['title'] ?? '').toString();
    final typeStr = (json['type'] ?? 'text').toString();

    if (promptText.trim().isEmpty && typeStr == 'true_false') {
      promptText = (json['statement'] ?? '').toString();
    }
    if (promptText.trim().isEmpty && typeStr == 'proverb_complete') {
      promptText = (json['template'] ?? '').toString();
    }

    List<String> finalOptions = parsedOptions;
    int resolvedCorrectIndex = (json['correct_index'] as int?) ??
        (json['correctIndex'] as int?) ??
        0;

    if (finalOptions.isEmpty && typeStr == 'true_false') {
      finalOptions = ['صح', 'خطأ'];
      final isTrue = json['is_true'] == true || json['isTrue'] == true;
      resolvedCorrectIndex = isTrue ? 0 : 1;
    }

    final parsedAudio = _cleanNullable(
      json['audio_url'] ?? json['audioUrl'] ?? json['audio'],
    );
    final parsedImage = _cleanNullable(
          json['image_url'] ?? json['imageUrl'] ?? json['image'],
        ) ??
        firstOptionImage;

    final instructionText = _cleanNullable(json['instruction']);

    return QuizQuestion(
      id: (json['id'] ?? '').toString(),
      type: typeStr,
      prompt: promptText,
      options: finalOptions,
      optionImages: parsedOptionImages,
      correctIndex: resolvedCorrectIndex,
      audioUrl: parsedAudio,
      imageUrl: parsedImage,
      explanation: instructionText ?? _cleanNullable(json['explanation']),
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

  factory QuizStage.fromJson(Map<String, dynamic> json, {int fallbackNumber = 1}) {
    if (json['questions'] is List) {
      final rawQuestions = (json['questions'] as List<dynamic>)
          .where((e) => e is Map)
          .map((e) => QuizQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      return QuizStage(
        stageNumber: (json['stage_number'] as int?) ??
            (json['stageNumber'] as int?) ??
            fallbackNumber,
        stageTitle: (json['stage_title'] ??
                json['stageTitle'] ??
                json['title'] ??
                'مرحلة $fallbackNumber')
            .toString(),
        rewardCoins: (json['reward_coins'] as int?) ??
            (json['rewardCoins'] as int?) ??
            50,
        questions: rawQuestions,
      );
    }

    final singleQuestion = QuizQuestion.fromJson(json);
    final titleText = (json['title'] ?? '').toString().trim();

    return QuizStage(
      stageNumber: fallbackNumber,
      stageTitle: titleText.isNotEmpty ? titleText : 'مرحلة $fallbackNumber',
      rewardCoins: 50,
      questions: [singleQuestion],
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
    final rawStages = (json['stages'] as List<dynamic>? ?? []);
    final parsedStages = <QuizStage>[];

    for (var i = 0; i < rawStages.length; i++) {
      final item = rawStages[i];
      if (item is Map) {
        parsedStages.add(
          QuizStage.fromJson(
            Map<String, dynamic>.from(item),
            fallbackNumber: i + 1,
          ),
        );
      }
    }

    return QuizCategory(
      categoryId: (json['category_id'] ??
              json['categoryId'] ??
              json['id'] ??
              '')
          .toString(),
      categoryTitle: (json['category_title'] ??
              json['categoryTitle'] ??
              json['title'] ??
              'تحدي')
          .toString(),
      stages: parsedStages,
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

    if (json['challenges'] is List) {
      final challenges = (json['challenges'] as List<dynamic>)
          .where((e) => e is Map)
          .map((e) => QuizCategory.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return QuizDataBundle(categories: challenges);
    }

    return QuizDataBundle(categories: [QuizCategory.fromJson(json)]);
  }
}
