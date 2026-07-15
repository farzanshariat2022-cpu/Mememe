// lib/services/ai_briefing_service.dart
//
// Calls the free-tier Google Gemini API directly from the client to
// generate a personalized "Daily Mission Briefing" / "Insight of the Day".
//
// SETUP:
// 1. Get a free API key at https://aistudio.google.com/apikey
// 2. Do NOT hardcode it here. Instead, either:
//      a) pass it in at runtime via --dart-define=GEMINI_API_KEY=xxxx, or
//      b) (recommended for production) proxy this call through a Cloud
//         Function (see functions/index.js -> generateBriefing) so the
//         key never ships inside the APK.
//
// This class is written to work with option (a) for quick local testing,
// but the app defaults to calling the Cloud Function, which is safer.

import 'dart:convert';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:http/http.dart' as http;

class AiBriefingService {
  static const String _geminiKeyFromEnv =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  /// Preferred path: call the Cloud Function proxy (keeps the API key
  /// server-side). Falls back to a direct client-side call only if a
  /// build-time key was supplied and the function call fails.
  Future<String> generateDailyBriefing({
    required String personaName,
    required String enemyName,
    required String strategy,
    required int level,
    required String levelTitle,
  }) async {
    try {
      final callable = _functions.httpsCallable('generateBriefing');
      final result = await callable.call(<String, dynamic>{
        'personaName': personaName,
        'enemyName': enemyName,
        'strategy': strategy,
        'level': level,
        'levelTitle': levelTitle,
      });
      final text = result.data?['briefing'] as String?;
      if (text != null && text.trim().isNotEmpty) return text;
    } catch (_) {
      // fall through to direct-call fallback or static fallback below
    }

    if (_geminiKeyFromEnv.isNotEmpty) {
      try {
        return await _callGeminiDirectly(
          personaName: personaName,
          enemyName: enemyName,
          strategy: strategy,
          level: level,
          levelTitle: levelTitle,
        );
      } catch (_) {
        // fall through to static fallback
      }
    }

    return _staticFallbackBriefing(personaName, enemyName, strategy);
  }

  Future<String> _callGeminiDirectly({
    required String personaName,
    required String enemyName,
    required String strategy,
    required int level,
    required String levelTitle,
  }) async {
    final prompt = _buildPrompt(
      personaName: personaName,
      enemyName: enemyName,
      strategy: strategy,
      level: level,
      levelTitle: levelTitle,
    );

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_geminiKeyFromEnv',
    );

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {'maxOutputTokens': 200, 'temperature': 0.9},
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini API error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final text = data['candidates']?[0]?['content']?['parts']?[0]?['text']
        as String?;
    return text?.trim() ?? _staticFallbackBriefing(personaName, enemyName, strategy);
  }

  String _buildPrompt({
    required String personaName,
    required String enemyName,
    required String strategy,
    required int level,
    required String levelTitle,
  }) {
    return '''
You are the tactical AI inside a gamified self-improvement app called "The Architect", built for a 22-year-old strategic thinker named Farzan (ENTP, high IQ, working toward becoming a disciplined "Mentalist" and unbeatable strategist). He balances a playful "Cheerful Artist" side and an analytical "Silent Philosopher" side.

Today's assigned persona/mindset: $personaName
Today's declared enemy: $enemyName
Strategy against the enemy: $strategy
Current level: $level ($levelTitle)

Write a short, punchy "Daily Mission Briefing" (max 80 words) in a confident, tactical, slightly dramatic tone — like a mission briefing from a spy handler crossed with a wise mentor. Include:
1. One line embodying today's persona.
2. A concrete tactical instruction for defeating today's enemy.
3. One closing line of momentum/motivation.

No markdown, no headers, just flowing text.
''';
  }

  String _staticFallbackBriefing(
      String personaName, String enemyName, String strategy) {
    return 'Channel $personaName today. Your target is $enemyName — $strategy '
        'Move with precision, not urgency. Every rep today builds the version '
        'of you that doesn\'t need motivation, only discipline.';
  }
}
