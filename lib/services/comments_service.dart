import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:news_portal_app/models/comment.dart';

class CommentsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get comments for an article (public)
  Future<List<Comment>> getArticleComments(String articleId, {int page = 1, int pageSize = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('articles')
          .doc(articleId)
          .collection('comments')
          .limit(pageSize)
          .get();

      return snapshot.docs
          .map((doc) => Comment.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      print('[CommentsService] Error loading comments: $e');
      return []; // Return empty list instead of throwing
    }
  }

  /// Get comment count for article
  Future<int> getCommentCount(String articleId) async {
    try {
      final snapshot = await _firestore
          .collection('articles')
          .doc(articleId)
          .collection('comments')
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Add comment to article (protected)
  Future<Comment> addComment(
    String articleId, {
    required String content,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final userData = await _firestore.collection('users').doc(userId).get();
      
      final docRef = await _firestore
          .collection('articles')
          .doc(articleId)
          .collection('comments')
          .add({
        'content': content,
        'userId': userId,
        'userName': userData['name'] ?? 'Anonymous',
        'userEmail': userData['email'] ?? '',
        'likes': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Increment comment count on article
      await _firestore.collection('articles').doc(articleId).update({
        'commentCount': FieldValue.increment(1),
      });

      final doc = await docRef.get();
      return Comment.fromJson({...doc.data() ?? {}, 'id': doc.id});
    } catch (e) {
      rethrow;
    }
  }

  /// Update comment (protected)
  Future<Comment> updateComment(
    String articleId,
    String commentId, {
    required String content,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Verify user is the comment author
      final doc = await _firestore
          .collection('articles')
          .doc(articleId)
          .collection('comments')
          .doc(commentId)
          .get();
      
      if (doc['userId'] != userId) {
        throw Exception('You do not have permission to update this comment');
      }

      await _firestore
          .collection('articles')
          .doc(articleId)
          .collection('comments')
          .doc(commentId)
          .update({
        'content': content,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final updatedDoc = await _firestore
          .collection('articles')
          .doc(articleId)
          .collection('comments')
          .doc(commentId)
          .get();
      
      return Comment.fromJson({...updatedDoc.data() ?? {}, 'id': updatedDoc.id});
    } catch (e) {
      rethrow;
    }
  }

  /// Delete comment (protected)
  Future<void> deleteComment(String articleId, String commentId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Verify user is the comment author
      final doc = await _firestore
          .collection('articles')
          .doc(articleId)
          .collection('comments')
          .doc(commentId)
          .get();
      
      if (doc['userId'] != userId) {
        throw Exception('You do not have permission to delete this comment');
      }

      await _firestore
          .collection('articles')
          .doc(articleId)
          .collection('comments')
          .doc(commentId)
          .delete();

      // Decrement comment count on article
      await _firestore.collection('articles').doc(articleId).update({
        'commentCount': FieldValue.increment(-1),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Like comment
  Future<void> likeComment(String articleId, String commentId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      await _firestore
          .collection('articles')
          .doc(articleId)
          .collection('comments')
          .doc(commentId)
          .update({
        'likes': FieldValue.increment(1),
      });
    } catch (e) {
      // Don't throw error if like fails
      print('Error liking comment: $e');
    }
  }
}
