import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../config/constants.dart';
import '../models/quiz_question.dart';

class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: AppConfig.geminiModel,
      apiKey: AppConfig.geminiApiKey,
      generationConfig: GenerationConfig(temperature: 0.7),
    );
  }

  Future<List<QuizQuestion>> generateQuizQuestions(
      String content, String languageCode, int count) async {
    final lang = languageCode == 'fr' ? 'français' : 'English';
    final prompt = '''
Tu es un assistant pédagogique expert. Génère exactement $count questions à choix multiples (QCM) basées sur le contenu suivant.
Langue des questions et réponses : $lang.

Réponds UNIQUEMENT avec un tableau JSON valide, sans aucun texte ni balise markdown autour.
Chaque élément du tableau doit respecter exactement ce format :
{
  "id": "q1",
  "question": "La question ici ?",
  "options": ["Option A", "Option B", "Option C", "Option D"],
  "correctIndex": 0,
  "explanation": "Explication courte et pédagogique de la bonne réponse."
}

Règles :
- 4 options exactement par question
- correctIndex est l'index (0-3) de la bonne réponse
- Les questions doivent couvrir les points clés du contenu
- Niveau adapté au contenu scolaire fourni

Contenu :
$content
''';

    try {
      final response =
          await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      return _parseQuestions(text);
    } catch (e) {
      throw Exception('Erreur Gemini lors de la génération du quizz : $e');
    }
  }

  Future<String> generateWrongAnswerExplanation({
    required String question,
    required String correctAnswer,
    required String wrongAnswer,
    required String languageCode,
  }) async {
    final lang = languageCode == 'fr' ? 'français' : 'English';
    final prompt = '''
Un élève a répondu "$wrongAnswer" à la question suivante :
"$question"

La bonne réponse est : "$correctAnswer"

Explique en 2-3 phrases courtes et pédagogiques :
1. Pourquoi la bonne réponse est correcte
2. Pourquoi la réponse choisie est incorrecte

Réponds en $lang, avec un ton encourageant pour un élève.
''';

    try {
      final response =
          await _model.generateContent([Content.text(prompt)]);
      return response.text?.trim() ?? 'Explication non disponible.';
    } catch (e) {
      return 'Impossible de charger l\'explication pour le moment.';
    }
  }

  List<QuizQuestion> _parseQuestions(String raw) {
    // Strip markdown code fences if present
    var text = raw.trim();
    if (text.startsWith('```')) {
      text = text.replaceAll(RegExp(r'```[a-z]*\n?'), '').trim();
    }

    // Find JSON array boundaries
    final start = text.indexOf('[');
    final end = text.lastIndexOf(']');
    if (start == -1 || end == -1) {
      throw Exception('Réponse Gemini invalide : pas de tableau JSON trouvé.');
    }
    text = text.substring(start, end + 1);

    final List<dynamic> list = jsonDecode(text) as List<dynamic>;
    return list.asMap().entries.map((entry) {
      final map = Map<String, dynamic>.from(entry.value as Map);
      // Ensure id is set
      map['id'] = map['id'] ?? 'q${entry.key + 1}';
      return QuizQuestion.fromMap(map);
    }).toList();
  }
}
