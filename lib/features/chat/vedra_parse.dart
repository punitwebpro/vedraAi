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
    switch
