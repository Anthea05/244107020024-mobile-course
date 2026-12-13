import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AiService {
  static const String _apiKeyName = 'ai_api_key';
  static const String _systemInstruction =
      'Kamu adalah asisten yang ramah dan membantu. Bantu pengguna merangkum '
      'materi atau memberi ide catatan; jangan meminta, menyimpulkan, atau '
      'mengungkap data pribadi.';
  static const Duration _requestTimeout = Duration(seconds: 30);

  final FlutterSecureStorage _storage;

  AiService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveApiKey(String apiKey) {
    return _storage.write(key: _apiKeyName, value: apiKey);
  }

  Future<String?> getApiKey() {
    return _storage.read(key: _apiKeyName);
  }

  Future<bool> hasApiKey() async {
    final apiKey = await getApiKey();
    return apiKey != null && apiKey.trim().isNotEmpty;
  }

  Future<String> ask(String question) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw Exception(
        'API key belum disimpan. Simpan API key terlebih dahulu.',
      );
    }

    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/gemini-2.5-flash:generateContent',
      {'key': apiKey},
    );

    try {
      final response = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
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
            }),
          )
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        throw Exception(
          'Permintaan AI gagal (HTTP ${response.statusCode}): ${response.body}',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        throw Exception('Respons AI tidak berisi kandidat jawaban.');
      }

      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      final answer = parts
          ?.whereType<Map<String, dynamic>>()
          .map((part) => part['text'])
          .whereType<String>()
          .join();

      if (answer == null || answer.trim().isEmpty) {
        throw Exception('Respons AI tidak berisi teks jawaban.');
      }
      return answer;
    } on TimeoutException {
      throw Exception('Permintaan AI melewati batas waktu 30 detik.');
    } on http.ClientException catch (error) {
      throw Exception('Gagal terhubung ke layanan AI: ${error.message}');
    } on FormatException catch (error) {
      throw Exception('Format respons AI tidak valid: ${error.message}');
    }
  }

  Future<Stream<String>> askStream(String question) async {
    final answer = await ask(question);
    return _streamWords(answer);
  }

  Stream<String> _streamWords(String answer) async* {
    final words = RegExp(r'\S+\s*').allMatches(answer);
    for (final word in words) {
      await Future<void>.delayed(const Duration(milliseconds: 80));
      yield word.group(0)!;
    }
  }
}
