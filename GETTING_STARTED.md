# 🚀 Getting Started - 5 Minute Quick Start

## ✅ What You Have

Your Flutter app now has:
- ✅ Complete API service layer (4 services)
- ✅ Data models (3 models)
- ✅ Example screens (3 screens)
- ✅ Comprehensive documentation (5 guides)

**Total: 15 API endpoints ready to use**

## ⚡ 5 Minute Setup

### Step 1: Verify Dependencies (1 min)
Your `pubspec.yaml` already has all required packages:
```yaml
dependencies:
  http: ^1.1.0
  provider: ^6.0.0
  shared_preferences: ^2.2.0
```

If needed, run:
```bash
flutter pub get
```

### Step 2: Access Services (1 min)
Services are automatically available in any widget:
```dart
final authService = context.read<AuthService>();
final articlesService = context.read<ArticlesService>();
final commentsService = context.read<CommentsService>();
```

### Step 3: Use in Your Code (1 min)

**Login:**
```dart
await authService.login(
  email: 'user@example.com',
  password: 'password123',
);
```

**Fetch Articles:**
```dart
final articles = await articlesService.getArticles();
```

**Add Comment:**
```dart
final comment = await commentsService.addComment(
  articleId: 1,
  content: 'Great article!',
);
```

### Step 4: Copy Example Screens (1 min)
Three ready-to-use screens in `lib/screens/`:
- `LoginScreen` - Login form
- `ArticlesListScreen` - Article list
- `ArticleDetailScreen` - Article detail + comments

### Step 5: Start Building (1 min)
You're ready! Start building your UI with the services.

## 📖 Documentation

- **For overview**: Read `README_API_INTEGRATION.md`
- **For code snippets**: Check `QUICK_REFERENCE.md`
- **For complete reference**: Read `API_INTEGRATION_GUIDE.md`
- **For navigation**: Use `DOCUMENTATION_INDEX.md`

## 🔧 Configuration

### Backend URL
Located in `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://localhost:8000/api';
```

Update this if your backend is on a different URL.

## 🎯 First Steps

### 1. Test Login
```dart
try {
  await authService.login(
    email: 'test@example.com',
    password: 'password',
  );
  print('✅ Login successful!');
} catch (e) {
  print('❌ Login failed: $e');
}
```

### 2. Test Article Fetch
```dart
try {
  final articles = await articlesService.getArticles();
  print('✅ Found ${articles.length} articles');
} catch (e) {
  print('❌ Failed to fetch: $e');
}
```

### 3. Test Protected Operation
```dart
try {
  final article = await articlesService.createArticle(
    title: 'Test Article',
    description: 'Test description',
    content: 'Test content',
  );
  print('✅ Article created: ${article.title}');
} catch (e) {
  print('❌ Failed: $e');
}
```

## 💡 Common Tasks

### Display Articles in UI
```dart
FutureBuilder<List<Article>>(
  future: articlesService.getArticles(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const CircularProgressIndicator();
    }
    if (snapshot.hasError) return Text('Error: ${snapshot.error}');
    
    final articles = snapshot.data ?? [];
    return ListView.builder(
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return ListTile(title: Text(article.title));
      },
    );
  },
)
```

### Show Login Form
Use the provided `LoginScreen`:
```dart
class LoginPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const LoginScreen();
  }
}
```

### Handle Errors
```dart
try {
  await articlesService.getArticles();
} on ApiException catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Error: ${e.message}')),
  );
} on ValidationException catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Validation Error: ${e.errors}')),
  );
}
```

## 🗺️ Project Structure

```
lib/
├── main.dart                 ← Updated with services
├── models/
│   ├── user.dart            ← User model
│   ├── article.dart         ← Article model
│   └── comment.dart         ← Comment model
├── services/
│   ├── api_service.dart     ← HTTP client
│   ├── auth_service.dart    ← Auth operations
│   ├── articles_service.dart← Article CRUD
│   └── comments_service.dart← Comment CRUD
└── screens/
    ├── login_screen.dart          ← Ready-to-use
    ├── articles_list_screen.dart  ← Ready-to-use
    └── article_detail_screen.dart ← Ready-to-use
```

## 🔐 Authentication

**Automatic token management:**
1. Token saved after login
2. Token automatically sent in requests
3. Token cleared on logout
4. Stored in SharedPreferences

**Manual token operations:**
```dart
// Get token
final token = await apiService.getToken();

// Save token
await apiService.saveToken('new-token');

// Clear token
await apiService.clearToken();
```

## ⚠️ Common Issues

### Issue: Backend not connecting
**Solution:** Check that:
1. Backend is running on `http://localhost:8000`
2. Correct URL in `ApiService`
3. Network connectivity

### Issue: Login fails
**Solution:**
1. Verify email and password are correct
2. Check validation errors in exception
3. Ensure backend is running

### Issue: 401 Unauthorized
**Solution:**
1. Token may be expired
2. Try refreshing: `await authService.refreshToken()`
3. Logout and login again

### Issue: Articles not loading
**Solution:**
1. Check network connectivity
2. Verify backend is running
3. Check error message in exception

## 📚 Next Steps

1. **Explore the services** - Try each service in your app
2. **Copy example screens** - Use as starting templates
3. **Build your UI** - Create your news portal interface
4. **Add features** - Implement article creation, search, etc.
5. **Test thoroughly** - Test all CRUD operations

## 🎓 Learning Resources

| Resource | Best For |
|----------|----------|
| README_API_INTEGRATION.md | Overall overview |
| QUICK_REFERENCE.md | Quick code examples |
| API_INTEGRATION_GUIDE.md | Complete reference |
| API_INTEGRATION_SUMMARY.md | Architecture |
| DOCUMENTATION_INDEX.md | Finding things |

## ✨ Key Features

- ✅ All 15 API endpoints implemented
- ✅ Bearer token authentication
- ✅ Automatic token management
- ✅ Custom error handling
- ✅ JSON serialization for models
- ✅ Ready-to-use example screens
- ✅ Form validation
- ✅ Loading states

## 🚀 You're Ready!

Your Flutter app is fully integrated with the Laravel backend.

**Time to start building your news portal! 🎉**

---

### Quick Reference

```dart
// Login
await authService.login(email: 'user@example.com', password: 'password');

// Get articles
final articles = await articlesService.getArticles();

// Create article (must be logged in)
final article = await articlesService.createArticle(
  title: 'Article Title',
  description: 'Short description',
  content: 'Full content',
  imageUrl: 'https://...',
);

// Add comment (must be logged in)
final comment = await commentsService.addComment(
  1, // Article ID
  content: 'Great article!',
);

// Logout
await authService.logout();
```

**Need more examples?** → Check `QUICK_REFERENCE.md`

**Need complete docs?** → Read `API_INTEGRATION_GUIDE.md`

**Get lost?** → Use `DOCUMENTATION_INDEX.md` to navigate

---

**Happy coding! 🚀**
