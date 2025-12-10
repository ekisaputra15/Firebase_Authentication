# Firebase Integration Setup Guide

## Overview
Aplikasi News Portal telah dimigrasikan dari Laravel REST API ke Firebase dengan:
- **Authentication**: Firebase Auth (Email/Password)
- **Database**: Cloud Firestore
- **Project**: eki-fire

## Firestore Database Structure

### Collections

#### 1. `users` Collection
Menyimpan profil pengguna
```
users/
  {uid}/
    - id: string (Firebase UID)
    - name: string
    - email: string
    - createdAt: timestamp
    - updatedAt: timestamp
    - photoURL: string (optional)
```

#### 2. `articles` Collection
Menyimpan artikel berita
```
articles/
  {articleId}/
    - id: string (Firestore doc ID)
    - title: string
    - content: string
    - summary: string
    - authorId: string (Firebase UID of author)
    - authorName: string
    - authorEmail: string
    - status: string ("draft" | "published")
    - views: number
    - likes: number
    - createdAt: timestamp
    - updatedAt: timestamp
    - comments: number (count of comments)
```

#### 3. `articles/{articleId}/comments` Subcollection
Menyimpan komentar untuk setiap artikel
```
articles/{articleId}/comments/
  {commentId}/
    - id: string (Firestore doc ID)
    - articleId: string
    - userId: string (Firebase UID)
    - userName: string
    - userEmail: string
    - content: string
    - likes: number
    - createdAt: timestamp
    - updatedAt: timestamp
```

## Setup Instructions

### Step 1: Firestore Security Rules

Di Firebase Console, perbarui Firestore Security Rules dengan yang ada di `firestore.rules` file:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Articles collection - public read, authenticated write
    match /articles/{articleId} {
      allow read: if true; // Public read
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.authorId;
      
      // Comments subcollection
      match /comments/{commentId} {
        allow read: if true; // Public read
        allow create: if request.auth != null;
        allow update, delete: if request.auth.uid == resource.data.userId;
      }
    }
  }
}
```

### Step 2: Create Test Articles (Optional)

Untuk test aplikasi, tambahkan artikel test melalui Firebase Console:

1. Pergi ke Firebase Console: https://console.firebase.google.com/
2. Pilih project `eki-fire`
3. Pergi ke Firestore Database
4. Buat collection `articles`
5. Tambahkan dokumen dengan sample data:

```json
{
  "title": "Welcome to News Portal",
  "content": "This is a test article from Firebase.",
  "summary": "Test article",
  "authorId": "test-author-id",
  "authorName": "Admin",
  "authorEmail": "admin@example.com",
  "status": "published",
  "views": 0,
  "likes": 0,
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-01-01T00:00:00Z",
  "comments": 0
}
```

### Step 3: Firebase Auth Setup

1. Di Firebase Console, pergi ke Authentication
2. Aktifkan "Email/Password" provider
3. Buat test user (opsional):
   - Email: `test@example.com`
   - Password: `password123`

## Features

### Authentication Flow
1. User bisa register dengan email/password
2. User bisa login dengan email/password
3. Auth state dikelola dengan Firebase Auth streams
4. Automatic session management

### Articles Management
1. **View Articles** (Public)
   - Lihat semua artikel yang published
   - Pagination support (10 items per page)
   - Search artikel (partial implementation)

2. **Create Articles** (Authenticated)
   - User bisa membuat artikel baru
   - Disimpan dengan status "draft"
   - Author ID otomatis dari current user

3. **View Comments** (Public)
   - Lihat semua komentar untuk artikel
   - Pagination support

4. **Add Comments** (Authenticated)
   - User bisa menambah komentar
   - User ID otomatis dari current user

## Running the App

### Web
```bash
flutter run -d chrome
# atau
flutter run -d web-server  # untuk development server
```

### Android/iOS
```bash
flutter run
```

## Troubleshooting

### "No articles found" error
- Pastikan collection `articles` sudah ada di Firestore
- Pastikan minimal ada satu dokumen dengan `status: "published"`
- Check Firestore Security Rules (allow read)

### Authentication error
- Pastikan Email/Password provider aktif di Firebase Auth
- Check browser console untuk detailed error messages
- Pastikan Firebase credentials di `firebase_options.dart` benar

### Comments not loading
- Pastikan subcollection `comments` sudah ada untuk artikel
- Check security rules untuk comments access

## Database Migration from Laravel

Mapping dari Laravel API ke Firebase:
- `users` table → `users` collection
- `articles` table → `articles` collection
- `comments` table → `articles/{id}/comments` subcollection
- Integer IDs → String IDs (Firebase UID/DocID)
- Tokens → Firebase Auth sessions

## API Service Changes

Old Laravel endpoints sudah tidak lagi digunakan:
```
❌ POST /api/auth/register
❌ POST /api/auth/login
❌ GET /api/articles
❌ GET /api/articles/{id}
❌ POST /api/articles
❌ PUT /api/articles/{id}
❌ DELETE /api/articles/{id}
❌ GET /api/articles/{id}/comments
❌ POST /api/articles/{id}/comments
```

Diganti dengan Firestore direct access via:
```
✅ firebase_auth.createUserWithEmailAndPassword()
✅ firebase_auth.signInWithEmailAndPassword()
✅ firestore.collection('articles').get()
✅ firestore.collection('articles').doc(id).get()
✅ firestore.collection('articles').add()
✅ firestore.collection('articles').doc(id).set()
✅ firestore.collection('articles').doc(id).delete()
✅ firestore.collection('articles').doc(id).collection('comments').get()
✅ firestore.collection('articles').doc(id).collection('comments').add()
```

## Environment Variables

Firebase options sudah di-hardcode di `firebase_options.dart`. 
Untuk production, sebaiknya:
1. Ubah API key jika perlu (untuk public web apps)
2. Use Web API key dengan restrictions
3. Setup Firestore Security Rules yang ketat

## Next Steps

1. ✅ Firebase Integration selesai
2. ✅ Authentication UI selesai
3. ✅ Articles listing selesai
4. ⚠️ Test dengan data real di Firestore
5. 🔄 Create articles functionality
6. 🔄 Comments functionality
7. 🔄 User profile update

## Contact & Support

Untuk issue atau pertanyaan, check:
- `lib/services/` untuk service implementations
- `lib/screens/` untuk UI screens
- `lib/models/` untuk data models
