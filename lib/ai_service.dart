import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

class AiService {
  AiService._();

  static final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      maxOutputTokens: 2048,
    ),
  );

  static Future<List<Map<String, dynamic>>> generateQuiz({
    required String topic,
    required String difficulty,
    int questionCount = 5,
  }) async {
    final cleanTopic = topic.trim();

    if (cleanTopic.isEmpty) {
      throw ArgumentError('Please enter a quiz topic.');
    }

    final prompt =
        '''
Create exactly $questionCount multiple-choice quiz questions.

Topic: $cleanTopic
Difficulty: $difficulty

Return only valid JSON in this format:
{
  "questions": [
    {
      "question": "Question text",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 0,
      "explanation": "Short explanation"
    }
  ]
}

Rules:
- Exactly four options per question.
- correctIndex must be 0, 1, 2, or 3.
- Only one option is correct.
- Include a short explanation for every answer.
- Return exactly $questionCount questions.
- Do not include Markdown or text outside the JSON.
''';

    final response = await _model.generateContent([Content.text(prompt)]);

    final responseText = response.text;

    if (responseText == null || responseText.trim().isEmpty) {
      throw Exception('AI returned an empty response. Try again.');
    }

    final decoded = jsonDecode(responseText);

    if (decoded is! Map || decoded['questions'] is! List) {
      throw const FormatException('Invalid quiz response from AI.');
    }

    final rawQuestions = decoded['questions'] as List;

    if (rawQuestions.length != questionCount) {
      throw const FormatException(
        'AI returned an unexpected number of questions. Try again.',
      );
    }

    final questions = <Map<String, dynamic>>[];

    for (final item in rawQuestions) {
      if (item is! Map) {
        throw const FormatException('Invalid question data.');
      }

      final question = Map<String, dynamic>.from(item);
      final options = question['options'];
      final correctIndex = question['correctIndex'];

      if (question['question'] is! String ||
          question['explanation'] is! String ||
          options is! List ||
          options.length != 4 ||
          options.any((option) => option is! String) ||
          correctIndex is! int ||
          correctIndex < 0 ||
          correctIndex > 3) {
        throw const FormatException('AI returned invalid question fields.');
      }

      questions.add(question);
    }

    return questions;
  }
}
