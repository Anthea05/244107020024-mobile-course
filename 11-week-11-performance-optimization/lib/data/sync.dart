import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import 'local/post.dart';
import 'repositories/note_repository.dart';
import 'repositories/post_repository.dart';

class SyncService {
  final NoteRepository noteRepository;
  final Future<Database> Function() openDb;
  final Dio dio;
  late final PostRepository _postRepository = PostRepository(
    openDb: openDb,
    dio: dio,
  );

  SyncService({required this.noteRepository, required this.openDb, Dio? dio})
    : dio = dio ?? Dio();

  Future<int> syncNotes() async {
    final dirtyCount = await noteRepository.countDirty();
    if (dirtyCount == 0) return 0;

    await Future.delayed(const Duration(seconds: 1));
    await noteRepository.markAllSynced();
    return dirtyCount;
  }

  Future<List<Post>> readCachedPosts() async {
    return _postRepository.readCachedPosts();
  }

  Future<List<Post>> loadPostsCacheFirst({
    Function()? onBackgroundRefreshDone,
  }) async {
    return _postRepository.loadPostsCacheFirst(
      onRefreshDone: onBackgroundRefreshDone,
    );
  }
}
