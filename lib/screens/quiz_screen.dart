import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chapter.dart';
import '../models/class_level.dart';
import '../models/subject.dart';
import '../models/quiz_session.dart';
import '../providers/language_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/user_provider.dart';
import 'blocked_screen.dart';
import 'register_screen.dart';

class QuizScreen extends StatefulWidget {
  final ClassLevel classLevel;
  final Subject subject;
  final Chapter chapter;
  final String chapterContent;
  final String userId;

  const QuizScreen({
    super.key,
    required this.classLevel,
    required this.subject,
    required this.chapter,
    required this.chapterContent,
    required this.userId,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int? _selectedOption;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadQuiz());
  }

  Future<void> _loadQuiz() async {
    final lang = context.read<LanguageProvider>().languageCode;
    await context.read<QuizProvider>().loadQuiz(
          userId: widget.userId,
          classId: widget.classLevel.id,
          subjectId: widget.subject.id,
          chapterId: widget.chapter.id,
          chapterContent: widget.chapterContent,
          languageCode: lang,
          chapterTitle: widget.chapter.title,
          subjectLabel: context.read<LanguageProvider>().l10n.t(widget.subject.labelKey),
        );
  }

  Future<void> _onAnswerSelected(int option) async {
    if (_selectedOption != null) return;
    setState(() => _selectedOption = option);
    final lang = context.read<LanguageProvider>().languageCode;
    await context.read<QuizProvider>().submitAnswer(option, lang);
  }

  void _nextQuestion() {
    setState(() => _selectedOption = null);
    context.read<QuizProvider>().dismissExplanation();
  }

  Future<void> _onQuizCompleted() async {
    final gate = await context.read<UserProvider>().onQuizCompleted();
    if (!mounted) return;

    switch (gate) {
      case RegistrationGate.blocked:
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const BlockedScreen()),
          (r) => false,
        );
      case RegistrationGate.invite1:
      case RegistrationGate.invite2:
        _showRegisterInvite(gate == RegistrationGate.invite2);
      case RegistrationGate.none:
        break;
    }
  }

  void _showRegisterInvite(bool isSecond) {
    final isFr = context.read<LanguageProvider>().languageCode == 'fr';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RegisterInviteSheet(
        isFr: isFr,
        isSecond: isSecond,
        onRegister: () {
          Navigator.pop(context);
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => _RegisterModal(isFr: isFr),
          );
        },
        onDismiss: () => Navigator.pop(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isFr = lang.languageCode == 'fr';
    final quiz = context.watch<QuizProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: widget.subject.color,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.chapter.title,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
          overflow: TextOverflow.ellipsis,
        ),
        bottom: quiz.state == QuizState.active || quiz.state == QuizState.submitting
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                  value: quiz.progress,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : null,
      ),
      body: _buildBody(quiz, isFr),
    );
  }

  Widget _buildBody(QuizProvider quiz, bool isFr) {
    switch (quiz.state) {
      case QuizState.loading:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Color(0xFF4A3AFF)),
              const SizedBox(height: 16),
              Text(
                isFr ? 'Génération du quizz par IA…' : 'Generating quiz with AI…',
                style: const TextStyle(color: Color(0xFF6B7280)),
              ),
            ],
          ),
        );

      case QuizState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Color(0xFFEF5350)),
                const SizedBox(height: 12),
                Text(quiz.errorMessage ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF6B7280))),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _loadQuiz,
                  child: Text(isFr ? 'Réessayer' : 'Retry'),
                ),
              ],
            ),
          ),
        );

      case QuizState.completed:
        return _buildResults(quiz, isFr);

      case QuizState.active:
      case QuizState.submitting:
        if (quiz.session == null) return const SizedBox.shrink();
        return _buildQuestion(quiz, isFr);

      case QuizState.idle:
        return const SizedBox.shrink();
    }
  }

  Widget _buildQuestion(QuizProvider quiz, bool isFr) {
    final session = quiz.session!;
    final answeredIndex = quiz.lastAnsweredIndex;
    final isAnswered = answeredIndex != null &&
        answeredIndex < session.questions.length &&
        session.answers.containsKey(answeredIndex);

    // Show the just-answered question while explanation is visible
    final displayIndex = quiz.showingExplanation
        ? answeredIndex!
        : session.currentIndex.clamp(0, session.questions.length - 1);

    final question = session.questions[displayIndex];
    final correctIndex = question.correctIndex;
    final chosen = session.answers[displayIndex];
    final explanation = session.explanations[displayIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question counter
          Text(
            '${displayIndex + 1} / ${session.questions.length}',
            style: const TextStyle(
                color: Color(0xFF9CA3AF), fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          // Question text
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2))
              ],
            ),
            child: Text(
              question.question,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w600, height: 1.5,
                  color: Color(0xFF1F2937)),
            ),
          ),
          const SizedBox(height: 20),
          // Options
          ...List.generate(question.options.length, (i) {
            Color? bg;
            Color? border;
            Widget? trailing;

            if (chosen != null) {
              if (i == correctIndex) {
                bg = const Color(0xFF22C55E).withValues(alpha: 0.12);
                border = const Color(0xFF22C55E);
                trailing = const Icon(Icons.check_circle, color: Color(0xFF22C55E));
              } else if (i == chosen && chosen != correctIndex) {
                bg = const Color(0xFFEF5350).withValues(alpha: 0.12);
                border = const Color(0xFFEF5350);
                trailing = const Icon(Icons.cancel, color: Color(0xFFEF5350));
              }
            } else if (_selectedOption == i) {
              bg = widget.subject.color.withValues(alpha: 0.1);
              border = widget.subject.color;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: bg ?? Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: isAnswered ? null : () => _onAnswerSelected(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: border ?? const Color(0xFFE5E7EB), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            color: (border ?? const Color(0xFFE5E7EB)).withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              String.fromCharCode(65 + i),
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: border ?? const Color(0xFF6B7280),
                                  fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(question.options[i],
                              style: const TextStyle(
                                  fontSize: 14, color: Color(0xFF1F2937), height: 1.4)),
                        ),
                        ?trailing,
                        if (quiz.state == QuizState.submitting && _selectedOption == i)
                          const SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          // Wrong answer explanation
          if (quiz.showingExplanation && explanation != null) ...[
            const SizedBox(height: 8),
            _ExplanationCard(
              explanation: explanation,
              correctAnswer: question.options[correctIndex],
              isFr: isFr,
              color: widget.subject.color,
              onNext: _nextQuestion,
            ),
          ] else if (isAnswered && !quiz.showingExplanation) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.subject.color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  session.currentIndex >= session.questions.length
                      ? (isFr ? 'Voir les résultats' : 'See results')
                      : (isFr ? 'Question suivante' : 'Next question'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResults(QuizProvider quiz, bool isFr) {
    final session = quiz.session!;
    final score = session.score;
    final total = session.questions.length;
    final pct = total == 0 ? 0 : (score * 100 ~/ total);
    final color = pct >= 70
        ? const Color(0xFF22C55E)
        : pct >= 40
            ? const Color(0xFFF59E0B)
            : const Color(0xFFEF5350);

    // Trigger gating check once
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onQuizCompleted();
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$score/15',
                      style: TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w900, color: color)),
                  Text('$pct%',
                      style: TextStyle(fontSize: 14, color: color, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _resultMessage(pct, isFr),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                color: Color(0xFF1F2937)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            isFr
                ? 'Tu as répondu correctement à $score question${score > 1 ? "s" : ""} sur $total.'
                : 'You answered $score out of $total questions correctly.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.subject.color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(isFr ? 'Retour au cours' : 'Back to course',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  String _resultMessage(int pct, bool isFr) {
    if (pct >= 80) return isFr ? 'Excellent ! 🎉' : 'Excellent! 🎉';
    if (pct >= 60) return isFr ? 'Bien joué ! 👏' : 'Well done! 👏';
    if (pct >= 40) return isFr ? 'Continue comme ça 💪' : 'Keep it up! 💪';
    return isFr ? 'Révise et réessaie 📖' : 'Review and retry 📖';
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _ExplanationCard extends StatelessWidget {
  final String explanation;
  final String correctAnswer;
  final bool isFr;
  final Color color;
  final VoidCallback onNext;

  const _ExplanationCard({
    required this.explanation,
    required this.correctAnswer,
    required this.isFr,
    required this.color,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEF5350).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFFEF5350).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Color(0xFFEF5350), size: 18),
              const SizedBox(width: 6),
              Text(
                isFr ? 'Bonne réponse : $correctAnswer'
                     : 'Correct answer: $correctAnswer',
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFEF5350),
                    fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(explanation,
              style: const TextStyle(
                  fontSize: 13, color: Color(0xFF374151), height: 1.6)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(isFr ? 'Question suivante' : 'Next question',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegisterInviteSheet extends StatelessWidget {
  final bool isFr;
  final bool isSecond;
  final VoidCallback onRegister;
  final VoidCallback onDismiss;

  const _RegisterInviteSheet({
    required this.isFr,
    required this.isSecond,
    required this.onRegister,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = isSecond ? 1 : 2;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),
          const Icon(Icons.workspace_premium, size: 48, color: Color(0xFF4A3AFF)),
          const SizedBox(height: 16),
          Text(
            isFr ? 'Tu progresses bien !' : 'You\'re making progress!',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                color: Color(0xFF1F2937)),
          ),
          const SizedBox(height: 10),
          Text(
            isFr
                ? 'Crée ton compte gratuit pour sauvegarder ta progression.\nIl te reste $remaining quizz${remaining > 1 ? "z" : ""} avant que l\'accès soit limité.'
                : 'Create your free account to save your progress.\n$remaining quiz${remaining > 1 ? "zes" : ""} left before access is limited.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A3AFF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(isFr ? 'Créer mon compte' : 'Create account',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onDismiss,
            child: Text(
              isFr ? 'Plus tard' : 'Later',
              style: const TextStyle(color: Color(0xFF9CA3AF)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegisterModal extends StatelessWidget {
  final bool isFr;
  const _RegisterModal({required this.isFr});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      maxChildSize: 0.95,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF5F6FA),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(2))),
            ),
            Expanded(
              child: RegisterScreen(
                onSuccess: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
