import 'package:flutter/material.dart';

/// One room's colours. Every theme is just a different set of these.
class Palette {
  const Palette({
    required this.id,
    required this.name,
    required this.line,
    required this.canvas,
    required this.panel,
    required this.panel2,
    required this.panel3,
    required this.border,
    required this.borderStrong,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.accent,
    required this.pine,
    required this.ok,
    required this.warn,
    required this.danger,
    this.rankLock,
  });

  final String id;
  final String name;
  final String line;
  final Color canvas;
  final Color panel;
  final Color panel2;
  final Color panel3;
  final Color border;
  final Color borderStrong;
  final Color ink;
  final Color inkSoft;
  final Color inkFaint;
  final Color accent;
  final Color pine;
  final Color ok;
  final Color warn;
  final Color danger;

  /// The rank that opens it. Null means open from the start.
  final String? rankLock;
}

const meadow = Palette(
  id: 'meadow',
  name: 'Meadow',
  line: 'Light green and white, softly lit',
  canvas: Color(0xFFFFFFFF),
  panel: Color(0xFFFFFFFF),
  panel2: Color(0xFFF4F9F3),
  panel3: Color(0xFFE8F2E6),
  border: Color(0x1F1A4A2C),
  borderStrong: Color(0x421A4A2C),
  ink: Color(0xFF10261A),
  inkSoft: Color(0xFF41624E),
  inkFaint: Color(0xFF78917F),
  accent: Color(0xFF2C8A4E),
  pine: Color(0xFF3F7D5A),
  ok: Color(0xFF2F9D5C),
  warn: Color(0xFFB07A24),
  danger: Color(0xFFBB4740),
);

const midnight = Palette(
  id: 'midnight',
  name: 'Midnight',
  line: 'Black glass, electric blue',
  canvas: Color(0xFF080A0F),
  panel: Color(0xFF10131A),
  panel2: Color(0xFF161A23),
  panel3: Color(0xFF1E2430),
  border: Color(0x1FFFFFFF),
  borderStrong: Color(0x3DFFFFFF),
  ink: Color(0xFFF2F6FF),
  inkSoft: Color(0xFFA9B6CC),
  inkFaint: Color(0xFF6C7A93),
  accent: Color(0xFF4D9BFF),
  pine: Color(0xFF23324A),
  ok: Color(0xFF43C08A),
  warn: Color(0xFFE0A33C),
  danger: Color(0xFFE0605A),
);

const crimson = Palette(
  id: 'crimson',
  name: 'Crimson',
  line: 'Deep red on charcoal',
  canvas: Color(0xFF0C0708),
  panel: Color(0xFF170E10),
  panel2: Color(0xFF1F1316),
  panel3: Color(0xFF2A1A1E),
  border: Color(0x24FFFFFF),
  borderStrong: Color(0x40FFFFFF),
  ink: Color(0xFFFFF3F3),
  inkSoft: Color(0xFFD3AFAF),
  inkFaint: Color(0xFF96787A),
  accent: Color(0xFFD9484B),
  pine: Color(0xFF3A1B1F),
  ok: Color(0xFF4FB37C),
  warn: Color(0xFFD79A3C),
  danger: Color(0xFFE0605A),
);

const tide = Palette(
  id: 'tide',
  name: 'Tide',
  line: 'Sea green, low light',
  canvas: Color(0xFF06100F),
  panel: Color(0xFF0C1A18),
  panel2: Color(0xFF11231F),
  panel3: Color(0xFF17302B),
  border: Color(0x22FFFFFF),
  borderStrong: Color(0x3DFFFFFF),
  ink: Color(0xFFEAF7F3),
  inkSoft: Color(0xFFA3C4BC),
  inkFaint: Color(0xFF6E8E88),
  accent: Color(0xFF2BB59A),
  pine: Color(0xFF14332E),
  ok: Color(0xFF43C08A),
  warn: Color(0xFFD9A441),
  danger: Color(0xFFE0605A),
);

const parchment = Palette(
  id: 'parchment',
  name: 'Parchment',
  line: 'Warm paper, brown ink',
  canvas: Color(0xFFF7F1E6),
  panel: Color(0xFFFFFBF3),
  panel2: Color(0xFFF1E8D8),
  panel3: Color(0xFFE7DBC6),
  border: Color(0x1F5A4326),
  borderStrong: Color(0x425A4326),
  ink: Color(0xFF2A2114),
  inkSoft: Color(0xFF5F5138),
  inkFaint: Color(0xFF8E7E60),
  accent: Color(0xFF9A6B32),
  pine: Color(0xFF7A5A32),
  ok: Color(0xFF4E8A4A),
  warn: Color(0xFFB07A24),
  danger: Color(0xFFBB4740),
);

const moss = Palette(
  id: 'moss',
  name: 'Moss',
  line: 'Old green, quiet',
  canvas: Color(0xFFF3F4EE),
  panel: Color(0xFFFFFFFF),
  panel2: Color(0xFFECEEE5),
  panel3: Color(0xFFE2E6D9),
  border: Color(0x242D4A36),
  borderStrong: Color(0x4D2D4A36),
  ink: Color(0xFF16251B),
  inkSoft: Color(0xFF4A6152),
  inkFaint: Color(0xFF7C9184),
  accent: Color(0xFF2F6B45),
  pine: Color(0xFF2F6B45),
  ok: Color(0xFF2F8F5B),
  warn: Color(0xFFA9762A),
  danger: Color(0xFFB4453F),
);

const ascendant = Palette(
  id: 'ascendant',
  name: 'Ascendant',
  line: 'Champagne on espresso, kept for the top rank',
  canvas: Color(0xFF0A0805),
  panel: Color(0xFF14100A),
  panel2: Color(0xFF1B160D),
  panel3: Color(0xFF241D12),
  border: Color(0x29FFE9C4),
  borderStrong: Color(0x4DFFE9C4),
  ink: Color(0xFFFDF6E8),
  inkSoft: Color(0xFFD8C6A4),
  inkFaint: Color(0xFF9C8B6C),
  accent: Color(0xFFD9B166),
  pine: Color(0xFF3A2E18),
  ok: Color(0xFF7FB86B),
  warn: Color(0xFFE0A33C),
  danger: Color(0xFFD96A5A),
  rankLock: 'S',
);

/// Every room, in the order the picker shows them.
const palettes = <Palette>[meadow, midnight, crimson, tide, parchment, moss, ascendant];
