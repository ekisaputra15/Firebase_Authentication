# News Portal Flutter App - API Integration Guide

## Overview

Your Flutter app is now fully integrated with the Laravel backend API. This guide covers all available services and how to use them.

## Architecture

- **`ApiService`**: Base HTTP client with authentication and error handling
- **`AuthService`**: Handles user authentication (login, register, logout, token refresh)
- **`ArticlesService`**: Manages article CRUD operations
- **`CommentsService`**: Manages comment CRUD operations
- **Models**: `User`, `Article`, `Comment` with JSON serialization

## Services Setup

All services are provided via the `Provider` package. Access them in your widgets using `context.read<ServiceName>()`.

### Base Configuration

- **Base URL**: `http://localhost:8000/api`
- **Authentication**: Bearer token stored in `SharedPreferences`
- **Token Key**: `auth_token`

---

## Authentication Service

### Register New User

```dart
final authService = context.read<AuthService>();

try {
  final response = await authService.register(
    name: 'John Doe',
    email: 'john@example.com',
    password: 'password123',
  );
  print('User registered: ${response['message']}');
  // Token is automatically saved
} catch (e) {
  print('Registration failed: $e');
}
```

### Login

```dart
try {
  final response = await authService.login(
    email: 'john@example.com',
    password: 'password123',
  );
  print('Login successful');
  // Token is automatically saved
} catch (e) {
  print('Login failed: $e');
}
```

### Get Current User Profile

```dart
try {
  final user = await authService.getCurrentUser();
  print('Current user: ${user.name}');
} catch (e) {
  print('Failed to fetch user: $e');
}
```

### Refresh Authentication Token

```dart
try {
  final newToken = await authService.refreshToken();
  print('Token refreshed');
} catch (e) {
  print('Token refresh failed: $e');
}
```

### Logout

```dart
try {
  await authService.logout();
  print('Logged out successfully');
  // Token is automatically cleared
} catch (e) {
  print('Logout failed: $e');
  // Token is still cleared
}
```

### Check Authentication Status

```dart
final isAuthenticated = await authService.isAuthenticated();
if (isAuthenticated) {
  print('User is logged in');
} else {
  print('User is not logged in');
}
```

---

## Articles Service

### Get All Articles

```dart
final articlesService = context.read<ArticlesService>();

try {
  final articles = await articlesService.getArticles(page: 1);
  for (var article in articles) {
    print('${article.title} by ${article.author?.name}');
  }
} catch (e) {
  print('Failed to fetch articles: $e');
}
```

### Get Single Article

```dart
try {
  final article = await articlesService.getArticle(1);
  print('Article: ${article.title}');
  print('Content: ${article.content}');
  print('Author: ${article.author?.name}');
} catch (e) {
  print('Failed to fetch article: $e');
}
```

### Get Current User's Articles

```dart
try {
  final myArticles = await articlesService.getMyArticles(page: 1);
  print('You have ${myArticles.length} articles');
} catch (e) {
  print('Failed to fetch your articles: $e');
}
```

### Create New Article (Requires Authentication)

```dart
try {
  final article = await articlesService.createArticle(
    title: 'Breaking News',
    description: 'This is a breaking news article',
    content: 'Full article content here...',
    imageUrl: 'https://example.com/image.jpg',
  );
  print('Article created with ID: ${article.id}');
} catch (e) {
  print('Failed to create article: $e');
}
```

### Update Article (Requires Authentication)

```dart
try {
  final updated = await articlesService.updateArticle(
    1, // Article ID
    title: 'Updated Title',
    description: 'Updated description',
    content: 'Updated content...',
    imageUrl: 'https://example.com/new-image.jpg',
  );
  print('Article updated: ${updated.title}');
} catch (e) {
  print('Failed to update article: $e');
}
```

### Delete Article (Requires Authentication)

```dart
try {
  await articlesService.deleteArticle(1);
  print('Article deleted successfully');
} catch (e) {
  print('Failed to delete article: $e');
}
```

---

## Comments Service

### Get Article Comments

```dart
final commentsService = context.read<CommentsService>();

try {
  final comments = await commentsService.getArticleComments(articleId: 1, page: 1);
  for (var comment in comments) {
    print('${comment.author?.name}: ${comment.content}');
  }
} catch (e) {
  print('Failed to fetch comments: $e');
}
```

### Add Comment (Requires Authentication)

```dart
try {
  final comment = await commentsService.addComment(
    1, // Article ID
    content: 'Great article!',
  );
  print('Comment added with ID: ${comment.id}');
} catch (e) {
  print('Failed to add comment: $e');
}
```

### Update Comment (Requires Authentication)

```dart
try {
  final updated = await commentsService.updateComment(
    1, // Article ID
    5, // Comment ID
    content: 'Updated comment text',
  );
  print('Comment updated: ${updated.content}');
} catch (e) {
  print('Failed to update comment: $e');
}
```

### Delete Comment (Requires Authentication)

```dart
try {
  await commentsService.deleteComment(1, 5); // Article ID, Comment ID
  print('Comment deleted successfully');
} catch (e) {
  print('Failed to delete comment: $e');
}
```

---

## Error Handling

The API service provides detailed error information through custom exceptions:

### ApiException

```dart
try {
  await articlesService.getArticles();
} on ApiException catch (e) {
  print('API Error: ${e.message}');
  // Handles HTTP errors (400, 401, 403, 404, 500, etc.)
}
```

### ValidationException

```dart
try {
  await authService.register(
    name: '',
    email: 'invalid-email',
    password: 'short',
  );
} on ValidationException catch (e) {
  print('Validation Errors: ${e.errors}');
  // e.errors contains detailed validation messages from the server
}
```

### Generic Exception Handling

```dart
try {
  await articlesService.getArticles();
} catch (e) {
  if (e is ApiException) {
    print('API Error: ${e.message}');
  } else if (e is ValidationException) {
    print('Validation Error: ${e.errors}');
  } else {
    print('Unknown error: $e');
  }
}
```

---

## Using in Widgets

### Example: Articles List Screen

```dart
class ArticlesScreen extends StatefulWidget {
  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  late Future<List<Article>> _articles;

  @override
  void initState() {
    super.initState();
    final articlesService = context.read<ArticlesService>();
    _articles = articlesService.getArticles();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Article>>(
      future: _articles,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final articles = snapshot.data ?? [];
        return ListView.builder(
          itemCount: articles.length,
          itemBuilder: (context, index) {
            final article = articles[index];
            return ListTile(
              title: Text(article.title),
              subtitle: Text(article.description),
              onTap: () {
                // Navigate to article detail
              },
            );
          },
        );
      },
    );
  }
}
```

### Example: Login Screen

```dart
class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () async {
                      setState(() => _isLoading = true);
                      try {
                        await authService.login(
                          email: _emailController.text,
                          password: _passwordController.text,
                        );
                        if (mounted) {
                          Navigator.of(context).pushReplacementNamed('/home');
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      } finally {
                        if (mounted) {
                          setState(() => _isLoading = false);
                        }
                      }
                    },
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
```

---

## Token Management

Tokens are automatically managed by the `ApiService`:

- **Saved after login/register**: Stored in `SharedPreferences`
- **Used for protected endpoints**: Automatically added to request headers
- **Cleared on logout**: Removed from `SharedPreferences`

### Manual Token Operations

```dart
final apiService = context.read<ApiService>();

// Get token
final token = await apiService.getToken();

// Save token
await apiService.saveToken('your-token-here');

// Clear token
await apiService.clearToken();
```

---

## Best Practices

1. **Always wrap API calls in try-catch**: Handle both `ApiException` and `ValidationException`
2. **Use FutureBuilder or StreamBuilder**: For loading states and error handling in UI
3. **Check authentication before protected operations**: Use `authService.isAuthenticated()`
4. **Handle token expiration**: Implement refresh token logic in your app
5. **Show user-friendly error messages**: Don't display raw error messages
6. **Test with real data**: Set up your Laravel backend before full integration

---

## Common Issues

### 401 Unauthorized
- Token has expired or is invalid
- Solution: Refresh token using `authService.refreshToken()`

### 422 Validation Error
- Request data doesn't meet server validation rules
- Check `ValidationException.errors` for details

### Network Connection Error
- Backend server is not running
- Check base URL: `http://localhost:8000/api`
- Verify Flutter app can reach the backend

### CORS Issues (Web)
- Configure CORS on Laravel backend
- In Flutter app, add headers: `Accept: application/json`
