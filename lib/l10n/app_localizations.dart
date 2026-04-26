import 'package:flutter/widgets.dart';

class AppLocalizations {
  final String languageCode;
  const AppLocalizations(this.languageCode);

  static const _fr = {
    'app_title': 'Laane',
    'select_class': 'Choisir ta classe',
    'premier_cycle': '1er Cycle',
    'deuxieme_cycle': '2ème Cycle',
    'subjects': 'Matières',
    'chapters': 'Chapitres',
    'back': 'Retour',
    // 1er Cycle
    'class_6': '6ème',
    'class_5': '5ème',
    'class_4': '4ème',
    'class_3': '3ème',
    // 2ème Cycle — Seconde
    'class_2nde_a': '2nde A',
    'class_2nde_c': '2nde C',
    // 2ème Cycle — Première
    'class_1ere_a': '1ère A',
    'class_1ere_c': '1ère C',
    'class_1ere_d': '1ère D',
    // 2ème Cycle — Terminale
    'class_tle_a': 'Terminale A',
    'class_tle_c': 'Terminale C',
    'class_tle_d': 'Terminale D',
    // Matières
    'math': 'Mathématiques',
    'french': 'Français',
    'history': 'Histoire-Géographie',
    'english': 'Anglais',
    'sciences': 'Sciences',
    'svt': 'SVT',
    'physics': 'Physique',
    'chemistry': 'Chimie',
    'philosophy': 'Philosophie',
    'computer': 'Informatique',
    'spanish': 'Espagnol',
    'german': 'Allemand',
    // UI
    'no_chapters': 'Aucun chapitre disponible',
    'coming_soon': 'Bientôt disponible',
    'language': 'Langue',
    // Score
    'total_score': 'Score total',
    'coefficient': 'Coeff.',
    'not_attempted': 'Non commencé',
  };

  static const _en = {
    'app_title': 'Laane',
    'select_class': 'Choose your class',
    'premier_cycle': '1st Cycle',
    'deuxieme_cycle': '2nd Cycle',
    'subjects': 'Subjects',
    'chapters': 'Chapters',
    'back': 'Back',
    // 1st Cycle
    'class_6': 'Grade 6',
    'class_5': 'Grade 7',
    'class_4': 'Grade 8',
    'class_3': 'Grade 9',
    // 2nd Cycle — Seconde
    'class_2nde_a': '10th A',
    'class_2nde_c': '10th C',
    // 2nd Cycle — Première
    'class_1ere_a': '11th A',
    'class_1ere_c': '11th C',
    'class_1ere_d': '11th D',
    // 2nd Cycle — Terminale
    'class_tle_a': '12th A',
    'class_tle_c': '12th C',
    'class_tle_d': '12th D',
    // Subjects
    'math': 'Mathematics',
    'french': 'French',
    'history': 'History-Geography',
    'english': 'English',
    'sciences': 'Sciences',
    'svt': 'Biology',
    'physics': 'Physics',
    'chemistry': 'Chemistry',
    'philosophy': 'Philosophy',
    'computer': 'Computer Science',
    'spanish': 'Spanish',
    'german': 'German',
    // UI
    'no_chapters': 'No chapters available',
    'coming_soon': 'Coming soon',
    'language': 'Language',
    // Score
    'total_score': 'Total score',
    'coefficient': 'Coeff.',
    'not_attempted': 'Not started',
  };

  String t(String key) {
    final map = languageCode == 'fr' ? _fr : _en;
    return map[key] ?? key;
  }

  static AppLocalizations of(BuildContext context) => AppLocalizations('fr');
}
