import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week_5_local_storage_offline_first/data/local/note.dart';
import 'package:week_5_local_storage_offline_first/data/local/post.dart';
import 'package:week_5_local_storage_offline_first/data/repositories/note_repository.dart';
import 'package:week_5_local_storage_offline_first/data/sync.dart';
import 'package:week_5_local_storage_offline_first/domain/usecases/filter_notes_by_title.dart';
import 'package:week_5_local_storage_offline_first/main.dart';
import 'package:week_5_local_storage_offline_first/presentation/widgets/note_search_empty_state.dart';

class FakeNoteRepository extends NoteRepository {
  FakeNoteRepository({List<Note>? initialNotes})
    : notes = initialNotes ?? [],
      super(openDb: () async => throw UnimplementedError());

  final List<Note> notes;
  int addNoteCalls = 0;

  @override
  Future<List<Note>> fetchNotes() async => List<Note>.of(notes);

  @override
  Future<int> countDirty() async => notes.where((note) => note.dirty).length;

  @override
  Future<Note> addNote({required String title, String body = ''}) async {
    addNoteCalls++;
    final note = Note(
      id: notes.length + 1,
      title: title,
      body: body,
      dirty: true,
    );
    notes.insert(0, note);
    return note;
  }
}

class FakeSyncService extends SyncService {
  FakeSyncService(NoteRepository noteRepository)
    : super(
        noteRepository: noteRepository,
        openDb: () async => throw UnimplementedError(),
      );

  @override
  Future<List<Post>> readCachedPosts() async => [];

  @override
  Future<List<Post>> loadPostsCacheFirst({
    Function()? onBackgroundRefreshDone,
  }) async => [];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows empty state when title query has no match', (
    tester,
  ) async {
    final notes = [Note(title: 'Belanja')];
    var query = '';

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            final filteredNotes = filterNotesByTitle(notes, query);

            return Scaffold(
              body: Column(
                children: [
                  TextField(
                    key: const Key('note-search-field'),
                    onChanged: (value) => setState(() => query = value),
                  ),
                  if (filteredNotes.isEmpty) NoteSearchEmptyState(query: query),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('note-search-field')), 'rapat');
    await tester.pump();

    expect(
      find.text('Catatan dengan judul "rapat" tidak ditemukan.'),
      findsOneWidget,
    );
  });

  testWidgets('shows the home title and initial notes', (tester) async {
    final repository = FakeNoteRepository(
      initialNotes: [Note(id: 1, title: 'Catatan Awal')],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: OfflineFirstHomePage(
          noteRepository: repository,
          syncService: FakeSyncService(repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Praktikum 3: Offline First'), findsOneWidget);
    expect(find.text('Daftar Catatan (Dirty: 0)'), findsOneWidget);
    expect(find.text('Catatan Awal'), findsOneWidget);
  });

  testWidgets('does not save a note when its title is empty', (tester) async {
    final repository = FakeNoteRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: OfflineFirstHomePage(
          noteRepository: repository,
          syncService: FakeSyncService(repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pumpAndSettle();

    expect(repository.addNoteCalls, 0);
    expect(find.text('Judul catatan wajib diisi.'), findsOneWidget);
  });

  testWidgets('saves a note with a valid title', (tester) async {
    final repository = FakeNoteRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: OfflineFirstHomePage(
          noteRepository: repository,
          syncService: FakeSyncService(repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('note-title-field')),
      'Catatan Flutter Baru',
    );
    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pumpAndSettle();

    expect(repository.addNoteCalls, 1);
    expect(find.text('Catatan Flutter Baru'), findsOneWidget);
  });
}
