import 'package:flutter/material.dart';

import 'ai_service.dart';
import 'progress_service.dart';
import 'bitz_service.dart';

class AiQuizPage extends StatefulWidget {
  const AiQuizPage({super.key});

  @override
  State<AiQuizPage> createState() => _AiQuizPageState();
}

class _AiQuizPageState extends State<AiQuizPage> {
  final _topicController = TextEditingController();

  String _difficulty = 'Beginner';
  bool _loading = false;
  bool _savingResult = false;
  List<Map<String, dynamic>> _questions = [];
  final Map<int, int> _answers = {};
  bool _submitted = false;
  String? _error;
  String? _saveMessage;

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _generateQuiz() async {
    if (_topicController.text.trim().isEmpty) {
      setState(() => _error = 'Enter a topic first.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _error = null;
      _questions = [];
      _answers.clear();
      _submitted = false;
    });

    try {
      final result = await AiService.generateQuiz(
        topic: _topicController.text.trim(),
        difficulty: _difficulty,
        questionCount: 5,
      );

      if (!mounted) return;

      setState(() {
        _questions = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Quiz generate nahi hua. Please try again.\n$e';
      });
    }
  }

  int get _score {
    int score = 0;

    for (int i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i]['correctIndex']) {
        score++;
      }
    }

    return score;
  }

  Future<void> _submitQuiz() async {
    if (_answers.length != _questions.length ||
        _questions.isEmpty ||
        _savingResult ||
        _submitted) {
      return;
    }

    setState(() {
      _savingResult = true;
      _saveMessage = null;
    });

    final score = _score;
    final total = _questions.length;
    final isPerfect = score == total;

    try {
      await ProgressService.saveQuizAttempt(
        topic: _topicController.text.trim(),
        difficulty: _difficulty,
        score: score,
        totalQuestions: total,
      );

      String message = 'Quiz result saved to your progress!';

      if (isPerfect) {
        try {
          await BitzService.addUnverifiedReward(
            eventId: 'perfect_quiz_${DateTime.now().microsecondsSinceEpoch}',
            bitz: 1,
            reason: 'Perfect quiz score',
          );

          message = 'Perfect score! +1 unverified Bitz earned!';
        } catch (e) {
          message = 'Quiz saved, but Bitz reward could not be added: $e';
        }
      }

      if (!mounted) return;

      setState(() {
        _submitted = true;
        _savingResult = false;
        _saveMessage = message;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _savingResult = false;
        _saveMessage = 'Result could not be saved. Check your login and internet, then try again.';
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_saveMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome_rounded),
            SizedBox(width: 10),
            Text('AI Quiz Generator'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF315EED), Color(0xFF176E9D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.psychology_alt_rounded,
                  color: Colors.white,
                  size: 38,
                ),
                SizedBox(height: 14),
                Text(
                  'Learn smarter with AI',
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Choose a topic and let AI create a quiz just for you.',
                  style: TextStyle(color: Colors.white70, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _topicController,
            enabled: !_loading,
            decoration: const InputDecoration(
              labelText: 'Quiz topic',
              hintText: 'e.g. Flutter, Science, Mathematics',
              prefixIcon: Icon(Icons.lightbulb_outline_rounded),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _difficulty,
            decoration: const InputDecoration(
              labelText: 'Difficulty',
              prefixIcon: Icon(Icons.tune_rounded),
            ),
            items: const [
              DropdownMenuItem(value: 'Beginner', child: Text('Beginner')),
              DropdownMenuItem(
                value: 'Intermediate',
                child: Text('Intermediate'),
              ),
              DropdownMenuItem(value: 'Advanced', child: Text('Advanced')),
            ],
            onChanged: _loading
                ? null
                : (value) {
                    if (value != null) {
                      setState(() => _difficulty = value);
                    }
                  },
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _loading ? null : _generateQuiz,
            icon: _loading
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.auto_awesome_rounded),
            label: Text(_loading ? 'Generating quiz...' : 'Generate quiz'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ],
          if (_questions.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text(
              _submitted ? 'Your results' : 'Your quiz',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            if (_submitted)
              Text(
                'You scored $_score out of ${_questions.length}.',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              )
            else
              Text(
                '${_questions.length} questions · $_difficulty',
                style: theme.textTheme.bodyMedium,
              ),
            const SizedBox(height: 14),
            ...List.generate(_questions.length, (index) {
              final question = _questions[index];
              final options = List<String>.from(question['options'] as List);
              final correctIndex = question['correctIndex'] as int;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'QUESTION ${index + 1}',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        question['question'] as String,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(options.length, (optionIndex) {
                        final isCorrect = optionIndex == correctIndex;
                        final isSelected = _answers[index] == optionIndex;

                        Color? tileColor;

                        if (_submitted && isCorrect) {
                          tileColor = Colors.green.withValues(alpha: 0.12);
                        } else if (_submitted && isSelected && !isCorrect) {
                          tileColor = theme.colorScheme.errorContainer;
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 7),
                          decoration: BoxDecoration(
                            color: tileColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _submitted && isCorrect
                                  ? Colors.green
                                  : theme.dividerColor,
                            ),
                          ),
                          child: RadioListTile<int>(
                            value: optionIndex,
                            groupValue: _answers[index],
                            onChanged: (_submitted || _loading)
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() => _answers[index] = value);
                                    }
                                  },
                            title: Text(options[optionIndex]),
                            dense: true,
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                        );
                      }),
                      if (_submitted) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Explanation',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          question['explanation'] as String,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 4),
            if (!_submitted)
              FilledButton.icon(
                onPressed:
                    (_answers.length == _questions.length && !_savingResult)
                    ? _submitQuiz
                    : null,
                icon: _savingResult
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline_rounded),
                label: Text(
                  _savingResult ? 'Saving result...' : 'Submit answers',
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: _generateQuiz,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try another quiz'),
              ),
            if (_saveMessage != null) ...[
              const SizedBox(height: 8),
              Text(_saveMessage!),
            ],
          ],
        ],
      ),
    );
  }
}
