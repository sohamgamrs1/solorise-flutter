import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// The door to the models. The endpoint is set at build time:
///
///   flutter build apk --dart-define=AI_ENDPOINT=https://solorise-server.vercel.app/api/ai
///
/// With no endpoint the app falls back to its own rules — nothing breaks.
class Ai {
  static const _endpoint = String.fromEnvironment('AI_ENDPOINT');

  static bool get enabled => _endpoint.isNotEmpty;

  static Future<Map<String, dynamic>?> _post(String kind, Map<String, dynamic> context) async {
    if (!enabled) return null;
    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'kind': kind, 'context': context}),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return null;
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      // no network, no key, no problem: the rules take over
      return null;
    }
  }

  static Future<({String? headline, String? line, List<({String title, String why})>? moves})>
      coach(Map<String, dynamic> context) async {
    final reply = await _post('coach', context);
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

  /// Sends the picture and gets back dishes with their numbers.
  static Future<List<({String name, int kcal, double protein, double carbs, double fat})>?>
      scan(File image) async {
    final bytes = await image.readAsBytes();
    final dataUrl = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    final reply = await _post('scan', {'image': dataUrl});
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
}
