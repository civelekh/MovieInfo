// DAO Layer
// MediaDao contains ALL SQL queries. No SQL lives outside this file.

import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/media_item.dart';

class MediaDao {
  final DatabaseHelper _dbHelper;

  MediaDao({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<Database> get _db async => _dbHelper.database;

  // ── INSERT ──────────────────────────────────────────────────────────────────

  /// Insert a new media item and return its generated id.
  Future<int> insertMedia(MediaItem item) async {
    final db = await _db;
    final map = item.toMap()..remove('id'); // let SQLite auto-generate id
    return await db.insert('media_items', map);
  }

  // ── READ ────────────────────────────────────────────────────────────────────

  /// Retrieve every media item ordered by creation date descending.
  Future<List<Map<String, dynamic>>> getAllMedia() async {
    final db = await _db;
    return await db.query('media_items', orderBy: 'created_at DESC');
  }

  /// Retrieve a single media item by its primary key.
  Future<Map<String, dynamic>?> getMediaById(int id) async {
    final db = await _db;
    final results = await db.query(
      'media_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  /// Return only movies (media_type = 'Movie').
  Future<List<Map<String, dynamic>>> getMovies() async {
    final db = await _db;
    return await db.query(
      'media_items',
      where: 'media_type = ?',
      whereArgs: ['Movie'],
      orderBy: 'created_at DESC',
    );
  }

  /// Return only TV shows (media_type = 'TV Show').
  Future<List<Map<String, dynamic>>> getTvShows() async {
    final db = await _db;
    return await db.query(
      'media_items',
      where: 'media_type = ?',
      whereArgs: ['TV Show'],
      orderBy: 'created_at DESC',
    );
  }

  /// Return items marked as favorite.
  Future<List<Map<String, dynamic>>> getFavorites() async {
    final db = await _db;
    return await db.query(
      'media_items',
      where: 'is_favorite = 1',
      orderBy: 'created_at DESC',
    );
  }

  /// Return items marked as watched.
  Future<List<Map<String, dynamic>>> getWatchedMedia() async {
    final db = await _db;
    return await db.query(
      'media_items',
      where: 'is_watched = 1',
      orderBy: 'created_at DESC',
    );
  }

  /// Full-text search across title, genre, and description.
  Future<List<Map<String, dynamic>>> searchMedia(String query) async {
    final db = await _db;
    final pattern = '%$query%';
    return await db.query(
      'media_items',
      where: 'title LIKE ? OR genre LIKE ? OR description LIKE ?',
      whereArgs: [pattern, pattern, pattern],
      orderBy: 'created_at DESC',
    );
  }

  // ── UPDATE ──────────────────────────────────────────────────────────────────

  /// Update an existing media item. Returns number of rows affected.
  Future<int> updateMedia(MediaItem item) async {
    final db = await _db;
    return await db.update(
      'media_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  // ── DELETE ──────────────────────────────────────────────────────────────────

  /// Delete a media item by id. Returns number of rows deleted.
  Future<int> deleteMedia(int id) async {
    final db = await _db;
    return await db.delete(
      'media_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
