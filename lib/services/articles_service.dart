import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:news_portal_app/models/article.dart';

class ArticlesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get all articles (public) - with pagination
  Future<List<Article>> getArticles({int page = 1, int pageSize = 10}) async {
    try {
      print('[ArticlesService] Getting articles - page: $page, pageSize: $pageSize');
      
      // Get all articles from collection (no complex filtering for now)
      final snapshot = await _firestore
          .collection('articles')
          .limit(pageSize)
          .get();

      print('[ArticlesService] Found ${snapshot.docs.length} articles');
      
      // Filter on client side to avoid index requirement
      final articles = snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['status'] == 'published' || data['status'] == null;
          })
          .map((doc) {
            print('[ArticlesService] Article doc: ${doc.id} - ${doc.data()}');
            return Article.fromJson({...doc.data(), 'id': doc.id});
          })
          .toList()
          .cast<Article>();
      
      return articles;
    } catch (e) {
      print('[ArticlesService] Error loading articles: $e');
      return []; // Return empty list instead of throwing
    }
  }

  /// Get single article details
  Future<Article> getArticle(String id) async {
    try {
      final doc = await _firestore.collection('articles').doc(id).get();
      if (!doc.exists) {
        throw Exception('Article not found');
      }
      return Article.fromJson({...doc.data() ?? {}, 'id': doc.id});
    } catch (e) {
      rethrow;
    }
  }

  /// Get current user's articles (protected)
  Future<List<Article>> getMyArticles({int page = 1, int pageSize = 10}) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Get all articles and filter on client side
      final snapshot = await _firestore
          .collection('articles')
          .limit(pageSize * 5)
          .get();

      return snapshot.docs
          .where((doc) => doc.data()['authorId'] == userId)
          .map((doc) => Article.fromJson({...doc.data(), 'id': doc.id}))
          .toList()
          .cast<Article>();
    } catch (e) {
      rethrow;
    }
  }

  /// Create new article (protected)
  Future<Article> createArticle({
    required String title,
    required String description,
    required String content,
    String? imageUrl,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final docRef = await _firestore.collection('articles').add({
        'title': title,
        'description': description,
        'content': content,
        'imageUrl': imageUrl ?? '',
        'authorId': userId,
        'status': 'published',
        'views': 0,
        'likes': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final doc = await docRef.get();
      return Article.fromJson({...doc.data() ?? {}, 'id': doc.id});
    } catch (e) {
      rethrow;
    }
  }

  /// Update article (protected)
  Future<Article> updateArticle(
    String id, {
    required String title,
    required String description,
    required String content,
    String? imageUrl,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Verify user is the author
      final doc = await _firestore.collection('articles').doc(id).get();
      if (doc['authorId'] != userId) {
        throw Exception('You do not have permission to update this article');
      }

      await _firestore.collection('articles').doc(id).update({
        'title': title,
        'description': description,
        'content': content,
        if (imageUrl != null) 'imageUrl': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final updatedDoc = await _firestore.collection('articles').doc(id).get();
      return Article.fromJson({...updatedDoc.data() ?? {}, 'id': updatedDoc.id});
    } catch (e) {
      rethrow;
    }
  }

  /// Delete article (protected)
  Future<void> deleteArticle(String id) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Verify user is the author
      final doc = await _firestore.collection('articles').doc(id).get();
      if (doc['authorId'] != userId) {
        throw Exception('You do not have permission to delete this article');
      }

      await _firestore.collection('articles').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }

  /// Search articles by title or content
  Future<List<Article>> searchArticles(String query) async {
    try {
      // Note: For production, consider using Algolia or Meilisearch
      // This is a simple client-side search
      final snapshot = await _firestore
          .collection('articles')
          .where('status', isEqualTo: 'published')
          .get();

      return snapshot.docs
          .map((doc) => Article.fromJson({...doc.data(), 'id': doc.id}))
          .where((article) =>
              article.title.toLowerCase().contains(query.toLowerCase()) ||
              article.description.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Get trending articles
  Future<List<Article>> getTrendingArticles({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('articles')
          .where('status', isEqualTo: 'published')
          .orderBy('views', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => Article.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Increment view count
  Future<void> incrementViews(String articleId) async {
    try {
      await _firestore.collection('articles').doc(articleId).update({
        'views': FieldValue.increment(1),
      });
    } catch (e) {
      // Don't throw error if this fails
      print('Error incrementing views: $e');
    }
  }
}
