import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/class_level.dart';
import '../providers/language_provider.dart';
import 'subjects_screen.dart';

class ClassSelectionScreen extends StatelessWidget {
  const ClassSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l10n = lang.l10n;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: const Color(0xFF4A3AFF),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                l10n.t('select_class'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF4A3AFF), Color(0xFF7B6FFF)],
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.school, size: 64, color: Colors.white24),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton(
                  onPressed: lang.toggle,
                  child: Text(
                    lang.languageCode == 'fr' ? 'EN' : 'FR',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _CycleSection(
                  title: l10n.t('premier_cycle'),
                  icon: Icons.apartment,
                  color: const Color(0xFF5C6BC0),
                  levels: ClassLevel.premierCycle,
                  l10n: l10n,
                ),
                const SizedBox(height: 24),
                _CycleSection(
                  title: l10n.t('deuxieme_cycle'),
                  icon: Icons.account_balance,
                  color: const Color(0xFF26A69A),
                  levels: ClassLevel.deuxiemeCycle,
                  l10n: l10n,
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _CycleSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<ClassLevel> levels;
  final dynamic l10n;

  const _CycleSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.levels,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.6,
          ),
          itemCount: levels.length,
          itemBuilder: (context, index) {
            final level = levels[index];
            return _ClassCard(
              level: level,
              color: color,
              label: l10n.t(level.labelKey),
            );
          },
        ),
      ],
    );
  }
}

class _ClassCard extends StatelessWidget {
  final ClassLevel level;
  final Color color;
  final String label;

  const _ClassCard({
    required this.level,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      shadowColor: color.withValues(alpha: 0.2),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SubjectsScreen(classLevel: level),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: level.seriesLabel != null
                      ? Text(
                          level.seriesLabel!,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        )
                      : Text(
                          '${level.order}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              Icon(Icons.chevron_right,
                  color: color.withValues(alpha: 0.6), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
