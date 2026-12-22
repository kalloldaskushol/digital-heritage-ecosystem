import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final heritageChatProvider = Provider<HeritageChatRepository?>((ref) => null);
final _id = RegExp(r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$');

enum ChatFailure { signIn, denied, busy, unavailable }

class ChatException implements Exception {
  const ChatException(this.failure);

  final ChatFailure failure;
}

class ChatSource {
  ChatSource.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      path = json['path'] as String,
      title = json['title'] as String,
      titleBangla = json['titleBangla'] as String,
      verification = json['verification'] as String,
      location = Map.unmodifiable(
        (json['location'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, value as String),
        ),
      ),
      passage = json['passage'] as String {
    if (!_id.hasMatch(id) ||
        ![
          'places',
          'food',
          'culture',
        ].any((category) => path == '/$category/$id') ||
        ![
          'PILOT_EXAMPLE_NOT_VERIFIED',
          'ADMIN_APPROVED_NOT_OFFICIALLY_VERIFIED',
        ].contains(verification)) {
      throw const FormatException('Invalid catalog source');
    }
  }

  final String id;
  final String path;
  final String title;
  final String titleBangla;
  final String verification;
  final Map<String, String> location;
  final String passage;
}

class ChatReply {
  ChatReply.fromJson(Map<String, dynamic> json)
    : answer = json['answer'] as String,
      followUp = json['followUp'] as String?,
      sources = List.unmodifiable(
        (json['sources'] as List<dynamic>)
            .take(3)
            .map((value) => ChatSource.fromJson(value as Map<String, dynamic>)),
      );

  final String answer;
  final String? followUp;
  final List<ChatSource> sources;
}

class HeritageChatRepository {
  HeritageChatRepository({
    required this.endpoint,
    required this.accessToken,
    required this.currentUserId,
    http.Client Function()? client,
  }) : _client = client ?? (() => http.Client()) {
    if (parseOrigin(endpoint.toString()) == null) {
      throw ArgumentError('Invalid heritage chat endpoint');
    }
  }

  static Uri? parseOrigin(String value) {
    final url = Uri.tryParse(value);
    if (url == null ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty ||
        url.hasQuery ||
        url.hasFragment ||
        !['', '/'].contains(url.path)) {
      return null;
    }
    final loopback = ['127.0.0.1', 'localhost', '::1'].contains(url.host);
    return url.scheme == 'https' || (url.scheme == 'http' && loopback)
        ? url
        : null;
  }

  final Uri endpoint;
  final String? Function() accessToken;
  final String? Function() currentUserId;
  final http.Client Function() _client;

  Future<ChatReply> ask({
    required String question,
    required String locale,
    required List<String> previous,
    required Future<void> canceled,
  }) async {
    final user = currentUserId();
    final token = accessToken();
    final client = _client();
    try {
      final request =
          http.AbortableRequest(
              'POST',
              endpoint.replace(path: '/v1/chat'),
              abortTrigger: canceled,
            )
            ..followRedirects = false
            ..headers.addAll({
              if (token != null) 'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            })
            ..body = jsonEncode({
              'question': question,
              'locale': locale,
              'previous': previous,
            });
      final reply = await _read(
        client,
        request,
      ).timeout(const Duration(seconds: 18));
      if (user != currentUserId()) {
        throw const ChatException(ChatFailure.signIn);
      }
      return reply;
    } on ChatException {
      rethrow;
    } on Exception {
      throw const ChatException(ChatFailure.unavailable);
    } on TypeError {
      throw const ChatException(ChatFailure.unavailable);
    } finally {
      client.close();
    }
  }

  Future<ChatReply> _read(http.Client client, http.BaseRequest request) async {
    final response = await client.send(request);
    switch (response.statusCode) {
      case 401:
        throw const ChatException(ChatFailure.signIn);
      case 403:
        throw const ChatException(ChatFailure.denied);
      case 429:
        throw const ChatException(ChatFailure.busy);
      case 200:
        break;
      default:
        throw const ChatException(ChatFailure.unavailable);
    }
    final bytes = <int>[];
    await for (final chunk in response.stream) {
      if (bytes.length + chunk.length > 25000) {
        throw const FormatException('Oversized reply');
      }
      bytes.addAll(chunk);
    }
    return ChatReply.fromJson(
      jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
    );
  }
}
