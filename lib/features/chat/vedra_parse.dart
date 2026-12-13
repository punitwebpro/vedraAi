part of 'vedra_answer.dart';

final _keyRe = RegExp(
  r'^(TITLE|SUMMARY|STEP|DIAGRAM|EXAMPLE|NOTE|CHART|IMAGE|VIDEO|GEN)\s*:\s*(.*)$',
  caseSensitive: false,
);

String _clean(String s) => s
    .replaceAll('**', '')
    .replaceAll('__', '')
    .replaceAll('`', '')
    .replaceFirst(RegExp(r'^\s*#+\s*'), '')
    .trim();

List<String> _pair(String v) {
  final i = v.indexOf('|');
  if (i == -1) return [v.trim(), ''];
  return [v.substring(0, i).trim(), v.substring(i + 1).trim()];
}

bool _isUrl(String s) => s.startsWith('http://') || s.startsWith('https://');

class _Parsed {
  String title = '', summary = '', example = '', note = '';
  String chart = '', image = '', video = '', gen = '', last = '';
  final List<List<String>> steps = [];
  final List<List<String>> diagram = [];
  final List<String> extra = [];
}

_Parsed? _parse(String text, bool done) {
  final p = _Parsed();
  final lines = text.split('\n');
  for (var n = 0; n < lines.length; n++) {
    final line = _clean(lines[n]);
    if (line.isEmpty) continue;
    final m = _keyRe.firstMatch(line);
    if (m == null) {
      if (!done && n == lines.length - 1) continue;
      p.extra.add(line);
      p.last = 'extra';
      continue;
    }
    final key = m.group(1)!.toUpperCase();
    final val = m.group(2)!.trim();
    p.last = key.toLowerCase();
    switch (key) {
      case 'TITLE':
        p.title = val;
      case 'SUMMARY':
        p.summary = val;
      case 'EXAMPLE':
        p.example = val;
      case 'NOTE':
        p.note = val;
      case 'CHART':
        p.chart = val;
      case 'IMAGE':
        p.image = val;
      case 'VIDEO':
        p.video = val;
      case 'GEN':
        p.gen = val;
      case 'STEP':
        p.steps.add(_pair(val));
      case 'DIAGRAM':
        for (final s in val.split('->')) {
          if (s.trim().isNotEmpty) p.diagram.add(_pair(s));
        }
    }
  }
  if (p.title.isEmpty && p.steps.isEmpty && p.diagram.isEmpty) return null;
  return p;
}

void _tail(List<String> l) {
  if (l.isNotEmpty) l[l.length - 1] += _cursor;
}

void _tailPair(List<List<String>> l) {
  if (l.isEmpty) return;
  final s = l.last;
  if (s[1].isNotEmpty) {
    s[1] += _cursor;
  } else {
    s[0] += _cursor;
  }
}

void _putCursor(_Parsed p) {
  switch (p.last) {
    case 'title':
      p.title += _cursor;
    case 'summary':
      p.summary += _cursor;
    case 'example':
      p.example += _cursor;
    case 'note':
      p.note += _cursor;
    case 'extra':
      _tail(p.extra);
    case 'step':
      _tailPair(p.steps);
    case 'diagram':
      _tailPair(p.diagram);
  }
}
