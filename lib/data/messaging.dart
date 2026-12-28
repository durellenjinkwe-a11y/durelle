import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers.dart';

class ChatRoom {
  const ChatRoom({
    required this.topic,
    required this.name,
    required this.createdAt,
  });

  final String topic;
  final String name;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'topic': topic,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ChatRoom.fromJson(Map<String, dynamic> j) => ChatRoom(
        topic: '${j['topic']}',
        name: '${j['name'] ?? 'Salon'}',
        createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
      );

  static String generateTopic() {
    final rand = Random.secure();
    final bytes = List<int>.generate(12, (_) => rand.nextInt(256));
    return 'durelle-${base64UrlEncode(bytes).replaceAll('=', '')}';
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.time,
  });

  final String id;
  final String sender;
  final String text;
  final DateTime time;

  factory ChatMessage.fromNtfy(Map<String, dynamic> j) {
    final title = (j['title'] as String?)?.trim();
    return ChatMessage(
      id: '${j['id'] ?? j['time'] ?? ''}',
      sender: title == null || title.isEmpty ? 'Salon' : title,
      text: '${j['message'] ?? ''}',
      time: DateTime.fromMillisecondsSinceEpoch(
        ((j['time'] as num?)?.toInt() ?? 0) * 1000,
      ),
    );
  }
}

class MessagingService {
  MessagingService(this._dio);

  final Dio _dio;

  static const base = 'https://ntfy.sh';

  Future<List<ChatMessage>> fetch(String topic, {String? since}) async {
    final r = await _dio.get(
      '$base/$topic/json',
      queryParameters: {'poll': '1', 'since': since ?? 'all'},
      options: Options(responseType: ResponseType.plain),
    );
    final text = r.data?.toString() ?? '';
    final messages = <ChatMessage>[];
    for (final line in const LineSplitter().convert(text)) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map && decoded['event'] == 'message') {
          final message = ChatMessage.fromNtfy(
            Map<String, dynamic>.from(decoded),
          );
          if (message.text.isNotEmpty) messages.add(message);
        }
      } catch (_) {
        // ignore malformed events
      }
    }
    return messages;
  }

  Future<void> send(String topic, String sender, String text) async {
    await _dio.post(
      '$base/',
      data: jsonEncode({'topic': topic, 'title': sender, 'message': text}),
      options: Options(contentType: Headers.jsonContentType),
    );
  }
}

class ChatRoomsNotifier extends Notifier<List<ChatRoom>> {
  static const _key = 'chat_rooms_v1';
  SharedPreferences? _prefs;

  @override
  List<ChatRoom> build() {
    Future.microtask(_restore);
    return const [];
  }

  Future<void> _restore() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getStringList(_key) ?? const [];
    final rooms = <ChatRoom>[];
    for (final entry in raw) {
      try {
        rooms.add(ChatRoom.fromJson(
          Map<String, dynamic>.from(jsonDecode(entry) as Map),
        ));
      } catch (_) {
        // ignore corrupted rooms
      }
    }
    state = rooms;
  }

  Future<void> add(ChatRoom room) async {
    if (state.any((r) => r.topic == room.topic)) return;
    state = [room, ...state];
    await _persist();
  }

  Future<void> remove(String topic) async {
    state = state.where((r) => r.topic != topic).toList();
    await _persist();
  }

  Future<void> _persist() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setStringList(
      _key,
      state.map((r) => jsonEncode(r.toJson())).toList(),
    );
  }
}

class DisplayNameNotifier extends Notifier<String> {
  static const _key = 'chat_display_name_v1';
  SharedPreferences? _prefs;

  @override
  String build() {
    Future.microtask(_restore);
    return 'Invité';
  }

  Future<void> _restore() async {
    _prefs ??= await SharedPreferences.getInstance();
    final name = _prefs!.getString(_key);
    if (name != null && name.trim().isNotEmpty) state = name;
  }

  Future<void> set(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return;
    state = clean;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_key, clean);
  }
}

final chatRoomsProvider =
    NotifierProvider<ChatRoomsNotifier, List<ChatRoom>>(ChatRoomsNotifier.new);

final displayNameProvider =
    NotifierProvider<DisplayNameNotifier, String>(DisplayNameNotifier.new);

final messagingServiceProvider = Provider<MessagingService>(
  (ref) => MessagingService(ref.watch(dioProvider)),
);
