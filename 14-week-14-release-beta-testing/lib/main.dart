import 'dart:async';
import 'dart:ui' as ui;

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ai/ai_service.dart';
import 'data/local/db.dart';
import 'data/local/note.dart';
import 'data/local/post.dart';
import 'data/repositories/note_repository.dart';
import 'data/sync.dart';
import 'domain/usecases/filter_notes_by_title.dart';
import 'domain/usecases/validate_note_title.dart';
import 'features/chat_screen.dart';
import 'presentation/pages/note_detail_page.dart';
import 'presentation/widgets/note_search_empty_state.dart';
import 'presentation/widgets/note_tile.dart';

final NoteRepository globalNoteRepo = NoteRepository();
final SyncService globalSyncService = SyncService(
  noteRepository: globalNoteRepo,
  openDb: openNotesDb,
);

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const OfflineFirstHomePage(),
      routes: [
        GoRoute(
          path: 'note/:id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return NoteDetailPage(noteId: id, noteRepo: globalNoteRepo);
          },
        ),
        GoRoute(path: 'chat', builder: (context, state) => const ChatScreen()),
      ],
    ),
  ],
);

// Notifier sederhana untuk tema gelap/terang (SharedPreferences)
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseInitialized = false;
  try {
    await Firebase.initializeApp();
    firebaseInitialized = true;
  } catch (error) {
    debugPrint('Firebase initialization unavailable: $error');
  }

  if (firebaseInitialized) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    ui.PlatformDispatcher.instance.onError = (error, stackTrace) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(
          error,
          stackTrace,
          fatal: true,
        ),
      );
      return true;
    };

    try {
      await FirebaseAnalytics.instance.logEvent(name: 'app_opened');
    } catch (error) {
      debugPrint('Firebase Analytics unavailable: $error');
    }
  }

  // Baca preferensi tema yang tersimpan
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('is_dark_mode') ?? false;
  themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        return MaterialApp.router(
          routerConfig: _router,
          debugShowCheckedModeBanner: false,
          title: 'Offline First App',
          themeMode: currentMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
        );
      },
    );
  }
}

class OfflineFirstHomePage extends StatefulWidget {
  const OfflineFirstHomePage({
    super.key,
    this.noteRepository,
    this.syncService,
  });

  final NoteRepository? noteRepository;
  final SyncService? syncService;

  @override
  State<OfflineFirstHomePage> createState() => _OfflineFirstHomePageState();
}

class _OfflineFirstHomePageState extends State<OfflineFirstHomePage> {
  NoteRepository get _noteRepository => widget.noteRepository ?? globalNoteRepo;
  SyncService get _syncService => widget.syncService ?? globalSyncService;

  List<Note> _notes = [];
  List<Post> _posts = [];
  int _dirtyCount = 0;
  String _searchQuery = '';
  bool _forceOffline = false;
  bool _isLoading = false;
  String _lastOpened = '-';

  @override
  void initState() {
    super.initState();
    _initPreferencesAndData();
  }

  // Inisialisasi SharedPreferences & Data Lokal
  Future<void> _initPreferencesAndData() async {
    final prefs = await SharedPreferences.getInstance();

    // Baca waktu terakhir dibuka sebelumnya
    final savedTime = prefs.getString('last_opened_at');
    if (savedTime != null) {
      setState(() {
        _lastOpened = savedTime.substring(0, 19).replaceAll('T', ' ');
      });
    } else {
      setState(() {
        _lastOpened = 'Baru pertama kali dibuka';
      });
    }

    // Perbarui waktu buka sekarang ke SharedPreferences
    await prefs.setString('last_opened_at', DateTime.now().toIso8601String());

    // Muat data notes dan cached posts
    await _refreshAll();
  }

  Future<void> _refreshAll() async {
    await _loadNotes();
    await _loadPosts();
  }

  // 1. Muat Catatan Lokal & Hitung Status Dirty
  Future<void> _loadNotes() async {
    final notes = await _noteRepository.fetchNotes();
    final count = await _noteRepository.countDirty();
    if (mounted) {
      setState(() {
        _notes = notes;
        _dirtyCount = count;
      });
    }
  }

  Future<void> _loadPosts() async {
    setState(() => _isLoading = true);
    try {
      if (_forceOffline) {
        final cached = await _syncService.readCachedPosts();
        if (mounted) setState(() => _posts = cached);
      } else {
        final cached = await _syncService.loadPostsCacheFirst(
          onBackgroundRefreshDone: () async {
            final updated = await _syncService.readCachedPosts();
            if (mounted) setState(() => _posts = updated);
          },
        );
        if (mounted) setState(() => _posts = cached);
      }
    } catch (e) {
      debugPrint('Error load posts: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 2. Tambah Catatan Baru
  Future<void> _addNote() async {
    final formKey = GlobalKey<FormState>();
    var enteredTitle = '';
    var enteredBody = '';
    final noteDetails = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tambah Catatan'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('note-title-field'),
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Judul catatan'),
                validator: (value) => isValidNoteTitle(value ?? '')
                    ? null
                    : 'Judul catatan wajib diisi.',
                onSaved: (value) => enteredTitle = value ?? '',
              ),
              TextFormField(
                key: const Key('note-body-field'),
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Isi catatan'),
                onSaved: (value) => enteredBody = value ?? '',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('save-note-button'),
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              formKey.currentState!.save();
              Navigator.of(dialogContext)
                  .pop((enteredTitle.trim(), enteredBody.trim()));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (noteDetails == null) return;

    await _noteRepository.addNote(title: noteDetails.$1, body: noteDetails.$2);
    await _loadNotes();
  }

  // 3. Sinkronisasi Catatan
  Future<void> _handleSync() async {
    if (_forceOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal sinkron: Mode forceOffline sedang aktif!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final syncedCount = await _syncService.syncNotes();
    await _loadNotes();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            syncedCount > 0
                ? 'Berhasil menyinkronkan $syncedCount catatan ke server.'
                : 'Semua catatan sudah bersih (0 dirty).',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // Toggle Tema Terang / Gelap
  Future<void> _toggleTheme() async {
    final isDark = themeNotifier.value == ThemeMode.dark;
    themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', !isDark);
  }

  Future<void> _showApiKeyDialog() async {
    final aiService = AiService();
    final controller = TextEditingController();

    try {
      final hasSavedApiKey = await aiService.hasApiKey();
      if (!mounted) return;

      final apiKey = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          var obscureApiKey = true;

          return StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: const Text('Pengaturan API Key Gemini'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasSavedApiKey
                        ? 'API key sudah tersimpan. Masukkan key baru untuk menggantinya.'
                        : 'Masukkan API key Gemini untuk menggunakan Asisten AI.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    obscureText: obscureApiKey,
                    onChanged: (_) => setDialogState(() {}),
                    decoration: InputDecoration(
                      labelText: 'API key',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: obscureApiKey
                            ? 'Tampilkan key'
                            : 'Sembunyikan key',
                        icon: Icon(
                          obscureApiKey
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () => setDialogState(
                          () => obscureApiKey = !obscureApiKey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: controller.text.trim().isEmpty
                      ? null
                      : () =>
                            Navigator.of(dialogContext)
                                .pop(controller.text.trim()),
                  child: const Text('Simpan'),
                ),
              ],
            ),
          );
        },
      );

      if (apiKey == null) return;
      await aiService.saveApiKey(apiKey);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API key Gemini berhasil disimpan.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan API key: $error')),
      );
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = themeNotifier.value == ThemeMode.dark;
    final filteredNotes = filterNotesByTitle(_notes, _searchQuery);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Praktikum 3: Offline First'),
        actions: [
          // Toggle Tema Gelap / Terang (SharedPreferences)
          IconButton(
            tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: _toggleTheme,
          ),
          // Toggle forceOffline
          Row(
            children: [
              Icon(
                _forceOffline ? Icons.cloud_off : Icons.cloud_done,
                color: _forceOffline ? Colors.orange : Colors.grey,
              ),
              Switch(
                value: _forceOffline,
                activeThumbColor: Colors.amber,
                onChanged: (val) {
                  setState(() => _forceOffline = val);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 1),
                      content: Text(
                        val
                            ? 'Mode forceOffline: AKTIF'
                            : 'Mode forceOffline: NONAKTIF',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          // Tombol Sync & Badge Dirty
          Badge(
            label: Text('$_dirtyCount'),
            isLabelVisible: _dirtyCount > 0,
            alignment: const AlignmentDirectional(20, -1),
            child: IconButton(
              tooltip: 'Sync Catatan',
              icon: const Icon(Icons.sync),
              onPressed: _handleSync,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Pengaturan dan lainnya',
            onSelected: (value) {
              if (value == 'api_key') _showApiKeyDialog();
              if (value == 'refresh') _refreshAll();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'api_key',
                child: ListTile(
                  leading: Icon(Icons.key),
                  title: Text('API Key Gemini'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'refresh',
                child: ListTile(
                  leading: Icon(Icons.refresh),
                  title: Text('Muat Ulang'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading && _notes.isEmpty && _posts.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshAll,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  // Info Waktu Terakhir Dibuka (SharedPreferences)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: const BorderRadius.all(Radius.circular(8)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Terakhir dibuka: $_lastOpened',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  // Daftar Catatan
                  Card(
                    color: isDark ? Colors.grey.shade900 : Colors.amber.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(
                                  'Daftar Catatan (Dirty: $_dirtyCount)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                ElevatedButton.icon(
                                  key: const Key('add-note-button'),
                                  onPressed: _addNote,
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text('Tambah'),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                          TextField(
                            key: const Key('note-search-field'),
                            decoration: const InputDecoration(
                              hintText: 'Cari judul catatan',
                              prefixIcon: Icon(Icons.search),
                            ),
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                          ),
                          if (filteredNotes.isEmpty)
                            NoteSearchEmptyState(query: _searchQuery)
                          else
                            RepaintBoundary(
                              child: ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filteredNotes.length,
                                itemBuilder: (context, index) {
                                  final note = filteredNotes[index];
                                  return NoteTile(
                                    note: note,
                                    onTap: () {
                                      if (note.id != null) {
                                        context.go('/note/${note.id}');
                                      }
                                    },
                                    onDelete: () async {
                                      if (note.id != null) {
                                        await _noteRepository.deleteNote(
                                          note.id!,
                                        );
                                        await _loadNotes();
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Cached Posts (JSONPlaceholder)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  if (_posts.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text(
                          'Cache kosong. Matikan forceOffline lalu refresh.',
                        ),
                      ),
                    )
                  else
                    ..._posts
                        .take(10)
                        .map(
                          (post) => Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(child: Text('${post.id}')),
                              title: Text(
                                post.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                post.body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Buka Asisten AI',
        onPressed: () => context.push('/chat'),
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Asisten AI'),
      ),
    );
  }
}
