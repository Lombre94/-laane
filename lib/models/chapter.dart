class Chapter {
  final String id;
  final String title;
  final String? subtitle;
  final int order;
  final bool isAvailable;

  const Chapter({
    required this.id,
    required this.title,
    this.subtitle,
    required this.order,
    this.isAvailable = true,
  });

  static Map<String, List<Chapter>> sampleData = {
    '6eme_math': [
      Chapter(id: '1', title: 'Nombres entiers et décimaux', order: 1),
      Chapter(id: '2', title: 'Les fractions', order: 2),
      Chapter(id: '3', title: 'Géométrie plane', order: 3),
      Chapter(id: '4', title: 'Proportionnalité', order: 4),
      Chapter(id: '5', title: 'Statistiques', order: 5, isAvailable: false),
    ],
    '6eme_french': [
      Chapter(id: '1', title: 'La narration', order: 1),
      Chapter(id: '2', title: 'Le conte merveilleux', order: 2),
      Chapter(id: '3', title: 'La grammaire de la phrase', order: 3),
      Chapter(id: '4', title: 'La poésie', order: 4, isAvailable: false),
    ],
    '3eme_math': [
      Chapter(id: '1', title: 'Calcul littéral', order: 1),
      Chapter(id: '2', title: 'Fonctions linéaires et affines', order: 2),
      Chapter(id: '3', title: 'Théorème de Pythagore', order: 3),
      Chapter(id: '4', title: 'Théorème de Thalès', order: 4),
      Chapter(id: '5', title: 'Statistiques et probabilités', order: 5, isAvailable: false),
    ],
    'tle_math': [
      Chapter(id: '1', title: 'Suites numériques', order: 1),
      Chapter(id: '2', title: 'Dérivation', order: 2),
      Chapter(id: '3', title: 'Intégration', order: 3),
      Chapter(id: '4', title: 'Logarithme et exponentielle', order: 4, isAvailable: false),
    ],
    'tle_philosophy': [
      Chapter(id: '1', title: 'La conscience', order: 1),
      Chapter(id: '2', title: 'L\'inconscient', order: 2),
      Chapter(id: '3', title: 'La liberté', order: 3),
      Chapter(id: '4', title: 'La vérité', order: 4, isAvailable: false),
    ],
  };

  static List<Chapter> forClassSubject(String classId, String subjectId) {
    final key = '${classId}_$subjectId';
    return sampleData[key] ?? _defaultChapters();
  }

  static List<Chapter> _defaultChapters() => [
        const Chapter(id: '1', title: 'Introduction', order: 1),
        const Chapter(id: '2', title: 'Chapitre 1', order: 2),
        const Chapter(id: '3', title: 'Chapitre 2', order: 3, isAvailable: false),
        const Chapter(id: '4', title: 'Chapitre 3', order: 4, isAvailable: false),
      ];
}
