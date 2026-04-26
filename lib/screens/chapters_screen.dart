import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chapter.dart';
import '../models/class_level.dart';
import '../models/subject.dart';
import '../providers/language_provider.dart';
import '../providers/user_provider.dart';
import '../services/quiz_service.dart';
import 'course_screen.dart';

class ChaptersScreen extends StatefulWidget {
  final ClassLevel classLevel;
  final Subject subject;

  const ChaptersScreen({
    super.key,
    required this.classLevel,
    required this.subject,
  });

  @override
  State<ChaptersScreen> createState() => _ChaptersScreenState();
}

class _ChaptersScreenState extends State<ChaptersScreen> {
  final _quizService = QuizService();
  late Future<Map<String, bool>> _availabilityFuture;
  late Future<Map<String, int>> _scoresFuture;
  bool _scoresInitialized = false;

  @override
  void initState() {
    super.initState();
    _availabilityFuture = _quizService.getContentAvailability(
      widget.classLevel.id,
      widget.subject.id,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_scoresInitialized) {
      _scoresInitialized = true;
      final userId = context.read<UserProvider>().userId;
      _scoresFuture = _quizService.getChapterScores(
        userId,
        widget.classLevel.id,
        widget.subject.id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l10n = lang.l10n;
    final isFr = lang.languageCode == 'fr';
    final chapters = Chapter.forClassSubject(
        widget.classLevel.id, widget.subject.id);
    final subjectLabel = l10n.t(widget.subject.labelKey);
    final classLabel = l10n.t(widget.classLevel.labelKey);

    // Coefficient for current series
    final seriesKey = widget.classLevel.series == Series.none
        ? null
        : widget.classLevel.series.name;
    final coeff = seriesKey != null
        ? widget.subject.coefficients[seriesKey]
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 150,
            pinned: true,
            backgroundColor: widget.subject.color,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(subjectLabel,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                  Text(classLabel,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
                ],
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.subject.color,
                      widget.subject.color.withValues(alpha: 0.7)
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(widget.subject.icon,
                      size: 72,
                      color: Colors.white.withValues(alpha: 0.15)),
                ),
              ),
            ),
          ),
          // Score total banner
          FutureBuilder<Map<String, int>>(
            future: _scoresFuture,
            builder: (context, scoresSnap) {
              final scores = scoresSnap.data ?? {};
              if (scores.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

              final totalScore = scores.values.fold(0, (a, b) => a + b);
              final completed = scores.length;
              final maxScore = completed * 15;

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: widget.subject.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: widget.subject.color.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.emoji_events,
                            color: widget.subject.color, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isFr
                                    ? '${l10n.t('total_score')} : $totalScore / $maxScore'
                                    : '${l10n.t('total_score')}: $totalScore / $maxScore',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: widget.subject.color,
                                ),
                              ),
                              Text(
                                isFr
                                    ? '$completed chapitre${completed > 1 ? "s" : ""} terminé${completed > 1 ? "s" : ""}'
                                    : '$completed chapter${completed > 1 ? "s" : ""} completed',
                                style: const TextStyle(
                                    fontSize: 11, color: Color(0xFF6B7280)),
                              ),
                            ],
                          ),
                        ),
                        if (coeff != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: widget.subject.color,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${l10n.t('coefficient')} $coeff',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text(l10n.t('chapters'),
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280))),
            ),
          ),
          FutureBuilder<Map<String, bool>>(
            future: _availabilityFuture,
            builder: (context, availSnap) {
              final availability = availSnap.data ?? {};

              return FutureBuilder<Map<String, int>>(
                future: _scoresFuture,
                builder: (context, scoresSnap) {
                  final scores = scoresSnap.data ?? {};

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final chapter = chapters[index];
                          final hasContent = availability[chapter.id] ?? false;
                          final score = scores[chapter.id];
                          return _ChapterTile(
                            chapter: chapter,
                            color: widget.subject.color,
                            hasContent: hasContent,
                            isLoadingAvailability:
                                availSnap.connectionState ==
                                    ConnectionState.waiting,
                            isFr: isFr,
                            score: score,
                            onTap: hasContent
                                ? () => _openCourse(context, chapter)
                                : null,
                            l10n: l10n,
                          );
                        },
                        childCount: chapters.length,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  void _openCourse(BuildContext context, Chapter chapter) {
    context.read<UserProvider>().setClass(widget.classLevel.id);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseScreen(
          classLevel: widget.classLevel,
          subject: widget.subject,
          chapter: chapter,
        ),
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  final Chapter chapter;
  final Color color;
  final bool hasContent;
  final bool isLoadingAvailability;
  final bool isFr;
  final int? score;
  final VoidCallback? onTap;
  final dynamic l10n;

  const _ChapterTile({
    required this.chapter,
    required this.color,
    required this.hasContent,
    required this.isLoadingAvailability,
    required this.isFr,
    required this.score,
    required this.onTap,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final isLocked = !hasContent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: isLocked ? 0 : 2,
        shadowColor: color.withValues(alpha: 0.15),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isLocked
              ? () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.t('coming_soon')),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  )
              : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isLocked
                        ? Colors.grey.withValues(alpha: 0.1)
                        : color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: isLoadingAvailability
                      ? const Center(
                          child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2)))
                      : Center(
                          child: isLocked
                              ? const Icon(Icons.lock_outline,
                                  size: 18, color: Color(0xFF9CA3AF))
                              : Text('${chapter.order}',
                                  style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15)),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isLocked
                              ? const Color(0xFF9CA3AF)
                              : const Color(0xFF1F2937),
                        ),
                      ),
                      if (score != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          '$score / 15',
                          style: TextStyle(
                            fontSize: 12,
                            color: _scoreColor(score!),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!isLocked)
                  score != null
                      ? _ScoreBadge(score: score!, color: color)
                      : Icon(Icons.play_circle_outline, color: color, size: 24)
                else
                  Text(
                    l10n.t('coming_soon'),
                    style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _scoreColor(int s) {
    final pct = s * 100 ~/ 15;
    if (pct >= 70) return const Color(0xFF22C55E);
    if (pct >= 40) return const Color(0xFFF59E0B);
    return const Color(0xFFEF5350);
  }
}

class _ScoreBadge extends StatelessWidget {
  final int score;
  final Color color;

  const _ScoreBadge({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = score * 100 ~/ 15;
    final badgeColor = pct >= 70
        ? const Color(0xFF22C55E)
        : pct >= 40
            ? const Color(0xFFF59E0B)
            : const Color(0xFFEF5350);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
      ),
      child: Text(
        '$score/15',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: badgeColor,
        ),
      ),
    );
  }
}
