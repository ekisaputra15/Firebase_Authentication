import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:news_portal_app/services/auth_service.dart';
import 'package:news_portal_app/services/articles_service.dart';
import 'package:news_portal_app/services/api_service.dart';

/// Demo screen to test login and API integration with Laravel Passport
/// 
/// This screen demonstrates:
/// 1. Login with email/password
/// 2. Token storage
/// 3. Fetching articles with Bearer token
/// 4. Logout and token cleanup
class AuthTestScreen extends StatefulWidget {
  const AuthTestScreen({super.key});

  @override
  State<AuthTestScreen> createState() => _AuthTestScreenState();
}

class _AuthTestScreenState extends State<AuthTestScreen> {
  final _emailController = TextEditingController(text: 'test@example.com');
  final _passwordController = TextEditingController(text: 'password');
  
  String _output = 'Ready to test authentication\n';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auth & API Test'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Login Form
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Login Test',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _testLogin,
                      icon: const Icon(Icons.login),
                      label: const Text('Test Login'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // API Test Buttons
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'API Endpoints',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _testGetArticles,
                            icon: const Icon(Icons.article),
                            label: const Text('Get Articles'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _testGetCurrentUser,
                            icon: const Icon(Icons.person),
                            label: const Text('Get Me'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _testLogout,
                            icon: const Icon(Icons.logout),
                            label: const Text('Logout'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _clearOutput,
                            icon: const Icon(Icons.clear),
                            label: const Text('Clear'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Output Console
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Console Output',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade900,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey),
                      ),
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(minHeight: 200),
                      child: SingleChildScrollView(
                        child: Text(
                          _output,
                          style: const TextStyle(
                            color: Colors.green,
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _testLogin() async {
    setState(() => _isLoading = true);
    _addOutput('🔐 Testing login...\n');

    try {
      final authService = context.read<AuthService>();
      final email = _emailController.text;
      final password = _passwordController.text;

      _addOutput('📧 Email: $email\n');
      _addOutput('🔑 Password: ${password.replaceAll(RegExp(r'.'), '*')}\n');
      _addOutput('➡️ Signing in with Firebase Auth...\n');

      final user = await authService.login(
        email: email,
        password: password,
      );

      _addOutput('✅ Login successful!\n');
      _addOutput('👤 User: ${user.name} (${user.email})\n');
      _addOutput('🔐 UID: ${user.id}\n');
      _addOutput('✨ Login test completed successfully!\n\n');
    } catch (e) {
      _addOutput('❌ Login failed: $e\n\n');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testGetArticles() async {
    setState(() => _isLoading = true);
    _addOutput('📰 Fetching articles...\n');

    try {
      final apiService = context.read<ApiService>();
      final token = await apiService.getToken();

      if (token == null) {
        _addOutput('⚠️  No token found. Please login first.\n\n');
      } else {
        _addOutput('🎫 Token found: ${token.substring(0, 20)}...\n');
        _addOutput('➡️ Sending GET /api/articles...\n');

        final articlesService = context.read<ArticlesService>();
        final articles = await articlesService.getArticles();

        _addOutput('✅ Articles fetched successfully!\n');
        _addOutput('📊 Total articles: ${articles.length}\n');

        for (var i = 0; i < articles.length && i < 3; i++) {
          final article = articles[i];
          _addOutput('   • ${article.title}\n');
        }

        if (articles.length > 3) {
          _addOutput('   ... and ${articles.length - 3} more\n');
        }
      }

      _addOutput('✨ Get articles test completed\n\n');
    } catch (e) {
      _addOutput('❌ Error: $e\n\n');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testGetCurrentUser() async {
    setState(() => _isLoading = true);
    _addOutput('👤 Fetching current user...\n');

    try {
      final apiService = context.read<ApiService>();
      final token = await apiService.getToken();

      if (token == null) {
        _addOutput('⚠️  No token found. Please login first.\n\n');
      } else {
        _addOutput('🎫 Token found: ${token.substring(0, 20)}...\n');
        _addOutput('➡️ Sending GET /api/auth/me...\n');

        final authService = context.read<AuthService>();
        final user = await authService.getCurrentUser();

        _addOutput('✅ User fetched successfully!\n');
        _addOutput('👤 Name: ${user.name}\n');
        _addOutput('📧 Email: ${user.email}\n');
        _addOutput('🆔 ID: ${user.id}\n');
        _addOutput('📅 Created: ${user.createdAt.toString().split('.')[0]}\n');
      }

      _addOutput('✨ Get user test completed\n\n');
    } catch (e) {
      _addOutput('❌ Error: $e\n\n');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testLogout() async {
    setState(() => _isLoading = true);
    _addOutput('🚪 Testing logout...\n');

    try {
      final apiService = context.read<ApiService>();
      final token = await apiService.getToken();

      if (token == null) {
        _addOutput('⚠️  No active session. Already logged out.\n\n');
      } else {
        _addOutput('🎫 Token found: ${token.substring(0, 20)}...\n');
        _addOutput('➡️ Sending POST /api/auth/logout...\n');

        final authService = context.read<AuthService>();
        await authService.logout();

        _addOutput('✅ Logout successful!\n');
        _addOutput('🗑️  Token cleared from SharedPreferences\n');
      }

      _addOutput('✨ Logout test completed\n\n');
    } catch (e) {
      _addOutput('⚠️  Logout error (token cleared anyway): $e\n\n');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearOutput() {
    setState(() {
      _output = 'Ready to test authentication\n';
    });
  }

  void _addOutput(String text) {
    setState(() {
      _output += text;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
