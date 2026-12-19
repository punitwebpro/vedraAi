import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'sparkle_loader.dart';
import 'vedra_answer.dart';
import '../design/design_screen.dart';
import '../../core/services/ai_service.dart';

class VAttachment {
  final String name;
  final String path;
  final String kind; // image | video | file
  VAttachment(this.name, this.path, this.kind);

  Map<String, dynamic> toJson() => {'n': name, 'p': path, 'k': kind};

  factory VAttachment.fromJson(Map<String, dynamic> j) =>
      VAttachment('${j['n']}', '${j['p']}', '${j['k']}');
}

class VChatMessage {
  final String text;
  final bool isUser;
  final List<VAttachment> attachments;
  VChatMessage(this.text, this.isUser, [this.attachments = const []]);

  Map<String, dynamic> toJson() => {
        't': text,
        'u': isUser,
        'a': attachments.map((a) => a.toJson()).toList(),
      };

  factory VChatMessage.fromJson(Map<String, dynamic> j) => VChatMessage(
        '${j['t']}',
        j['u'] == true,
        ((j['a'] as List?) ?? [])
            .map((e) =>
                VAttachment.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class VChatSession {
  String id;
  String title;
  bool pinned;
  bool archived;
  DateTime updatedAt;
  final List<VChatMessage> messages;

  VChatSession({
    String? id,
    this.title = 'New chat',
    this.pinned = false,
    this.archived = false,
    DateTime? updatedAt,
    List<VChatMessage>? messages,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        updatedAt = updatedAt ?? DateTime.now(),
        messages = messages ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'pinned': pinned,
        'archived': archived,
        'updated': updatedAt.millisecondsSinceEpoch,
        'msgs': messages.map((m) => m.toJson()).toList(),
      };

  factory VChatSession.fromJson(Map<String, dynamic> j) => VChatSession(
        id: '${j['id']}',
        title: '${j['title']}',
        pinned: j['pinned'] == true,
        archived: j['archived'] == true,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
            (j['updated'] as num?)?.toInt() ?? 0),
        messages: ((j['msgs'] as List?) ?? [])
            .map((e) =>
                VChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class VedraChatScreen extends StatefulWidget {
  final VoidCallback? onLogout;
  const VedraChatScreen({super.key, this.onLogout});

  @override
  State<VedraChatScreen> createState() => _VedraChatScreenState();
}

class _VedraChatScreenState extends State<VedraChatScreen> {
  final _controller = TextEditingController();
  final _searchCtrl = TextEditingController();
  final _scroll = ScrollController();
  final _picker = ImagePicker();
  final _speech = SpeechToText();

  final List<VChatSession> _sessions = [];
  late VChatSession _cur;
  final List<VAttachment> _pending = [];
  bool _listening = false;
  bool _speechReady = false;
  bool _typing = false;
  bool _isFirst = false;
  VChatMessage? _fresh;
  String _query = '';
  String _subtitle = 'Aaj kya banana ya seekhna hai?';

  User? get _user => FirebaseAuth.instance.currentUser;

  String get _name {
    final n = _user?.displayName;
    if (n != null && n.trim().isNotEmpty) return n.trim();
    return 'Friend';
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Suprabhat';
    if (h < 17) return 'Namaste';
    if (h < 21) return 'Shubh sandhya';
    return 'Shubh ratri';
  }

  String get _key => 'chats_${_user?.uid ?? 'x'}';

  @override
  void initState() {
    super.initState();
    _cur = VChatSession();
    _sessions.add(_cur);
    _controller.addListener(() => setState(() {}));
    _loadGreeting();
    _loadChats();
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchCtrl.dispose();
    _scroll.dispose();
    _speech.stop();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _tickScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _loadGreeting() async {
    const subs = [
      'Aaj kya banana ya seekhna hai?',
      'Main aapki kaise madad kar sakta hoon?',
      'Kahan se shuru karein?',
      'Aaj kis baare mein baat karein?',
      'Kuch bhi poochho, main yahan hoon.',
    ];
    final p = await SharedPreferences.getInstance();
    final key = 'welcomed_${_user?.uid ?? 'x'}';
    final seen = p.getBool(key) ?? false;
    await p.setBool(key, true);
    if (!mounted) return;
    setState(() {
      _isFirst = _isFirst || !seen;
      _subtitle = subs[DateTime.now().second % subs.length];
    });
  }

  Future<void> _loadChats() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_key);
      if (raw == null) {
        if (mounted) setState(() => _isFirst = true);
        return;
      }
      final list = (jsonDecode(raw) as List)
          .map((e) =>
              VChatSession.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (!mounted) return;
      setState(() {
        _sessions
          ..clear()
          ..addAll(list);
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        final last = list.firstWhere(
          (s) => !s.archived && s.messages.isNotEmpty,
          orElse: () => VChatSession(),
        );
        _cur = last;
        if (!_sessions.any((s) => s.id == last.id)) {
          _sessions.insert(0, last);
        }
        _isFirst = _cur.messages.isEmpty;
      });
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      final data = _sessions
          .where((s) => s.messages.isNotEmpty)
          .map((s) => s.toJson())
          .toList();
      await p.setString(_key, jsonEncode(data));
    } catch (_) {}
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty && _pending.isEmpty) return;
    if (_listening) {
      await _speech.stop();
      _listening = false;
    }
    final files = List<VAttachment>.from(_pending);
    final s = _cur;
    setState(() {
