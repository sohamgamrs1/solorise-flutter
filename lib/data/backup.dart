import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One file, everything in it — every key the app writes, found by its prefix.
class Backup {
  static const _prefix = 'solorise-';

  static Future<String> export() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, String>{};
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(_prefix)) continue;
      final value = prefs.getString(key);
      if (value != null) data[key] = value;
    }
    return jsonEncode({
      'app': 'solorise',
      'version': 2,
      'at': DateTime.now().toIso8601String(),
      'data': data,
    });
  }

  /// Hands the file to the share sheet, which offers Drive, Files, mail.
  static Future<String> share() async {
    final text = await export();
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().toIso8601String().substring(0, 10);
    final file = File('${dir.path}/solorise-backup-$stamp.json');
    await file.writeAsString(text, flush: true);
    await Share.shareXFiles([XFile(file.path)], text: 'Solorise backup');
    return file.path.split('/').last;
  }

  /// A short code for a small record, small enough to paste into a message.
  static Future<String> code() async {
    final text = await export();
    return base64Encode(utf8.encode(text));
  }

  /// Returns how many keys came back.
  static Future<int> restoreFromCode(String code) async {
    final text = utf8.decode(base64Decode(code.trim()));
    final parsed = jsonDecode(text) as Map<String, dynamic>;
    if (parsed['app'] != 'solorise') throw const FormatException('not a solorise backup');
    final data = parsed['data'] as Map<String, dynamic>? ?? const {};

    final prefs = await SharedPreferences.getInstance();
    var restored = 0;
    for (final entry in data.entries) {
      if (!entry.key.startsWith(_prefix)) continue;
      await prefs.setString(entry.key, entry.value as String);
      restored += 1;
    }
    return restored;
  }
}
