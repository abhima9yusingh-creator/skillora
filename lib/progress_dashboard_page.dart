import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'progress_service.dart';

class ProgressDashboardPage extends StatelessWidget {
  const ProgressDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Learning Progress')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ProgressService.watchAttempts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 42),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load your progress.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const ProgressDashboardPage(),
                          ),
                        );
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          int totalCorrect = 0;
          int totalQuestions = 0;
          final Map<String, List<int>> topicScores = {};

          for (final doc in docs) {
            final data = doc.data();
            final score = (data['score'] as num?)?.toInt() ?? 0;
            final total = (data['totalQuestions'] as num?)?.toInt() ?? 0;
            final topic = (data['topic'] as String?) ?? 'Untitled';

            totalCorrect += score;
            totalQuestions += total;

            topicScores.putIfAbsent(topic, () => [0, 0]);
            topicScores[topic]![0] += score;
            topicScores[topic]![1] += total;
          }

          final accuracy = totalQuestions == 0
              ? 0.0
              : totalCorrect / totalQuestions * 100;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF315EED), Color(0xFF176E9D)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.insights_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Your learning journey',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      docs.isEmpty
                          ? 'Complete your first AI quiz to start tracking progress.'
                          : 'Keep practising. Every quiz is a chance to improve.',
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.quiz_rounded,
                      label: 'Quizzes',
                      value: '${docs.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.track_changes_rounded,
                      label: 'Accuracy',
                      value: '${accuracy.toStringAsFixed(1)}%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _MetricCard(
                icon: Icons.check_circle_outline_rounded,
                label: 'Correct answers',
                value: '$totalCorrect / $totalQuestions',
              ),
              const SizedBox(height: 26),
              Text('Topic performance', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              if (topicScores.isEmpty)
                const _EmptyCard(
                  message: 'Your topic performance will appear here.',
                )
              else
                ...topicScores.entries.map((entry) {
                  final correct = entry.value[0];
                  final total = entry.value[1];
                  final rate = total == 0 ? 0.0 : correct / total;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text('${(rate * 100).toStringAsFixed(0)}%'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: rate,
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            '$correct correct out of $total questions',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 24),
              Text('Recent quizzes', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              if (docs.isEmpty)
                const _EmptyCard(
                  message: 'No saved quizzes yet. Open AI Quiz Generator, complete a quiz and submit your answers.',
                )
              else
                ...docs.take(20).map((doc) {
                  final data = doc.data();
                  final topic = (data['topic'] as String?) ?? 'Untitled quiz';
                  final difficulty =
                      (data['difficulty'] as String?) ?? 'Beginner';
                  final score = (data['score'] as num?)?.toInt() ?? 0;
                  final total = (data['totalQuestions'] as num?)?.toInt() ?? 0;
                  final createdAt = data['createdAt'];

                  String dateLabel = 'Date unavailable';
                  if (createdAt is Timestamp) {
                    final date = createdAt.toDate().toLocal();
                    dateLabel =
                        '${date.day.toString().padLeft(2, '0')}/'
                        '${date.month.toString().padLeft(2, '0')}/'
                        '${date.year}';
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.menu_book_rounded),
                      ),
                      title: Text(topic),
                      subtitle: Text('$difficulty • $dateLabel'),
                      trailing: Text(
                        '$score/$total',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 27),
            const SizedBox(height: 12),
            Text(label, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 5),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}
