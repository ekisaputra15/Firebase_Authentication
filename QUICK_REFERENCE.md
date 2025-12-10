# Quick Reference - Code Snippets

## 1. Access Services in Widgets

```dart
// Read service (one-time access)
final authService = context.read<AuthService>();
final articlesService = context.read<ArticlesService>();

// Watch service (reactive, rebuilds on changes)
final authService = context.watch<AuthService>();
```

## 2. Login Flow

```dart
Future<void> login() async {
  try {
    final authService = context.read<AuthService>();
    await authService.login(
      email: 'user@example.com',
      password: 'password123',
    );
    // Navigate to home
    Navigator.of(context).pushReplacementNamed('/home');
  } on ApiException catch (e) {
    showErrorSnackbar(context, e.message);
  } on ValidationException catch (e) {
    showValidationErrors(context, e.errors);
  }
}
```

## 3. Fetch Articles with FutureBuilder

```dart
FutureBuilder<List<Article>>(
  future: context.read<ArticlesService>().getArticles(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const CircularProgressIndicator();
    }
    
    if (snapshot.hasError) {
      return Text('Error: ${snapshot.error}');
    }
    
    final articles = snapshot.data ?? [];
    return ListView.builder(
      itemCount: articles.length,
      itemBuilder: (context, index) => ArticleCard(articles[index]),
    );
  },
)
```

## 4. Create Article

```dart
Future<void> createArticle() async {
  try {
    final article = await context.read<ArticlesService>().createArticle(
      title: 'My Article',
      description: 'Short description',
      content: 'Full content here',
      imageUrl: 'https://example.com/image.jpg',
    );
    
    showSuccessSnackbar(context, 'Article created!');
    // Navigate to article detail
    Navigator.of(context).pushNamed('/article/${article.id}');
  } catch (e) {
    showErrorSnackbar(context, 'Failed to create article: $e');
  }
}
```

## 5. Add Comment

```dart
Future<void> addComment(int articleId, String content) async {
  try {
    final comment = await context.read<CommentsService>().addComment(
      articleId,
      content: content,
    );
    
    setState(() {
      // Update comments list
      _comments.add(comment);
    });
    
    showSuccessSnackbar(context, 'Comment posted!');
  } catch (e) {
    showErrorSnackbar(context, 'Failed to post comment: $e');
  }
}
```

## 6. Check Authentication Status

```dart
Widget build(BuildContext context) {
  return FutureBuilder<bool>(
    future: context.read<AuthService>().isAuthenticated(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const SplashScreen();
      }
      
      final isAuth = snapshot.data ?? false;
      return isAuth ? const HomeScreen() : const LoginScreen();
    },
  );
}
```

## 7. Custom Hook for API Calls

```dart
// In a separate file like utils/api_utils.dart
Future<T> safeApiCall<T>(
  BuildContext context,
  Future<T> Function() apiCall, {
  String? loadingMessage,
  String? successMessage,
  String? errorMessage,
}) async {
  try {
    // Show loading
    if (loadingMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loadingMessage)),
      );
    }
    
    final result = await apiCall();
    
    // Show success
    if (successMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    }
    
    return result;
  } catch (e) {
    // Show error
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage ?? 'Error: $e')),
    );
    rethrow;
  }
}

// Usage
await safeApiCall(
  context,
  () => articlesService.createArticle(...),
  loadingMessage: 'Creating article...',
  successMessage: 'Article created!',
);
```

## 8. Generic List Screen with Pagination

```dart
class PaginatedListScreen<T> extends StatefulWidget {
  final Future<List<T>> Function(int page) fetch;
  final Widget Function(T item) builder;

  const PaginatedListScreen({
    required this.fetch,
    required this.builder,
  });

  @override
  State<PaginatedListScreen<T>> createState() => _PaginatedListScreenState<T>();
}

class _PaginatedListScreenState<T> extends State<PaginatedListScreen<T>> {
  int _page = 1;
  late Future<List<T>> _items;

  @override
  void initState() {
    super.initState();
    _items = widget.fetch(_page);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: _items,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final items = snapshot.data ?? [];
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) => widget.builder(items[index]),
        );
      },
    );
  }
}
```

## 9. Logout and Navigate to Login

```dart
Future<void> logout() async {
  try {
    await context.read<AuthService>().logout();
    
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    }
  } catch (e) {
    showErrorSnackbar(context, 'Logout failed: $e');
  }
}
```

## 10. Error Handling Utility

```dart
void showErrorSnackbar(BuildContext context, dynamic error) {
  String message = 'An error occurred';
  
  if (error is ApiException) {
    message = error.message;
  } else if (error is ValidationException) {
    message = 'Validation error: ${error.errors}';
  } else if (error is SocketException) {
    message = 'Network error: No internet connection';
  } else {
    message = error.toString();
  }
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
      duration: const Duration(seconds: 4),
    ),
  );
}

void showSuccessSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.green,
      duration: const Duration(seconds: 2),
    ),
  );
}
```

## 11. Update Article

```dart
Future<void> updateArticle(int articleId) async {
  try {
    final updated = await context.read<ArticlesService>().updateArticle(
      articleId,
      title: titleController.text,
      description: descriptionController.text,
      content: contentController.text,
      imageUrl: imageUrlController.text,
    );
    
    showSuccessSnackbar(context, 'Article updated!');
    Navigator.pop(context);
  } on ValidationException catch (e) {
    showValidationErrors(context, e.errors);
  } catch (e) {
    showErrorSnackbar(context, 'Failed to update: $e');
  }
}
```

## 12. Delete Article with Confirmation

```dart
Future<void> deleteArticle(int articleId) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete Article'),
      content: const Text('Are you sure you want to delete this article?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed ?? false) {
    try {
      await context.read<ArticlesService>().deleteArticle(articleId);
      showSuccessSnackbar(context, 'Article deleted!');
      Navigator.pop(context);
    } catch (e) {
      showErrorSnackbar(context, 'Failed to delete: $e');
    }
  }
}
```

## 13. Get Current User Info

```dart
FutureBuilder<User>(
  future: context.read<AuthService>().getCurrentUser(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const CircularProgressIndicator();
    }

    if (snapshot.hasError) {
      return Text('Error: ${snapshot.error}');
    }

    final user = snapshot.data!;
    return Column(
      children: [
        Text('Welcome, ${user.name}!'),
        Text('Email: ${user.email}'),
      ],
    );
  },
)
```

## 14. Manual Token Management

```dart
// Get current token
final token = await context.read<ApiService>().getToken();
print('Current token: $token');

// Manually save token (usually not needed)
await context.read<ApiService>().saveToken('new-token-here');

// Clear token (call this on logout)
await context.read<ApiService>().clearToken();
```

## 15. Refresh Token on 401

```dart
// Add this to your widget
Future<void> _ensureAuthenticated() async {
  final authService = context.read<AuthService>();
  try {
    // Try to get current user
    await authService.getCurrentUser();
  } catch (e) {
    if (e is ApiException && e.message.contains('Unauthorized')) {
      // Try to refresh token
      try {
        await authService.refreshToken();
      } catch (_) {
        // Refresh failed, logout
        await authService.logout();
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      }
    }
  }
}
```
