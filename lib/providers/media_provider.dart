// State Management Layer
// MediaProvider is the single ChangeNotifier used by the UI.
// It manages all state: list, loading, error, search, and filter.
// The UI never calls the DAO or Repository directly.

import 'package:flutter/foundation.dart';
import '../models/media_item.dart';
import '../repositories/media_repository.dart';

class MediaProvider extends ChangeNotifier {
  final MediaRepository _repository;

  MediaProvider({MediaRepository? repository})
      : _repository = repository ?? MediaRepository();

  // ── State ────────────────────────────────────────────────────────────────────

  List<MediaItem> _allItems = [];
  List<MediaItem> _displayedItems = [];

  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filterGenre = 'All';
  String _currentType = 'all'; // 'all' | 'Movie' | 'TV Show' | 'favorites'

  // ── Getters ──────────────────────────────────────────────────────────────────

  List<MediaItem> get displayedItems => _displayedItems;
  List<MediaItem> get allItems => _allItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get filterGenre => _filterGenre;

  // Derived counts (always from full list for accuracy on stats screen)
  int get totalMovies => _allItems.where((i) => i.mediaType == 'Movie').length;
  int get totalTvShows =>
      _allItems.where((i) => i.mediaType == 'TV Show').length;
  int get totalFavorites => _allItems.where((i) => i.isFavorite).length;
  int get totalWatched => _allItems.where((i) => i.isWatched).length;
  int get totalUnwatched => _allItems.where((i) => !i.isWatched).length;

  List<String> get availableGenres {
    final genres = _allItems.map((i) => i.genre).toSet().toList()..sort();
    return ['All', ...genres];
  }

  // ── Load helpers ─────────────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // ── Public load methods ───────────────────────────────────────────────────────

  Future<void> loadAll() async {
    _currentType = 'all';
    _setLoading(true);
    _setError(null);
    try {
      _allItems = await _repository.fetchAllMedia();
      _applyFilters();
    } catch (e) {
      _setError('Failed to load media: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMovies() async {
    _currentType = 'Movie';
    _setLoading(true);
    _setError(null);
    try {
      _allItems = await _repository.fetchAllMedia(); // keep stats accurate
      _applyFilters();
    } catch (e) {
      _setError('Failed to load movies: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadTvShows() async {
    _currentType = 'TV Show';
    _setLoading(true);
    _setError(null);
    try {
      _allItems = await _repository.fetchAllMedia();
      _applyFilters();
    } catch (e) {
      _setError('Failed to load TV shows: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadFavorites() async {
    _currentType = 'favorites';
    _setLoading(true);
    _setError(null);
    try {
      _allItems = await _repository.fetchAllMedia();
      _applyFilters();
    } catch (e) {
      _setError('Failed to load favorites: $e');
    } finally {
      _setLoading(false);
    }
  }

  // ── Filter / search ──────────────────────────────────────────────────────────

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setFilterGenre(String genre) {
    _filterGenre = genre;
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterGenre = 'All';
    _applyFilters();
  }

  void _applyFilters() {
    List<MediaItem> filtered = List.from(_allItems);

    // Type filter
    if (_currentType == 'Movie') {
      filtered = filtered.where((i) => i.mediaType == 'Movie').toList();
    } else if (_currentType == 'TV Show') {
      filtered = filtered.where((i) => i.mediaType == 'TV Show').toList();
    } else if (_currentType == 'favorites') {
      filtered = filtered.where((i) => i.isFavorite).toList();
    }

    // Genre filter
    if (_filterGenre != 'All') {
      filtered = filtered.where((i) => i.genre == _filterGenre).toList();
    }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered
          .where((i) =>
              i.title.toLowerCase().contains(q) ||
              i.genre.toLowerCase().contains(q) ||
              i.description.toLowerCase().contains(q))
          .toList();
    }

    _displayedItems = filtered;
    notifyListeners();
  }

  // ── CRUD operations ───────────────────────────────────────────────────────────

  Future<bool> addMedia(MediaItem item) async {
    try {
      await _repository.addMedia(item);
      await _refreshAll();
      return true;
    } catch (e) {
      _setError('Failed to add: $e');
      return false;
    }
  }

  Future<bool> editMedia(MediaItem item) async {
    try {
      await _repository.editMedia(item);
      await _refreshAll();
      return true;
    } catch (e) {
      _setError('Failed to update: $e');
      return false;
    }
  }

  Future<bool> removeMedia(int id) async {
    try {
      await _repository.removeMedia(id);
      await _refreshAll();
      return true;
    } catch (e) {
      _setError('Failed to delete: $e');
      return false;
    }
  }

  Future<bool> toggleFavorite(MediaItem item) async {
    final updated = item.copyWith(
      isFavorite: !item.isFavorite,
      updatedAt: DateTime.now().toIso8601String(),
    );
    return await editMedia(updated);
  }

  Future<bool> toggleWatched(MediaItem item) async {
    final updated = item.copyWith(
      isWatched: !item.isWatched,
      updatedAt: DateTime.now().toIso8601String(),
    );
    return await editMedia(updated);
  }

  Future<void> _refreshAll() async {
    _allItems = await _repository.fetchAllMedia();
    _applyFilters();
  }
}
