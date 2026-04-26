import 'package:flutter/material.dart';

class Subject {
  final String id;
  final String labelKey;
  final IconData icon;
  final Color color;
  final List<String> availableIn;
  final Map<String, int> coefficients; // series key ('a','c','d') → coefficient

  const Subject({
    required this.id,
    required this.labelKey,
    required this.icon,
    required this.color,
    required this.availableIn,
    this.coefficients = const {},
  });

  static const List<Subject> all = [
    Subject(
      id: 'math',
      labelKey: 'math',
      icon: Icons.calculate,
      color: Color(0xFF5C6BC0),
      availableIn: [
        '6eme', '5eme', '4eme', '3eme',
        '2nde_a', '2nde_c', '1ere_a', '1ere_c', '1ere_d', 'tle_a', 'tle_c', 'tle_d',
      ],
      coefficients: {'a': 2, 'c': 6, 'd': 4},
    ),
    Subject(
      id: 'french',
      labelKey: 'french',
      icon: Icons.menu_book,
      color: Color(0xFFEF5350),
      availableIn: [
        '6eme', '5eme', '4eme', '3eme',
        '2nde_a', '2nde_c', '1ere_a', '1ere_c', '1ere_d', 'tle_a', 'tle_c', 'tle_d',
      ],
      coefficients: {'a': 6, 'c': 2, 'd': 2},
    ),
    Subject(
      id: 'history',
      labelKey: 'history',
      icon: Icons.public,
      color: Color(0xFF66BB6A),
      availableIn: [
        '6eme', '5eme', '4eme', '3eme',
        '2nde_a', '2nde_c', '1ere_a', '1ere_c', '1ere_d', 'tle_a', 'tle_c', 'tle_d',
      ],
      coefficients: {'a': 2, 'c': 2, 'd': 2},
    ),
    Subject(
      id: 'english',
      labelKey: 'english',
      icon: Icons.language,
      color: Color(0xFFFF7043),
      availableIn: [
        '6eme', '5eme', '4eme', '3eme',
        '2nde_a', '2nde_c', '1ere_a', '1ere_c', '1ere_d', 'tle_a', 'tle_c', 'tle_d',
      ],
      coefficients: {'a': 3, 'c': 2, 'd': 2},
    ),
    Subject(
      id: 'sciences',
      labelKey: 'sciences',
      icon: Icons.science,
      color: Color(0xFF26C6DA),
      availableIn: ['6eme', '5eme'],
    ),
    Subject(
      id: 'svt',
      labelKey: 'svt',
      icon: Icons.eco,
      color: Color(0xFF26A69A),
      availableIn: ['4eme', '3eme', '2nde_c', '1ere_c', '1ere_d', 'tle_c', 'tle_d'],
      coefficients: {'c': 2, 'd': 5},
    ),
    Subject(
      id: 'physics',
      labelKey: 'physics',
      icon: Icons.bolt,
      color: Color(0xFFAB47BC),
      availableIn: ['4eme', '3eme', '2nde_c', '1ere_c', '1ere_d', 'tle_c', 'tle_d'],
      coefficients: {'c': 5, 'd': 2},
    ),
    Subject(
      id: 'chemistry',
      labelKey: 'chemistry',
      icon: Icons.biotech,
      color: Color(0xFF7E57C2),
      availableIn: ['2nde_c', '1ere_c', '1ere_d', 'tle_c', 'tle_d'],
      coefficients: {'c': 2, 'd': 2},
    ),
    Subject(
      id: 'computer',
      labelKey: 'computer',
      icon: Icons.computer,
      color: Color(0xFF42A5F5),
      availableIn: [
        '2nde_a', '2nde_c', '1ere_a', '1ere_c', '1ere_d', 'tle_a', 'tle_c', 'tle_d',
      ],
    ),
    Subject(
      id: 'philosophy',
      labelKey: 'philosophy',
      icon: Icons.psychology,
      color: Color(0xFFEC407A),
      availableIn: ['tle_a', 'tle_c', 'tle_d'],
      coefficients: {'a': 4, 'c': 2, 'd': 2},
    ),
    Subject(
      id: 'spanish',
      labelKey: 'spanish',
      icon: Icons.translate,
      color: Color(0xFFFFCA28),
      availableIn: [
        '4eme', '3eme',
        '2nde_a', '2nde_c', '1ere_a', '1ere_c', '1ere_d', 'tle_a', 'tle_c', 'tle_d',
      ],
      coefficients: {'a': 3, 'c': 2, 'd': 2},
    ),
    Subject(
      id: 'german',
      labelKey: 'german',
      icon: Icons.g_translate,
      color: Color(0xFFFF8A65),
      availableIn: [
        '4eme', '3eme',
        '2nde_a', '2nde_c', '1ere_a', '1ere_c', '1ere_d', 'tle_a', 'tle_c', 'tle_d',
      ],
      coefficients: {'a': 3, 'c': 2, 'd': 2},
    ),
  ];

  static List<Subject> forClass(String classId) =>
      all.where((s) => s.availableIn.contains(classId)).toList();
}
