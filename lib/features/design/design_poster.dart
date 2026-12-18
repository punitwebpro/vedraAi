import 'package:flutter/material.dart';

import 'design_spec.dart';

String bgUrl(String prompt) {
  final seed = prompt.codeUnits.fold<int>(0, (a, b) => (a * 31 + b) % 100000);
  final q = Uri.encodeComponent(prompt);
  return 'https://image.pollinations.ai/prompt/$q'
      '?width=1024&height=1024&model=flux&nologo=true&seed=$seed';
}

class Poster extends StatelessWidget {
  final DesignSpec spec;
  final GlobalKey boundaryKey;
  const Poster({super.key, required this.spec, required this.boundaryKey});

  @override
  Widget build(BuildContext context) {
    final s = spec;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: RepaintBoundary(
        key: boundaryKey,
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [s.c1, s.c2],
                  ),
                ),
              ),
              if (s.bg.isNotEmpty)
                Image.network(
                  bgUrl(s.bg),
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, st) => const SizedBox.shrink(),
                ),
              Container(color: Colors.black.withOpacity(0.35)),
              Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.headline,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        shadows: [Shadow(blurRadius: 12, color: Colors.black54)],
                      ),
                    ),
                    if (s.sub.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        s.sub,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.92),
                          fontSize: 17,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (s.button.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          s.button,
                          style: TextStyle(
                            color: s.c1,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
