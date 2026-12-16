import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AiService {
  static const String _apiKeyName = 'ai_api_key';
  static const String _model = 'gemini-3.5-flash-lite';
  static const String _systemInstruction =
      'Kamu adalah asisten yang ramah dan membantu. Bantu pengguna merangkum '
      'materi atau memberi ide catatan; jangan meminta, menyimpulkan, atau '
      'mengungkap data pribadi.';
  static const Duration _requestTimeout = Duration(seconds: 30);

  final FlutterSecureStorage _storage;
  final http.Client Function() _createClient;

  AiService({
    FlutterSecureStorage? storage,
    http.Client Function()? createClient,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _createClient = createClient ?? http.Client.new;

  Future<void> saveApiKey(String apiKey) {
    return _storage.write(key: _apiKeyName, value: apiKey.trim());
  }

  Future<String?> getApiKey() {
    return _storage.read(key: _apiKeyName);
  }

  Future<bool> hasApiKey() async {
    final apiKey = await getApiKey();
    return apiKey != null && apiKey.trim().isNotEmpty;
  }

  /// Jawaban utuh, digabung dari seluruh potongan streaming.
  Future<String> ask(String question) async {
    final stream = await askStream(question);
    final answer = await stream.join();
    if (answer.trim().isEmpty) {
      throw Exception('Respons AI tidak berisi teks jawaban.');
    }
    return answer;
  }

  Future<Stream<String>> askStream(String question) async {
    final apiKey = (await getApiKey())?.trim();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception(
        'API key belum disimpan. Simpan API key terlebih dahulu.',
      );
    }
    return _requestStream(question, apiKey);
  }

  Stream<String> _requestStream(String question, String apiKey) async* {
    final client = _createClient();
    try {
      final request = http.Request(
        'POST',
        Uri.https(
          'generativelanguage.googleapis.com',
          '/v1beta/models/$_model:streamGenerateContent',
          {'alt': 'sse'},
        ),
      );
      request.headers.addAll({
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      });
      request.body = jsonEncode({
        'systemInstruction': {
          'parts': [
            {'text': _systemInstruction},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': question},
            ],
          },
        ],
      });

      final response = await client.send(request).timeout(_requestTimeout);

      if (response.statusCode != 200) {
        final body = await response.stream.bytesToString();
        throw Exception(
          'Permintaan AI gagal (HTTP ${response.statusCode}): $body',
        );
      }

      final lines = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .timeout(_requestTimeout);

      // Format SSE: setiap potongan jawaban ada di baris berawalan "data:".
      await for (final line in lines) {
        if (!line.startsWith('data:')) continue;
        final text = _extractText(line.substring(5));
        if (text.isNotEmpty) yield text;
      }
    } on TimeoutException {
      throw Exception('Permintaan AI melewati batas waktu 30 detik.');
    } on http.ClientException catch (error) {
      throw Exception('Gagal terhubung ke layanan AI: ${error.message}');
    } on FormatException catch (error) {
      throw Exception('Format respons AI tidak valid: ${error.message}');
    } finally {
      client.close();
    }
  }

  String _extractText(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) return '';

    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    return parts
            ?.whereType<Map<String, dynamic>>()
            .map((part) => part['text'])
            .whereType<String>()
            .join() ??
        '';
  }
}
