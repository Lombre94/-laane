import 'package:flutter/foundation.dart';
import '../models/quiz_session.dart';
import '../services/notification_service.dart';
import '../services/quiz_service.dart';

enum QuizState { idle, loading, active, submitting, completed, error }

class QuizProvider extends ChangeNotifier {
  final _quizService = QuizService();
  final _notifService = NotificationService();

  QuizState _state = QuizState.idle;
  QuizSession? _session;
  String? _errorMessage;
  int? _lastAnsweredIndex; // index of the just-answered question
  bool _showingExplanation = false;

  QuizState get state => _state;
  QuizSession? get session => _session;
  String? get errorMessage => _errorMessage;
  int? get lastAnsweredIndex => _lastAnsweredIndex;
  bool get showingExplanation => _showingExplanation;

  bool get hasSession => _session != null;
  int get currentIndex => _session?.currentIndex ?? 0;
  int get totalQuestions => _session?.questions.length ?? 0;
  double get progress =>
      totalQuestions == 0 ? 0 : currentIndex / totalQuestions;

  Future<void> loadQuiz({
    required String userId,
    required String classId,
    required String subjectId,
    required String chapterId,
    required String chapterContent,
    required String languageCode,
    required String chapterTitle,
    required String subjectLabel,
  }) async {
    _state = QuizState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _session = await _quizService.loadOrCreate(
        userId: userId,
        classId: classId,
        subjectId: subjectId,
        chapterId: chapterId,
        chapterContent: chapterContent,
        languageCode: languageCode,
      );

      if (!_session!.completed) {
        await _notifService.scheduleQuizReminder(
          classId: classId,
          subjectId: subjectId,
          chapterId: chapterId,
          chapterTitle: chapterTitle,
          subjectLabel: subjectLabel,
          isFrench: languageCode == 'fr',
        );
      }

      _state = _session!.completed ? QuizState.completed : QuizState.active;
    } catch (e) {
      _state = QuizState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> submitAnswer(int selectedOption, String languageCode) async {
    if (_session == null || _state != QuizState.active) return;

    final questionIndex = _session!.currentIndex;
    _state = QuizState.submitting;
    _lastAnsweredIndex = questionIndex;
    notifyListeners();

    _session = await _quizService.submitAnswer(
      session: _session!,
      questionIndex: questionIndex,
      selectedOption: selectedOption,
      languageCode: languageCode,
    );

    final question = _session!.questions[questionIndex];
    final isWrong = selectedOption != question.correctIndex;
    _showingExplanation = isWrong;

    if (_session!.completed) {
      _state = QuizState.completed;
      await _notifService.cancelQuizReminder();
    } else {
      _state = QuizState.active;
    }
    notifyListeners();
  }

  void dismissExplanation() {
    _showingExplanation = false;
    notifyListeners();
  }

  void reset() {
    _state = QuizState.idle;
    _session = null;
    _errorMessage = null;
    _lastAnsweredIndex = null;
    _showingExplanation = false;
    notifyListeners();
  }
}
