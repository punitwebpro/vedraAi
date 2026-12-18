import 'package:flutter/material.dart';

class DesignSpec {
  final String headline, sub, button, bg;
  final Color c1, c2;
  const DesignSpec({
    required this.headline,
    required this.sub,
    required this.button,
    required this.bg,
    required this.c1,
    required this.c2,
  });
}

Color _hex(String s, Color fallback) {
  final m = RegExp(r'#?([0-9a-fA-F]{6})').firstMatch(s);
  if (m == null) return fallback;
  return Color(int.parse('FF${m.group(1)}', radix: 16));
}

String _val(String text, String key) {
  final re = RegExp('^\\s*' + key + r'\s*:\s*(.*)$',
      multiLine: true, caseSensitive: false);
  final m = re.firstMatch(text);
  return m == null ? '' : m.group(1)!.trim();
}

DesignSpec? parseDesign(String text) {
  final h = _val(text, 'HEADLINE');
  if (h.isEmpty) return null;
  return DesignSpec(
    headline: h,
    sub: _val(text, 'SUB'),
    button: _val(text, 'BUTTON'),
    bg: _val(text, 'BG'),
    c1: _hex(_val(text, 'COLOR1'), const Color(0xFF7C3AED)),
    c2: _hex(_val(text, 'COLOR2'), const Color(0xFFEC4899)),
  );
}

String designPrompt(String idea) {
  return 'Tum ek poster designer ho. User ka idea: "$idea"\n'
      'Sirf ye 6 lines likho, aur kuch nahi, koi extra text nahi:\n'
      'HEADLINE: chhoti headline, 6 shabd se kam\n'
      'SUB: ek line, 12 shabd se kam\n'
      'BUTTON: 3 shabd ka call to action, ya khaali\n'
      'BG: background image ka detail English prompt, '
      'image ke andar koi text ya log nahi\n'
      'COLOR1: #RRGGBB (gehra rang, jis par safed text padhna aasan ho)\n'
      'COLOR2: #RRGGBB (gehra rang)';
}
