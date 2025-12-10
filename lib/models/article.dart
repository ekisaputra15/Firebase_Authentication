import 'user.dart';

class Article {
  final String id;                    // Changed from int - Firestore doc ID
  final String authorId;              // Changed from userId, now Firebase UID
  final String title;
  final String description;
  final String content;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User? author;
  final int views;
  final int likes;

  Article({
    required this.id,
    required this.authorId,
    required this.title,
    required this.description,
    required this.content,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.author,
    this.views = 0,
    this.likes = 0,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    // Handle both Firebase Timestamp and DateTime formats
    DateTime _parseDateTime(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is DateTime) return value;
      if (value is String) return DateTime.parse(value);
      // Firebase Timestamp format
      if (value is Map && value.containsKey('_seconds')) {
        return DateTime.fromMillisecondsSinceEpoch(
          value['_seconds'] * 1000,
        );
      }
      return DateTime.now();
    }

    return Article(
      id: json['id'] ?? json['documentId'] ?? '',
      authorId: json['authorId'] ?? json['user_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      content: json['content'] ?? '',
      imageUrl: json['imageUrl'] ?? json['image_url'],
      createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
      updatedAt: _parseDateTime(json['updatedAt'] ?? json['updated_at']),
      author: json['author'] != null ? User.fromJson(json['author']) : null,
      views: json['views'] ?? 0,
      likes: json['likes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorId': authorId,
      'title': title,
      'description': description,
      'content': content,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      if (author != null) 'author': author!.toJson(),
      'views': views,
      'likes': likes,
    };
  }

  Article copyWith({
    String? id,
    String? authorId,
    String? title,
    String? description,
    String? content,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    User? author,
    int? views,
    int? likes,
  }) {
    return Article(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      author: author ?? this.author,
      views: views ?? this.views,
      likes: likes ?? this.likes,
    );
  }

  @override
  String toString() => 'Article(id: $id, title: $title, authorId: $authorId)';
}
