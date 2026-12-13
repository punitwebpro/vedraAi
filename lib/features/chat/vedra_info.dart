part of 'vedra_answer.dart';

class _Step extends StatelessWidget {
  final int n;
  final String title, detail;
  const _Step(this.n, this.title, this.detail);

  @override
  Widget build(BuildContext context) {
    final c = _palette[(n - 1) % _palette.length];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _card(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [c, c.withOpacity(0.7)]),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$n',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                if (detail.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: _txt(detail, 13.5, _body),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(9, 3, 0, 3),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Icon(Icons.arrow_downward_rounded,
            size: 20, color: Color(0xFFB9A8F5)),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String label, text;
  final Color accent, bg;
  const _Info(this.icon, this.label, this.text, this.accent, this.bg);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 21, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 3),
                _txt(text, 14, _ink),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
