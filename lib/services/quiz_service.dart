import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';
import '../models/quiz_session.dart';
import 'gemini_service.dart';

class QuizService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _gemini = GeminiService();

  // ── Chapter content ────────────────────────────────────────────────────────

  Future<Map<String, bool>> getContentAvailability(
      String classId, String subjectId) async {
    final snap = await _firestore
        .collection('classes')
        .doc(classId)
        .collection('matieres')
        .doc(subjectId)
        .collection('chapitres')
        .get();

    return {
      for (final doc in snap.docs)
        doc.id: doc.data()['actif'] as bool? ?? false
    };
  }

  Future<String?> getChapterContent(
      String classId, String subjectId, String chapterId) async {
    final doc = await _firestore
        .collection('classes')
        .doc(classId)
        .collection('matieres')
        .doc(subjectId)
        .collection('chapitres')
        .doc(chapterId)
        .get();
    if (!doc.exists) return null;
    return doc.data()?['contenu'] as String?;
  }

  // ── Quiz session ──────────────────────────────────────────────────────────

  Future<QuizSession> loadOrCreate({
    required String userId,
    required String classId,
    required String subjectId,
    required String chapterId,
    required String chapterContent,
    required String languageCode,
  }) async {
    final sessionId =
        QuizSession.makeId(userId, classId, subjectId, chapterId);

    // Try to load an existing incomplete session
    final existing = await _loadSession(userId, sessionId);
    if (existing != null && !existing.completed) return existing;

    // Generate new quiz via Gemini
    final questions = await _gemini.generateQuizQuestions(
        chapterContent, languageCode, AppConfig.maxQuizQuestions);

    final session = QuizSession(
      id: sessionId,
      userId: userId,
      classId: classId,
      subjectId: subjectId,
      chapterId: chapterId,
      questions: questions,
      currentIndex: 0,
      answers: {},
      explanations: {},
      score: 0,
      completed: false,
      startedAt: DateTime.now(),
    );

    await _saveSession(userId, session);
    return session;
  }

  Future<QuizSession> submitAnswer({
    required QuizSession session,
    required int questionIndex,
    required int selectedOption,
    required String languageCode,
  }) async {
    final question = session.questions[questionIndex];
    final isCorrect = selectedOption == question.correctIndex;

    final newAnswers = Map<int, int>.from(session.answers)
      ..[questionIndex] = selectedOption;
    final newScore = session.score + (isCorrect ? 1 : 0);
    final newIndex = questionIndex + 1;
    final isLast = newIndex >= session.questions.length;

    QuizSession updated = session.copyWith(
      answers: newAnswers,
      score: newScore,
      currentIndex: newIndex,
      completed: isLast,
      completedAt: isLast ? DateTime.now() : null,
    );

    // Fetch explanation for wrong answers from Gemini
    if (!isCorrect) {
      final explanation = await _gemini.generateWrongAnswerExplanation(
        question: question.question,
        correctAnswer: question.options[question.correctIndex],
        wrongAnswer: question.options[selectedOption],
        languageCode: languageCode,
      );
      final newExplanations = Map<int, String>.from(session.explanations)
        ..[questionIndex] = explanation;
      updated = updated.copyWith(explanations: newExplanations);
    }

    await _saveSession(updated.userId, updated);
    return updated;
  }

  // ── Persistence helpers ───────────────────────────────────────────────────

  Future<QuizSession?> _loadSession(String userId, String sessionId) async {
    if (_auth.currentUser != null) {
      final doc = await _firestore
          .collection(AppConfig.colQuizSessions)
          .doc(sessionId)
          .get();
      if (doc.exists) {
        return QuizSession.fromMap(doc.data()!);
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(AppConfig.prefActiveSession);
      if (json != null) {
        final session = QuizSession.fromJson(json);
        if (session.id == sessionId) return session;
      }
    }
    return null;
  }

  Future<void> _saveSession(String userId, QuizSession session) async {
    if (_auth.currentUser != null) {
      await _firestore
          .collection(AppConfig.colQuizSessions)
          .doc(session.id)
          .set(session.toMap());
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConfig.prefActiveSession, session.toJson());
    }
  }

  Future<Map<String, int>> getChapterScores(
      String userId, String classId, String subjectId) async {
    if (_auth.currentUser != null) {
      final snap = await _firestore
          .collection(AppConfig.colQuizSessions)
          .where('userId', isEqualTo: userId)
          .where('classId', isEqualTo: classId)
          .where('subjectId', isEqualTo: subjectId)
          .where('completed', isEqualTo: true)
          .get();
      return {
        for (final doc in snap.docs)
          doc.data()['chapterId'] as String: doc.data()['score'] as int? ?? 0
      };
    } else {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(AppConfig.prefActiveSession);
      if (json != null) {
        final session = QuizSession.fromJson(json);
        if (session.completed &&
            session.classId == classId &&
            session.subjectId == subjectId) {
          return {session.chapterId: session.score};
        }
      }
      return {};
    }
  }

  Future<QuizSession?> getIncompleteSession(String userId) async {
    if (_auth.currentUser != null) {
      final snap = await _firestore
          .collection(AppConfig.colQuizSessions)
          .where('userId', isEqualTo: userId)
          .where('completed', isEqualTo: false)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        return QuizSession.fromMap(snap.docs.first.data());
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(AppConfig.prefActiveSession);
      if (json != null) {
        final session = QuizSession.fromJson(json);
        if (!session.completed) return session;
      }
    }
    return null;
  }
}
