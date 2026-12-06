part of 'vedra_answer.dart';

// GEN: prompt se free image URL (Pollinations, bina key ke).
String _genUrl(String prompt) {
  final seed = prompt.codeUnits.fold<int>(0, (a, b) => (a * 31 + b) % 100000);
  final q = Uri.encodeComponent(prompt);
  return 'https://image.pollinations.ai/prompt/$q'
      '?width=1024&height=640&model=flux&nologo=true&seed=$seed';
}

class _Img extends StatelessWidget {
  final String url;
  final void Function(String)? onOpen;
  const _Img(this.url, this.onOpen);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen == null ? null : () => onOpen!(url),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: Image.network(
            url,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, prog) => prog == null
                ? child
                : Container(
                    color: _soft,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(
                        strokeWidth: 2.4, color: _violet),
                  ),
            errorBuilder: (context, e, s) => Container(
              color: _soft,
              alignment: Alignment.center,
              child: const Text(
                'Image load nahi hui',
                style: TextStyle(fontSize: 12.5, color: _body),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Video extends StatelessWidget {
  final String url;
  final void Function(String)? onOpen;
  const _Video(this.url, this.onOpen);

  @override
  Widget build(BuildContext context) {
    final m = RegExp(
      r'(?:youtube\.com/(?:watch\?v=|shorts/|embed/)|youtu\.be/)([\w-]{11})',
    ).firstMatch(url);
    final id = m?.group(1);
    return GestureDetector(
      onTap: onOpen == null ? null : () => onOpen!(url),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E1B4B), Color(0xFF581C87)],
                  ),
                ),
              ),
              if (id != null)
                Image.network(
                  'https://img.youtube.com/vi/$id/hqdefault.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => const SizedBox.shrink(),
                ),
              Container(color: Colors.black.withOpacity(0.25)),
              Center(
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow_rounded,
                      size: 38, color: _violet),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
