import 'user.dart';

class Comment {
  final String id;                    // Changed from int - Firestore doc ID
  final String articleId;             // Changed from int - Firestore doc ID
  final String userId;                // Changed from int - Firebase UID
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User? author;
  final String userName;
  final String userEmail;
  final int likes;

  Comment({
    required this.id,
    required this.articleId,
    required this.userId,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.author,
    this.userName = '',
    this.userEmail = '',
    this.likes = 0,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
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

    return Comment(
      id: json['id'] ?? json['documentId'] ?? '',
      articleId: json['articleId'] ?? json['article_id'] ?? '',
      userId: json['userId'] ?? json['user_id'] ?? '',
      content: json['content'] ?? '',
      createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
      updatedAt: _parseDateTime(json['updatedAt'] ?? json['updated_at']),
      author: json['author'] != null ? User.fromJson(json['author']) : null,
      userName: json['userName'] ?? json['user_name'] ?? '',
      userEmail: json['userEmail'] ?? json['user_email'] ?? '',
      likes: json['likes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'articleId': articleId,
      'userId': userId,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      if (author != null) 'author': author!.toJson(),
      'userName': userName,
      'userEmail': userEmail,
      'likes': likes,
    };
  }

  Comment copyWith({
    String? id,
    String? articleId,
    String? userId,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    User? author,
    String? userName,
    String? userEmail,
    int? likes,
  }) {
    return Comment(
      id: id ?? this.id,
      articleId: articleId ?? this.articleId,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      author: author ?? this.author,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      likes: likes ?? this.likes,
    );
  }

  @override
  String toString() => 'Comment(id: $id, userId: $userId, articleId: $articleId)';
}
