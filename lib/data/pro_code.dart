import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Pro code, checked by its fingerprint. Five tries, then five minutes off.
class ProCode {
  static const price = 49;
  static const handle = 'superior.apex';
  static const dm = 'https://ig.me/m/superior.apex';

  /// SHA-256 of the code, lower-cased. Change it with every release:
  ///   python3 -c "import hashlib;print(hashlib.sha256(b'YourCode'.lower()).hexdigest())"
  static const _fingerprint = '3bfcf80cbd078d2a4412a3dcc339c8f34a713f778f515f2230a64df30c262d85';

  static const _triesKey = 'solorise-pro-tries';
  static const maxTries = 5;
  static const cooldown = Duration(minutes: 5);

  /// Letters and numbers only: no spaces, no symbols, no emoji.
  static String clean(String input) {
    return input.replaceAll(RegExp('[^A-Za-z0-9]'), '').substring(0, 24.clamp(0, input.length));
  }

  static Future<({int triesLeft, Duration cooldownLeft})> state() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_triesKey);
    if (raw == null || raw.isEmpty) {
      return (triesLeft: maxTries, cooldownLeft: Duration.zero);
    }
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final count = (map['count'] as num?)?.toInt() ?? 0;
    final until = (map['until'] as num?)?.toInt() ?? 0;
    final left = until - DateTime.now().millisecondsSinceEpoch;
    if (until > 0 && left <= 0) {
      // the cooldown is over: start again
      await prefs.remove(_triesKey);
      return (triesLeft: maxTries, cooldownLeft: Duration.zero);
    }
    return (
      triesLeft: (maxTries - count).clamp(0, maxTries),
      cooldownLeft: left > 0 ? Duration(milliseconds: left) : Duration.zero,
    );
  }

  /// Returns null on success, or the sentence to show.
  static Future<String?> redeem(String input) async {
    final current = await state();
    if (current.cooldownLeft > Duration.zero) {
      return 'Too many tries. Wait ${_clock(current.cooldownLeft)} and try again.';
    }
    if (current.triesLeft <= 0) {
      return 'Too many tries. Wait 5 minutes and try again.';
    }

    final cleaned = clean(input);
    if (cleaned.isEmpty) return 'Type the code first.';

    final digest = sha256.convert(utf8.encode(cleaned.toLowerCase())).toString();
    final prefs = await SharedPreferences.getInstance();

    if (digest == _fingerprint) {
      await prefs.remove(_triesKey);
      return null;
    }

    final used = maxTries - current.triesLeft + 1;
    final until = used >= maxTries ? DateTime.now().add(cooldown).millisecondsSinceEpoch : 0;
    await prefs.setString(_triesKey, jsonEncode({'count': used, 'until': until}));

    if (used >= maxTries) return 'Too many tries. Wait 5 minutes and try again.';
    final left = maxTries - used;
    return 'That code is not right. $left ${left == 1 ? 'try' : 'tries'} left.';
  }

  static String _clock(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
