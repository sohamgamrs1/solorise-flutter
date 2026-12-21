import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/ai_plan.dart';

/// The door to the models. Keys arrive at build time:
///
///   flutter build apk --dart-define=GEMINI_API_KEY=... [--dart-define=GROQ_API_KEY=...]
///
/// With no key the app falls back to its own rules and nothing breaks.
class Ai {
  static const _geminiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _groqKey = String.fromEnvironment('GROQ_API_KEY');

  static bool get enabled => _geminiKey.isNotEmpty || _groqKey.isNotEmpty;

  static const _model = 'gemini-2.5-flash';
  static const _groqModel = 'llama-3.3-70b-versatile';

  /// Asks for JSON back and reads it. Gemini first, Groq for text only.
  static Future<Map<String, dynamic>?> _ask(
    String prompt, {
    List<int>? image,
    String? mime,
  }) async {
    if (_geminiKey.isNotEmpty) {
      try {
        final parts = <Map<String, dynamic>>[
          {'text': prompt},
          if (image != null && mime != null)
            {
              'inline_data': {'mime_type': mime, 'data': base64Encode(image)},
            },
        ];
        final response = await http
            .post(
              Uri.parse(
                'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_geminiKey',
              ),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {'parts': parts},
                ],
                'generationConfig': {'temperature': 0.6, 'maxOutputTokens': 900},
              }),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          final candidates = body['candidates'] as List<dynamic>? ?? const [];
          if (candidates.isNotEmpty) {
            final content = (candidates.first as Map)['content'] as Map?;
            final partsBack = content?['parts'] as List<dynamic>? ?? const [];
            if (partsBack.isNotEmpty) {
              final text = (partsBack.first as Map)['text']?.toString() ?? '';
              final map = _json(text);
              if (map != null) return map;
            }
          }
        }
      } catch (_) {
        // quota, network or shape: the fallback below takes over
      }
    }

    // Groq is text only, so a picture never goes here
    if (_groqKey.isNotEmpty && image == null) {
      try {
        final response = await http
            .post(
              Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $_groqKey',
              },
              body: jsonEncode({
                'model': _groqModel,
                'temperature': 0.6,
                'messages': [
                  {'role': 'user', 'content': prompt},
                ],
              }),
            )
            .timeout(const Duration(seconds: 30));
        if (response.statusCode == 200) {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          final choices = body['choices'] as List<dynamic>? ?? const [];
          if (choices.isNotEmpty) {
            final message = (choices.first as Map)['message'] as Map?;
            return _json(message?['content']?.toString() ?? '');
          }
        }
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  /// Finds the first {...} in a reply, even when it is wrapped in prose.
  static Map<String, dynamic>? _json(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start == -1 || end <= start) return null;
    try {
      return jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// The coach: a headline, a line and up to three moves.
  static Future<({String? headline, String? line, List<({String title, String why})>? moves})>
      coach(Map<String, dynamic> context) async {
    final prompt = '''
You are the coach inside Solorise, a habit and training app.
The person's record: ${jsonEncode(context)}.
Answer in plain, warm English. No emoji, no markdown.
Reply with JSON only: {"headline":"...","line":"...","moves":[{"title":"...","why":"..."}]}
Give at most three moves.''';

    final reply = await _ask(prompt);
    if (reply == null) return (headline: null, line: null, moves: null);

    final moves = <({String title, String why})>[];
    final raw = reply['moves'];
    if (raw is List) {
      for (final item in raw.take(3)) {
        if (item is Map) {
          moves.add((
            title: item['title']?.toString() ?? '',
            why: item['why']?.toString() ?? '',
          ));
        }
      }
    }
    return (
      headline: reply['headline']?.toString(),
      line: reply['line']?.toString(),
      moves: moves.isEmpty ? null : moves,
    );
  }

  /// The picture and the dishes on it.
  static Future<List<({String name, int kcal, double protein, double carbs, double fat})>?>
      scan(File image) async {
    final bytes = await image.readAsBytes();
    final prompt = '''
Look at this photo of food. Name each dish you can see and estimate one serving.
Reply with JSON only: {"items":[{"name":"...","kcal":0,"protein":0,"carbs":0,"fat":0}]}
Numbers are for one serving. At most five items.''';

    final reply = await _ask(prompt, image: bytes, mime: 'image/jpeg');
    if (reply == null) return null;

    final items = <({String name, int kcal, double protein, double carbs, double fat})>[];
    final raw = reply['items'];
    if (raw is List) {
      for (final item in raw.take(5)) {
        if (item is Map) {
          items.add((
            name: item['name']?.toString() ?? '',
            kcal: (item['kcal'] as num?)?.toInt() ?? 0,
            protein: (item['protein'] as num?)?.toDouble() ?? 0,
            carbs: (item['carbs'] as num?)?.toDouble() ?? 0,
            fat: (item['fat'] as num?)?.toDouble() ?? 0,
          ));
        }
      }
    }
    return items;
  }

  /// A session built from the answers on the plan page.
  static Future<List<AiMove>?> suggestPlan(Map<String, dynamic> context) async {
    final prompt = '''
You build bodyweight sessions for Solorise.
The person's answers: ${jsonEncode(context)}.
Reply with JSON only: {"moves":[{"name":"Regular push-ups","sets":3,"reps":"10","seconds":40,"rest":30}]}
Three to five moves. No equipment beyond a floor and a wall. Keep sets between 2 and 4.''';

    final reply = await _ask(prompt);
    if (reply == null) return null;

    final moves = <AiMove>[];
    final raw = reply['moves'];
    if (raw is List) {
      for (final item in raw.take(5)) {
        if (item is Map) {
          final name = item['name']?.toString() ?? '';
          if (name.isEmpty) continue;
          moves.add(AiMove(
            name: name,
            sets: (item['sets'] as num?)?.toInt() ?? 3,
            reps: item['reps']?.toString() ?? '10',
            seconds: (item['seconds'] as num?)?.toInt() ?? 40,
            rest: (item['rest'] as num?)?.toInt() ?? 30,
          ));
        }
      }
    }
    return moves.isEmpty ? null : moves;
  }
}
