// Model Layer
// MediaItem represents a single movie or TV show in the collection.

class MediaItem {
  final int? id;
  final String title;
  final String mediaType; // 'Movie' or 'TV Show'
  final String genre;
  final int releaseYear;
  final double rating;
  final String description;
  final bool isFavorite;
  final bool isWatched;
  final String createdAt;
  final String? updatedAt;

  const MediaItem({
    this.id,
    required this.title,
    required this.mediaType,
    required this.genre,
    required this.releaseYear,
    required this.rating,
    required this.description,
    this.isFavorite = false,
    this.isWatched = false,
    required this.createdAt,
    this.updatedAt,
  });

  /// Convert a MediaItem into a Map for SQLite insertion/update.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'media_type': mediaType,
      'genre': genre,
      'release_year': releaseYear,
      'rating': rating,
      'description': description,
      'is_favorite': isFavorite ? 1 : 0,
      'is_watched': isWatched ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Create a MediaItem from a SQLite Map row.
  factory MediaItem.fromMap(Map<String, dynamic> map) {
    return MediaItem(
      id: map['id'] as int?,
      title: map['title'] as String,
      mediaType: map['media_type'] as String,
      genre: map['genre'] as String,
      releaseYear: map['release_year'] as int,
      rating: (map['rating'] as num).toDouble(),
      description: map['description'] as String,
      isFavorite: (map['is_favorite'] as int) == 1,
      isWatched: (map['is_watched'] as int) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String?,
    );
  }

  /// Return a copy of this MediaItem with optional field overrides.
  MediaItem copyWith({
    int? id,
    String? title,
    String? mediaType,
    String? genre,
    int? releaseYear,
    double? rating,
    String? description,
    bool? isFavorite,
    bool? isWatched,
    String? createdAt,
    String? updatedAt,
  }) {
    return MediaItem(
      id: id ?? this.id,
      title: title ?? this.title,
      mediaType: mediaType ?? this.mediaType,
      genre: genre ?? this.genre,
      releaseYear: releaseYear ?? this.releaseYear,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
      isWatched: isWatched ?? this.isWatched,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'MediaItem(id: $id, title: $title, type: $mediaType, genre: $genre)';
  }
}
