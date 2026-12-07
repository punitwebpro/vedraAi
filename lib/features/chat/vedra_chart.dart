part of 'vedra_answer.dart';

class _Chart extends StatelessWidget {
  final String data;
  const _Chart(this.data);

  @override
  Widget build(BuildContext context) {
    final bar = data.indexOf('|');
    final title = bar == -1 ? '' : data.substring(0, bar).trim();
    final body = bar == -1 ? data : data.substring(bar + 1);
    final items = <MapEntry<String, double>>[];
    for (final part in body.split(RegExp(r'[,;]'))) {
      final t = part.trim();
      final i = t.lastIndexOf(RegExp(r'[=:]'));
      if (i <= 0) continue;
      final v = double.tryParse(t.substring(i + 1).replaceAll('%', '').trim());
      if (v != null) items.add(MapEntry(t.substring(0, i).trim(), v));
    }
    if (items.length < 2) return const SizedBox.shrink();
    var maxV = 0.0;
    for (final e in items) {
      if (e.value > maxV) maxV = e.value;
    }
    if (maxV <= 0) maxV = 1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.isEmpty ? 'Chart' : title,
            style: const TextStyle(
                fontSize: 13.5, fontWeight: FontWeight.w700, color: _blue),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++)
            _Bar(
              items[i].key,
              items[i].value,
              (items[i].value / maxV).clamp(0.0, 1.0).toDouble(),
              _palette[i % _palette.length],
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final String label;
  final double value, frac;
  final Color color;
  const _Bar(this.label, this.value, this.frac, this.color);

  @override
  Widget build(BuildContext context) {
    final txt =
        value == value.roundToDouble() ? value.toInt().toString() : '$value';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
              ),
              Text(
                txt,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, c) => Stack(
              children: [
                Container(
                  height: 12,
                  width: c.maxWidth,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: frac),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (context, f, _) => Container(
                    height: 12,
                    width: c.maxWidth * f,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
