import 'package:flutter/material.dart';

import '../ai/ai_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.aiService});

  final AiService? aiService;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  late final AiService _aiService = widget.aiService ?? AiService();
  bool _isSending = false;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final question = _inputController.text.trim();
    if (question.isEmpty || _isSending) return;

    _inputController.clear();
    final assistantIndex = _messages.length + 1;
    setState(() {
      _messages.add(_ChatMessage(text: question, isUser: true));
      _messages.add(_ChatMessage(text: '', isUser: false, isLoading: true));
    });
    _scrollToBottom();
    await _requestAnswer(question, assistantIndex);
  }

  Future<void> _requestAnswer(String question, int assistantIndex) async {
    setState(() {
      _isSending = true;
      _messages[assistantIndex]
        ..text = ''
        ..isLoading = true;
    });
    _scrollToBottom();

    try {
      final responseStream = await _aiService.askStream(question);
      await for (final part in responseStream) {
        if (!mounted) return;
        setState(() {
          final message = _messages[assistantIndex];
          message
            ..isLoading = false
            ..text += part;
        });
        _scrollToBottom();
      }

      if (_messages[assistantIndex].text.trim().isEmpty) {
        throw Exception('Respons AI kosong.');
      }
      if (mounted) {
        setState(() {
          _messages[assistantIndex].isLoading = false;
          _isSending = false;
        });
      }
    } catch (error) {
      debugPrint('ChatScreen AI Error: $error');
      if (!mounted) return;
      setState(() {
        _messages[assistantIndex]
          ..text = ''
          ..isLoading = false;
        _isSending = false;
      });
      await _showErrorDialog(question, assistantIndex, error);
    }
  }

  String _formatErrorMessage(Object error) {
    final raw = error.toString().replaceFirst('Exception: ', '');
    if (raw.contains('API key belum disimpan')) {
      return 'API key belum diatur. Kembali ke beranda lalu simpan API key Gemini di menu pengaturan.';
    }
    if (raw.contains('HTTP 400') || raw.contains('API_KEY_INVALID')) {
      return 'API key Gemini tidak valid atau salah salin. Pastikan key berasal dari Google AI Studio (AIzaSy...).';
    }
    if (raw.contains('HTTP 403')) {
      return 'Akses ditolak (HTTP 403). Periksa izin API key Anda di Google AI Studio.';
    }
    if (raw.contains('HTTP 400') || raw.contains('API_KEY_INVALID')) {
      return 'Permintaan ditolak (HTTP 400). Periksa API key Gemini Anda.';
    }
    if (raw.contains('HTTP 429')) {
      return 'Batas kuota permintaan tercapai (HTTP 429). Tunggu beberapa saat lalu coba lagi.';
    }
    return 'Maaf, jawaban belum bisa dimuat. Periksa koneksi internet atau API key Anda, lalu coba lagi.\n\nDetail: $raw';
  }

  Future<void> _showErrorDialog(
    String question,
    int assistantIndex,
    Object error,
  ) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Layanan AI Sibuk'),
        content: SingleChildScrollView(child: Text(_formatErrorMessage(error))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await _requestAnswer(question, assistantIndex);
            },
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Chat AI')),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Text(
                      'Tanyakan sesuatu untuk mulai mengobrol.',
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  )
                : RepaintBoundary(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      addRepaintBoundaries: false,
                      itemCount: _messages.length,
                      itemBuilder: (context, index) =>
                          _ChatMessageBubble(message: _messages[index]),
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: _PrivacyWarning(),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          enabled: !_isSending,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: 'Tulis pesan...',
                            filled: true,
                            fillColor: colors.surfaceContainerHighest,
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(24),
                              ),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Kirim pesan',
                        onPressed: _isSending ? null : _sendMessage,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyWarning extends StatelessWidget {
  const _PrivacyWarning();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DefaultTextStyle.merge(
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: colors.onSurfaceVariant),
      child: const Text(
        'Jangan kirim NIK, nomor telepon, atau data pribadi '
        'sensitif ke AI.',
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  const _ChatMessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (!message.isUser && message.text.isEmpty && !message.isLoading) {
      return const SizedBox.shrink();
    }

    final colors = Theme.of(context).colorScheme;
    final bubbleColor = message.isUser
        ? colors.primaryContainer
        : colors.surfaceContainerHighest;
    final textColor = message.isUser
        ? colors.onPrimaryContainer
        : colors.onSurface;

    return RepaintBoundary(
      child: Align(
        alignment: message.isUser
            ? Alignment.centerRight
            : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.8,
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(message.isUser ? 18 : 4),
                bottomRight: Radius.circular(message.isUser ? 4 : 18),
              ),
            ),
            child: message.isLoading
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Menyiapkan jawaban...',
                        style: TextStyle(color: textColor),
                      ),
                    ],
                  )
                : Text(message.text, style: TextStyle(color: textColor)),
          ),
        ),
      ),
    );
  }
}

class _ChatMessage {
  _ChatMessage({
    required this.text,
    required this.isUser,
    this.isLoading = false,
  });

  String text;
  final bool isUser;
  bool isLoading;
}
