import 'dart:convert';
import 'quiz_question.dart';

enum RegistrationGate { none, invite1, invite2, blocked }

class QuizSession {
  final String id; // {userId}_{classId}_{subjectId}_{chapterId}
  final String userId;
  final String classId;
  final String subjectId;
  final String chapterId;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final Map<int, int> answers; // questionIndex → selectedOptionIndex
  final Map<int, String> explanations; // questionIndex → wrong-answer explanation
  final int score;
  final bool completed;
  final DateTime startedAt;
  final DateTime? completedAt;

  const QuizSession({
    required this.id,
    required this.userId,
    required this.classId,
    required this.subjectId,
    required this.chapterId,
    required this.questions,
    required this.currentIndex,
    required this.answers,
    required this.explanations,
    required this.score,
    required this.completed,
    required this.startedAt,
    this.completedAt,
  });

  static String makeId(
          String userId, String classId, String subjectId, String chapterId) =>
      '${userId}_${classId}_${subjectId}_$chapterId';

  QuizSession copyWith({
    int? currentIndex,
    Map<int, int>? answers,
    Map<int, String>? explanations,
    int? score,
    bool? completed,
    DateTime? completedAt,
  }) =>
      QuizSession(
        id: id,
        userId: userId,
        classId: classId,
        subjectId: subjectId,
        chapterId: chapterId,
        questions: questions,
        currentIndex: currentIndex ?? this.currentIndex,
        answers: answers ?? this.answers,
        explanations: explanations ?? this.explanations,
        score: score ?? this.score,
        completed: completed ?? this.completed,
        startedAt: startedAt,
        completedAt: completedAt ?? this.completedAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'classId': classId,
        'subjectId': subjectId,
        'chapterId': chapterId,
        'questions': questions.map((q) => q.toMap()).toList(),
        'currentIndex': currentIndex,
        'answers': answers.map((k, v) => MapEntry(k.toString(), v)),
        'explanations': explanations.map((k, v) => MapEntry(k.toString(), v)),
        'score': score,
        'completed': completed,
        'startedAt': startedAt.millisecondsSinceEpoch,
        'completedAt': completedAt?.millisecondsSinceEpoch,
      };

  factory QuizSession.fromMap(Map<String, dynamic> m) => QuizSession(
        id: m['id'] as String,
        userId: m['userId'] as String,
        classId: m['classId'] as String,
        subjectId: m['subjectId'] as String,
        chapterId: m['chapterId'] as String,
        questions: (m['questions'] as List)
            .map((q) => QuizQuestion.fromMap(Map<String, dynamic>.from(q as Map)))
            .toList(),
        currentIndex: m['currentIndex'] as int? ?? 0,
        answers: (m['answers'] as Map? ?? {}).map(
            (k, v) => MapEntry(int.parse(k.toString()), v as int)),
        explanations: (m['explanations'] as Map? ?? {}).map(
            (k, v) => MapEntry(int.parse(k.toString()), v as String)),
        score: m['score'] as int? ?? 0,
        completed: m['completed'] as bool? ?? false,
        startedAt: DateTime.fromMillisecondsSinceEpoch(
            m['startedAt'] as int? ?? 0),
        completedAt: m['completedAt'] != null
            ? DateTime.fromMillisecondsSinceEpoch(m['completedAt'] as int)
            : null,
      );

  String toJson() => jsonEncode(toMap());
  factory QuizSession.fromJson(String json) =>
      QuizSession.fromMap(jsonDecode(json) as Map<String, dynamic>);
}
