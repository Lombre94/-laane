import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chapter.dart';
import '../models/class_level.dart';
import '../models/subject.dart';
import '../providers/language_provider.dart';
import '../providers/user_provider.dart';
import '../config/constants.dart';
import '../services/quiz_service.dart';
import 'quiz_screen.dart';

class CourseScreen extends StatefulWidget {
  final ClassLevel classLevel;
  final Subject subject;
  final Chapter chapter;

  const CourseScreen({
    super.key,
    required this.classLevel,
    required this.subject,
    required this.chapter,
  });

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  final _quizService = QuizService();
  late Future<String?> _contentFuture;

  @override
  void initState() {
    super.initState();
    _contentFuture = _quizService.getChapterContent(
      widget.classLevel.id,
      widget.subject.id,
      widget.chapter.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l10n = lang.l10n;
    final isFr = lang.languageCode == 'fr';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: FutureBuilder<String?>(
        future: _contentFuture,
        builder: (context, snapshot) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: widget.subject.color,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    widget.chapter.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
                          size: 64,
                          color: Colors.white.withValues(alpha: 0.15)),
                    ),
                  ),
                ),
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError || snapshot.data == null)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_outlined,
                            size: 48, color: Color(0xFF9CA3AF)),
                        const SizedBox(height: 12),
                        Text(
                          isFr
                              ? 'Contenu non disponible'
                              : 'Content unavailable',
                          style: const TextStyle(color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  sliver: SliverToBoxAdapter(
                    child: _ContentDisplay(content: snapshot.data!),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                  sliver: SliverToBoxAdapter(
                    child: _QuizButton(
                      classLevel: widget.classLevel,
                      subject: widget.subject,
                      chapter: widget.chapter,
                      content: snapshot.data!,
                      isFr: isFr,
                      l10n: l10n,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ContentDisplay extends StatelessWidget {
  final String content;
  const _ContentDisplay({required this.content});

  @override
  Widget build(BuildContext context) {
    // Split content by lines and render with basic formatting
    final lines = content.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        if (line.startsWith('# ')) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 8),
            child: Text(line.substring(2),
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937))),
          );
        }
        if (line.startsWith('## ')) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 16),
            child: Text(line.substring(3),
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF374151))),
          );
        }
        if (line.startsWith('- ') || line.startsWith('• ')) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ',
                    style: TextStyle(
                        fontSize: 15, color: Color(0xFF4A3AFF))),
                Expanded(
                  child: Text(line.substring(2),
                      style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF374151),
                          height: 1.5)),
                ),
              ],
            ),
          );
        }
        if (line.trim().isEmpty) return const SizedBox(height: 8);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(line,
              style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF374151),
                  height: 1.6)),
        );
      }).toList(),
    );
  }
}

class _QuizButton extends StatelessWidget {
  final ClassLevel classLevel;
  final Subject subject;
  final Chapter chapter;
  final String content;
  final bool isFr;
  final dynamic l10n;

  const _QuizButton({
    required this.classLevel,
    required this.subject,
    required this.chapter,
    required this.content,
    required this.isFr,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [subject.color, subject.color.withValues(alpha: 0.7)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: subject.color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            final userId = context.read<UserProvider>().userId;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuizScreen(
                  classLevel: classLevel,
                  subject: subject,
                  chapter: chapter,
                  chapterContent: content,
                  userId: userId,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.quiz_outlined,
                      color: Colors.white, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isFr ? 'Faire le quizz' : 'Take the quiz',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        isFr
                            ? '${AppConfig.maxQuizQuestions} questions • Généré par IA'
                            : '${AppConfig.maxQuizQuestions} questions • AI generated',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios,
                    color: Colors.white70, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

