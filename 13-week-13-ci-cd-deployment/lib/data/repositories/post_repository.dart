import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import '../local/db.dart';
import '../local/post.dart';

class PostRepository {
  static const _refreshInterval = Duration(minutes: 5);

  final Future<Database> Function() _openDb;
  final Dio _dio;
  DateTime? _lastSuccessfulRefresh;
  Future<bool>? _refreshInFlight;

  PostRepository({Future<Database> Function()? openDb, Dio? dio})
    : _openDb = openDb ?? openNotesDb,
      _dio = dio ?? Dio();

  // Membaca data cache dari SQLite
  Future<List<Post>> readCachedPosts() async {
    final db = await _openDb();
    final List<Map<String, dynamic>> maps = await db.query('cached_posts');
    return maps.map((e) => Post.fromJson(e)).toList();
  }

  // Menyimpan data hasil fetch API ke tabel cache SQLite
  Future<void> savePostsToCache(List<Post> posts) async {
    final cached = await readCachedPosts();
    if (_samePosts(cached, posts)) return;

    await _replacePostsInCache(posts);
  }

  Future<void> _replacePostsInCache(List<Post> posts) async {
    final db = await _openDb();
    await db.transaction((transaction) async {
      await transaction.delete('cached_posts');
      final batch = transaction.batch();
      for (final post in posts) {
        batch.insert(
          'cached_posts',
          post.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  // Refresh di background tanpa memblokir UI
  Future<void> refreshPostsInBackground({Function()? onComplete}) async {
    final cached = await readCachedPosts();
    await _refreshAndNotify(cached, onComplete);
  }

  Future<void> _refreshAndNotify(
    List<Post> cached,
    Function()? onComplete,
  ) async {
    final refreshed = await _refreshPosts(cached);
    if (!refreshed || onComplete == null) return;

    try {
      onComplete();
    } catch (_) {
      // Diamkan error jika perangkat offline
    }
  }

  // Pola Cache-First
  Future<List<Post>> loadPostsCacheFirst({Function()? onRefreshDone}) async {
    final cached = await readCachedPosts();
    Timer.run(() => unawaited(_refreshAndNotify(cached, onRefreshDone)));
    return cached;
  }

  Future<bool> _refreshPosts(List<Post> cached) {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;

    final lastRefresh = _lastSuccessfulRefresh;
    if (lastRefresh != null &&
        DateTime.now().difference(lastRefresh) < _refreshInterval) {
      return Future.value(false);
    }

    final refresh = _fetchAndCache(cached);
    _refreshInFlight = refresh;
    return refresh.whenComplete(() {
      if (identical(_refreshInFlight, refresh)) {
        _refreshInFlight = null;
      }
    });
  }

  Future<bool> _fetchAndCache(List<Post> cached) async {
    try {
      final response = await _dio.get(
        'https://jsonplaceholder.typicode.com/posts',
      );
      if (response.statusCode != 200) return false;

      final List data = response.data;
      final posts = data
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
      if (!_samePosts(cached, posts)) {
        await _replacePostsInCache(posts);
      }

      _lastSuccessfulRefresh = DateTime.now();
      return true;
    } catch (_) {
      // Cache tetap tersedia jika perangkat offline.
      return false;
    }
  }

  bool _samePosts(List<Post> first, List<Post> second) {
    if (first.length != second.length) return false;

    final firstById = {for (final post in first) post.id: post};
    return second.every((post) {
      final cached = firstById[post.id];
      return cached != null &&
          cached.userId == post.userId &&
          cached.title == post.title &&
          cached.body == post.body;
    });
  }
}
