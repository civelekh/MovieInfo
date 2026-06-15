// Repository Layer
// MediaRepository bridges the DAO and the Provider.
// It converts raw Map rows into typed MediaItem objects.

import '../dao/media_dao.dart';
import '../models/media_item.dart';

class MediaRepository {
  final MediaDao _dao;

  MediaRepository({MediaDao? dao}) : _dao = dao ?? MediaDao();

  // ── Helpers ─────────────────────────────────────────────────────────────────

  List<MediaItem> _toList(List<Map<String, dynamic>> rows) =>
      rows.map(MediaItem.fromMap).toList();

  // ── Fetch all / by id ───────────────────────────────────────────────────────

  Future<List<MediaItem>> fetchAllMedia() async {
    final rows = await _dao.getAllMedia();
    return _toList(rows);
  }

  Future<MediaItem?> fetchMediaById(int id) async {
    final row = await _dao.getMediaById(id);
    return row != null ? MediaItem.fromMap(row) : null;
  }

  // ── Filtered lists ──────────────────────────────────────────────────────────

  Future<List<MediaItem>> fetchMovies() async {
    final rows = await _dao.getMovies();
    return _toList(rows);
  }

  Future<List<MediaItem>> fetchTvShows() async {
    final rows = await _dao.getTvShows();
    return _toList(rows);
  }

  Future<List<MediaItem>> fetchFavorites() async {
    final rows = await _dao.getFavorites();
    return _toList(rows);
  }

  Future<List<MediaItem>> fetchWatchedMedia() async {
    final rows = await _dao.getWatchedMedia();
    return _toList(rows);
  }

  Future<List<MediaItem>> searchMedia(String query) async {
    final rows = await _dao.searchMedia(query);
    return _toList(rows);
  }

  // ── CRUD mutations ──────────────────────────────────────────────────────────

  Future<int> addMedia(MediaItem item) async {
    return await _dao.insertMedia(item);
  }

  Future<int> editMedia(MediaItem item) async {
    return await _dao.updateMedia(item);
  }

  Future<int> removeMedia(int id) async {
    return await _dao.deleteMedia(id);
  }
}
