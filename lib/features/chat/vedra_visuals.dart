part of 'vedra_answer.dart';

class _Diagram extends StatelessWidget {
  final List<List<String>> nodes;
  const _Diagram(this.nodes);

  Widget _node(Color c, String label, String detail) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c, c.withOpacity(0.78)]),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (detail.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: SelectableText(
                detail,
                style: const TextStyle(
                    color: Colors.white, fontSize: 13, height: 1.45),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE4DDFB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Diagram',
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700, color: _violet),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < nodes.length; i++) ...[
            _node(_palette[i % _palette.length], nodes[i][0], nodes[i][1]),
            if (i < nodes.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Center(
                  child: Icon(Icons.keyboard_arrow_down_rounded,
                      size: 26, color: _violet),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
