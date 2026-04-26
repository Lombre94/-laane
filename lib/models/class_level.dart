enum SchoolCycle { premierCycle, deuxiemeCycle }
enum Series { none, a, c, d }

class ClassLevel {
  final String id;
  final String labelKey;
  final SchoolCycle cycle;
  final Series series;
  final int order;

  const ClassLevel({
    required this.id,
    required this.labelKey,
    required this.cycle,
    this.series = Series.none,
    required this.order,
  });

  String? get seriesLabel {
    switch (series) {
      case Series.a:
        return 'A';
      case Series.c:
        return 'C';
      case Series.d:
        return 'D';
      case Series.none:
        return null;
    }
  }

  static const List<ClassLevel> all = [
    // 1er Cycle
    ClassLevel(id: '6eme', labelKey: 'class_6', cycle: SchoolCycle.premierCycle, order: 1),
    ClassLevel(id: '5eme', labelKey: 'class_5', cycle: SchoolCycle.premierCycle, order: 2),
    ClassLevel(id: '4eme', labelKey: 'class_4', cycle: SchoolCycle.premierCycle, order: 3),
    ClassLevel(id: '3eme', labelKey: 'class_3', cycle: SchoolCycle.premierCycle, order: 4),
    // 2ème Cycle — Seconde
    ClassLevel(id: '2nde_a', labelKey: 'class_2nde_a', cycle: SchoolCycle.deuxiemeCycle, series: Series.a, order: 5),
    ClassLevel(id: '2nde_c', labelKey: 'class_2nde_c', cycle: SchoolCycle.deuxiemeCycle, series: Series.c, order: 6),
    // 2ème Cycle — Première
    ClassLevel(id: '1ere_a', labelKey: 'class_1ere_a', cycle: SchoolCycle.deuxiemeCycle, series: Series.a, order: 7),
    ClassLevel(id: '1ere_c', labelKey: 'class_1ere_c', cycle: SchoolCycle.deuxiemeCycle, series: Series.c, order: 8),
    ClassLevel(id: '1ere_d', labelKey: 'class_1ere_d', cycle: SchoolCycle.deuxiemeCycle, series: Series.d, order: 9),
    // 2ème Cycle — Terminale
    ClassLevel(id: 'tle_a', labelKey: 'class_tle_a', cycle: SchoolCycle.deuxiemeCycle, series: Series.a, order: 10),
    ClassLevel(id: 'tle_c', labelKey: 'class_tle_c', cycle: SchoolCycle.deuxiemeCycle, series: Series.c, order: 11),
    ClassLevel(id: 'tle_d', labelKey: 'class_tle_d', cycle: SchoolCycle.deuxiemeCycle, series: Series.d, order: 12),
  ];

  static List<ClassLevel> get premierCycle =>
      all.where((c) => c.cycle == SchoolCycle.premierCycle).toList();

  static List<ClassLevel> get deuxiemeCycle =>
      all.where((c) => c.cycle == SchoolCycle.deuxiemeCycle).toList();
}
