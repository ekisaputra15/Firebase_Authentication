# News Portal Flutter App - API Integration Summary

## Project Structure

```
lib/
├── main.dart                           # App entry point with Provider setup
├── models/
│   ├── user.dart                      # User model with JSON serialization
│   ├── article.dart                   # Article model with JSON serialization
│   └── comment.dart                   # Comment model with JSON serialization
├── services/
│   ├── api_service.dart               # Base HTTP client with auth & error handling
│   ├── auth_service.dart              # Authentication operations
│   ├── articles_service.dart          # Article CRUD operations
│   └── comments_service.dart          # Comment CRUD operations
└── screens/
    ├── login_screen.dart              # Login UI
    ├── articles_list_screen.dart      # Articles listing UI
    └── article_detail_screen.dart     # Article details & comments UI
```

## API Service Architecture

### ApiService (Base)
- **Responsibility**: HTTP requests, token management, error handling
- **Features**:
  - GET, POST, PUT, DELETE methods
  - Automatic Bearer token injection
  - Token storage in SharedPreferences
  - Custom exception handling (ApiException, ValidationException)

### AuthService
- **Dependency**: ApiService
- **Methods**:
  - `register()` - Create new user account
  - `login()` - Authenticate user
  - `getCurrentUser()` - Fetch current user profile
  - `refreshToken()` - Refresh authentication token
  - `logout()` - Logout and clear token
  - `isAuthenticated()` - Check if user is logged in

### ArticlesService
- **Dependency**: ApiService
- **Methods**:
  - `getArticles()` - Get all articles (paginated, public)
  - `getArticle(id)` - Get single article (public)
  - `getMyArticles()` - Get user's articles (protected)
  - `createArticle()` - Create new article (protected)
  - `updateArticle()` - Update existing article (protected)
  - `deleteArticle()` - Delete article (protected)

### CommentsService
- **Dependency**: ApiService
- **Methods**:
  - `getArticleComments()` - Get comments for article (public)
  - `addComment()` - Add comment (protected)
  - `updateComment()` - Update comment (protected)
  - `deleteComment()` - Delete comment (protected)

## Data Models

### User
```dart
{
  id: int,
  name: String,
  email: String,
  emailVerifiedAt: DateTime?,
  createdAt: DateTime,
  updatedAt: DateTime,
}
```

### Article
```dart
{
  id: int,
  userId: int,
  title: String,
  description: String,
  content: String,
  imageUrl: String?,
  createdAt: DateTime,
  updatedAt: DateTime,
  author: User?,
}
```

### Comment
```dart
{
  id: int,
  articleId: int,
  userId: int,
  content: String,
  createdAt: DateTime,
  updatedAt: DateTime,
  author: User?,
}
```

## API Endpoints Mapped

| Service | Method | Endpoint | Auth Required |
|---------|--------|----------|-----------------|
| AuthService | POST | `/auth/register` | No |
| AuthService | POST | `/auth/login` | No |
| AuthService | GET | `/auth/me` | Yes |
| AuthService | POST | `/auth/refresh` | Yes |
| AuthService | POST | `/auth/logout` | Yes |
| ArticlesService | GET | `/articles?page={page}` | No |
| ArticlesService | GET | `/articles/{id}` | No |
| ArticlesService | GET | `/my-articles?page={page}` | Yes |
| ArticlesService | POST | `/articles` | Yes |
| ArticlesService | PUT | `/articles/{id}` | Yes |
| ArticlesService | DELETE | `/articles/{id}` | Yes |
| CommentsService | GET | `/articles/{articleId}/comments?page={page}` | No |
| CommentsService | POST | `/articles/{articleId}/comments` | Yes |
| CommentsService | PUT | `/articles/{articleId}/comments/{commentId}` | Yes |
| CommentsService | DELETE | `/articles/{articleId}/comments/{commentId}` | Yes |

## Dependencies Used

- **http** (^1.1.0) - HTTP client for API requests
- **provider** (^6.0.0) - State management & dependency injection
- **shared_preferences** (^2.2.0) - Token persistence
- **intl** (^0.19.0) - Date/time formatting
- **cached_network_image** (^3.3.0) - Image caching
- **flutter_markdown** (^0.7.3) - Markdown rendering
- **connectivity_plus** (^5.0.0) - Network connectivity
- **smooth_page_indicator** (^1.1.0) - Page indicator widget
- **timeago** (^3.6.0) - Human-readable timestamps

## Configuration

### Base API URL
```dart
const String baseUrl = 'http://localhost:8000/api';
```

### Authentication Storage
- **Key**: `auth_token`
- **Storage**: SharedPreferences
- **Header Format**: `Authorization: Bearer {token}`

## Error Handling

### Handled HTTP Status Codes
- **200/201**: Success
- **400**: Bad Request (ApiException)
- **401**: Unauthorized (ApiException)
- **403**: Forbidden (ApiException)
- **404**: Not Found (ApiException)
- **422**: Validation Failed (ValidationException)
- **500**: Server Error (ApiException)

### Exception Types
```dart
class ApiException implements Exception {
  final String message;
}

class ValidationException implements Exception {
  final dynamic errors; // Can be Map, List, or String
}
```

## Usage Example: Complete Login & Fetch Articles Flow

```dart
// 1. Login
final authService = context.read<AuthService>();
await authService.login(email: 'user@example.com', password: 'password');

// 2. Check authentication
final isAuth = await authService.isAuthenticated(); // true

// 3. Fetch articles
final articlesService = context.read<ArticlesService>();
final articles = await articlesService.getArticles();

// 4. Get user's articles
final myArticles = await articlesService.getMyArticles();

// 5. Get article details
final article = await articlesService.getArticle(1);

// 6. Get comments
final commentsService = context.read<CommentsService>();
final comments = await commentsService.getArticleComments(1);

// 7. Add comment
final newComment = await commentsService.addComment(1, content: 'Great article!');

// 8. Logout
await authService.logout(); // Token is cleared
```

## Next Steps

1. **Add Route Navigation**: Set up named routes for screens
2. **Add State Management**: Consider using ChangeNotifier or Riverpod
3. **Add Image Upload**: Handle article image uploads
4. **Add Search**: Implement article search functionality
5. **Add Pagination**: Handle pagination for large lists
6. **Add Offline Support**: Cache articles locally
7. **Add Unit Tests**: Test API services and models
8. **Add Error Tracking**: Integrate Sentry or similar

## Testing Checklist

- [ ] Test login/register flow
- [ ] Test token refresh on 401
- [ ] Test article listing and pagination
- [ ] Test article creation (protected)
- [ ] Test article update/delete (protected)
- [ ] Test comment operations
- [ ] Test error handling (network error, validation error, etc.)
- [ ] Test token persistence (app restart)
- [ ] Test logout clears token

## Common Error Scenarios

### Scenario: 401 Unauthorized
**Cause**: Token expired or invalid
**Solution**: Implement token refresh in interceptor
```dart
Future<dynamic> _handleResponse(http.Response response) {
  if (response.statusCode == 401) {
    // Refresh token and retry
    return refreshToken().then((_) => _retryRequest());
  }
  // ... handle other cases
}
```

### Scenario: Network Connection Error
**Cause**: Backend not running or network unreachable
**Solution**: Check base URL and add retry logic

### Scenario: 422 Validation Error
**Cause**: Invalid request data
**Solution**: Display validation errors to user
```dart
try {
  await authService.register(...);
} on ValidationException catch (e) {
  // e.errors contains validation messages
  showValidationErrors(e.errors);
}
```

## Documentation References

- **Full API Guide**: See `API_INTEGRATION_GUIDE.md`
- **Example Screens**: See `lib/screens/` directory
- **Model Definitions**: See `lib/models/` directory
- **Service Implementations**: See `lib/services/` directory
