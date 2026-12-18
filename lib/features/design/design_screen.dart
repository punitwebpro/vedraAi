import 'package:flutter/material.dart';

import '../../core/services/ai_service.dart';
import 'design_poster.dart';
import 'design_spec.dart';

class DesignScreen extends StatefulWidget {
  const DesignScreen({super.key});

  @override
  State<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends State<DesignScreen> {
  final _idea = TextEditingController();
  final _boundary = GlobalKey();
  DesignSpec? _spec;
  bool _busy = false;
  String _error = '';

  @override
  void dispose() {
    _idea.dispose();
    super.dispose();
  }

  Future<void> _make() async {
    final idea = _idea.text.trim();
    if (idea.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final reply = await askVedra([
        {'role': 'user', 'text': designPrompt(idea)},
      ]);
      final spec = parseDesign(reply);
      if (!mounted) return;
      setState(() {
        _spec = spec;
        if (spec == null) _error = 'Design nahi ban paaya, dobara try karo.';
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Dikkat aayi: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spec = _spec;
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(title: const Text('Design Studio')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _idea,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Idea likho, jaise: Diwali sale ka poster',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy ? null : _make,
              child: Text(_busy ? 'Ban raha hai...' : 'Design banao'),
            ),
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error, style: const TextStyle(color: Colors.red)),
              ),
            if (spec != null) ...[
              const SizedBox(height: 16),
              Poster(spec: spec, boundaryKey: _boundary),
            ],
          ],
        ),
      ),
    );
  }
}
