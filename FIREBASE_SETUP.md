# Firebase Entegrasyonu Rehberi / Firebase Setup Guide

## 🇹🇷 Türkçe

Bu dokümanda Momenta uygulamasına Firebase'i nasıl entegre edeceğinizi adım adım öğreneceksiniz.

### Adım 1: Firebase Projesi Oluşturma

1. [Firebase Console](https://console.firebase.google.com/) adresine gidin
2. "Add Project" (Proje Ekle) butonuna tıklayın
3. Proje adı girin (örn: "Momenta")
4. Google Analytics'i istediğiniz gibi yapılandırın
5. Projeyi oluşturun

### Adım 2: Flutter Uygulamanıza Firebase Ekleme

#### FlutterFire CLI Kurulumu

```bash
# FlutterFire CLI'yi global olarak kurun
dart pub global activate flutterfire_cli
```

#### Firebase'i Yapılandırma

```bash
# Proje dizinine gidin
cd C:\Users\ykaki\momenta2

# FlutterFire'ı yapılandırın
flutterfire configure
```

Bu komut:
- Firebase projenizi seçmenizi isteyecek
- Android, iOS, Web platformları için otomatik yapılandırma yapacak
- `firebase_options.dart` dosyasını oluşturacak

### Adım 3: Firebase Paketlerini Yükleme

`pubspec.yaml` dosyasına aşağıdaki paketleri ekleyin:

```yaml
dependencies:
  # Firebase Core (Zorunlu)
  firebase_core: ^3.1.1
  
  # Firebase Authentication (Kullanıcı Girişi için)
  firebase_auth: ^5.0.0
  
  # Cloud Firestore (Veritabanı için)
  cloud_firestore: ^5.0.0
  
  # Firebase Storage (Resim Yükleme için)
  firebase_storage: ^12.0.0
```

Sonra paketleri yükleyin:

```bash
flutter pub get
```

### Adım 4: Android Yapılandırması

#### `android/build.gradle.kts` Dosyası

Dosyanın başına ekleyin:

```kotlin
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.1")
    }
}
```

#### `android/app/build.gradle.kts` Dosyası

Dosyanın sonuna ekleyin:

```kotlin
apply(plugin = "com.google.gms.google-services")
```

#### `android/app/src/main/AndroidManifest.xml`

`<application>` tag'inin içine ekleyin:

```xml
<meta-data
    android:name="com.google.android.gms.version"
    android:value="@integer/google_play_services_version" />
```

### Adım 5: iOS Yapılandırması (macOS üzerinde)

```bash
cd ios
pod install
cd ..
```

### Adım 6: Main.dart Dosyasını Güncelleme

`lib/main.dart` dosyasını aşağıdaki gibi güncelleyin:

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
// ... diğer importlar

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase'i başlat
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HabitProvider()),
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),
      ],
      child: const MomentaApp(),
    ),
  );
}
```

### Adım 7: Firestore Veritabanını Etkinleştirme

1. Firebase Console'da projenize gidin
2. Sol menüden "Firestore Database" seçin
3. "Create Database" butonuna tıklayın
4. **Test Mode** veya **Production Mode** seçin:
   - **Test Mode**: 30 gün boyunca herkese açık (Geliştirme için)
   - **Production Mode**: Güvenlik kuralları gerektirir
5. Sunucu konumunu seçin (örn: `europe-west3`)

### Adım 8: Firebase Storage'ı Etkinleştirme (Profil Fotoğrafları için)

1. Firebase Console'da "Storage" seçin
2. "Get Started" butonuna tıklayın
3. Test mode veya production mode seçin
4. Sunucu konumunu seçin

### Adım 9: Firestore Güvenlik Kuralları

Firebase Console > Firestore Database > Rules bölümünde aşağıdaki kuralları ekleyin:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Kullanıcılar sadece kendi profillerini okuyup yazabilir
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Kullanıcılar sadece kendi alışkanlıklarını yönetebilir
    match /habits/{habitId} {
      allow read, write: if request.auth != null && 
                            request.resource.data.userId == request.auth.uid;
    }
    
    // Herkes postları okuyabilir, sadece sahipleri düzenleyebilir
    match /posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
                               resource.data.userId == request.auth.uid;
                               
      // Yorumlar
      match /comments/{commentId} {
        allow read: if request.auth != null;
        allow create: if request.auth != null;
        allow update, delete: if request.auth != null && 
                                 resource.data.userId == request.auth.uid;
      }
    }
  }
}
```

### Adım 10: Firebase Authentication Kurulumu

1. Firebase Console > Authentication seçin
2. "Get Started" butonuna tıklayın
3. Sign-in methods sekmesinde istediğiniz yöntemleri etkinleştirin:
   - Email/Password (Temel)
   - Google (Önerilen)
   - Apple (iOS için)

### Adım 11: Kod Değişiklikleri

Firebase entegrasyonu için provider'ları güncellemeniz gerekecek:

#### HabitProvider Firebase Entegrasyonu

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HabitProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<Habit> _habits = [];
  
  Future<void> loadHabits() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    final snapshot = await _firestore
        .collection('habits')
        .where('userId', isEqualTo: userId)
        .get();
    
    _habits = snapshot.docs
        .map((doc) => Habit.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
    
    notifyListeners();
  }
  
  Future<void> addHabit(Habit habit) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    final habitData = habit.toMap();
    habitData['userId'] = userId;
    
    await _firestore.collection('habits').add(habitData);
    await loadHabits();
  }
  
  // Diğer metodlar benzer şekilde güncellenecek...
}
```

### Adım 12: Test Etme

```bash
flutter run
```

### Sorun Giderme

#### Multidex Hatası (Android)

`android/app/build.gradle.kts` dosyasına ekleyin:

```kotlin
android {
    defaultConfig {
        multiDexEnabled = true
    }
}

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
}
```

#### Web Platform İçin

`web/index.html` dosyasına Firebase SDK scriptlerini ekleyin:

```html
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-firestore-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-auth-compat.js"></script>
```

---

## 🇬🇧 English

This document provides a step-by-step guide to integrate Firebase into your Momenta application.

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name (e.g., "Momenta")
4. Configure Google Analytics as desired
5. Create the project

### Step 2: Add Firebase to Your Flutter App

#### Install FlutterFire CLI

```bash
# Install FlutterFire CLI globally
dart pub global activate flutterfire_cli
```

#### Configure Firebase

```bash
# Navigate to project directory
cd C:\Users\ykaki\momenta2

# Configure FlutterFire
flutterfire configure
```

This command will:
- Prompt you to select your Firebase project
- Auto-configure for Android, iOS, Web platforms
- Generate `firebase_options.dart` file

### Step 3: Install Firebase Packages

Add these packages to `pubspec.yaml`:

```yaml
dependencies:
  # Firebase Core (Required)
  firebase_core: ^3.1.1
  
  # Firebase Authentication (For User Login)
  firebase_auth: ^5.0.0
  
  # Cloud Firestore (For Database)
  cloud_firestore: ^5.0.0
  
  # Firebase Storage (For Image Upload)
  firebase_storage: ^12.0.0
```

Then install packages:

```bash
flutter pub get
```

### Step 4: Android Configuration

#### `android/build.gradle.kts` File

Add at the beginning:

```kotlin
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.1")
    }
}
```

#### `android/app/build.gradle.kts` File

Add at the end:

```kotlin
apply(plugin = "com.google.gms.google-services")
```

#### `android/app/src/main/AndroidManifest.xml`

Add inside `<application>` tag:

```xml
<meta-data
    android:name="com.google.android.gms.version"
    android:value="@integer/google_play_services_version" />
```

### Step 5: iOS Configuration (on macOS)

```bash
cd ios
pod install
cd ..
```

### Step 6: Update Main.dart

Update `lib/main.dart` as follows:

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
// ... other imports

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HabitProvider()),
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),
      ],
      child: const MomentaApp(),
    ),
  );
}
```

### Step 7: Enable Firestore Database

1. Go to your project in Firebase Console
2. Select "Firestore Database" from left menu
3. Click "Create Database"
4. Choose **Test Mode** or **Production Mode**:
   - **Test Mode**: Open to everyone for 30 days (For Development)
   - **Production Mode**: Requires security rules
5. Select server location (e.g., `europe-west3`)

### Step 8: Enable Firebase Storage (For Profile Photos)

1. Select "Storage" in Firebase Console
2. Click "Get Started"
3. Choose test mode or production mode
4. Select server location

### Step 9: Firestore Security Rules

In Firebase Console > Firestore Database > Rules, add these rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own profiles
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Users can only manage their own habits
    match /habits/{habitId} {
      allow read, write: if request.auth != null && 
                            request.resource.data.userId == request.auth.uid;
    }
    
    // Everyone can read posts, only owners can edit
    match /posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
                               resource.data.userId == request.auth.uid;
                               
      // Comments
      match /comments/{commentId} {
        allow read: if request.auth != null;
        allow create: if request.auth != null;
        allow update, delete: if request.auth != null && 
                                 resource.data.userId == request.auth.uid;
      }
    }
  }
}
```

### Step 10: Firebase Authentication Setup

1. Select Authentication in Firebase Console
2. Click "Get Started"
3. Enable desired methods in Sign-in methods tab:
   - Email/Password (Basic)
   - Google (Recommended)
   - Apple (For iOS)

### Step 11: Code Changes

You'll need to update providers for Firebase integration:

#### HabitProvider Firebase Integration

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HabitProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<Habit> _habits = [];
  
  Future<void> loadHabits() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    final snapshot = await _firestore
        .collection('habits')
        .where('userId', isEqualTo: userId)
        .get();
    
    _habits = snapshot.docs
        .map((doc) => Habit.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
    
    notifyListeners();
  }
  
  Future<void> addHabit(Habit habit) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    final habitData = habit.toMap();
    habitData['userId'] = userId;
    
    await _firestore.collection('habits').add(habitData);
    await loadHabits();
  }
  
  // Other methods will be updated similarly...
}
```

### Step 12: Testing

```bash
flutter run
```

### Troubleshooting

#### Multidex Error (Android)

Add to `android/app/build.gradle.kts`:

```kotlin
android {
    defaultConfig {
        multiDexEnabled = true
    }
}

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
}
```

#### For Web Platform

Add Firebase SDK scripts to `web/index.html`:

```html
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-firestore-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-auth-compat.js"></script>
```

---

## 📱 Önemli Notlar / Important Notes

### Şu Anki Durum / Current Status
- ✅ Firebase Core entegre edildi
- ✅ Firebase Authentication kuruldu (Google Sign-In)
- ✅ Login ve Splash ekranları eklendi
- ✅ Profile sistemi tamamlandı (Sign Out özelliği ile)
- ⏳ Firestore'a veri taşıma gerekecek (şu an local storage)
- ⏳ Social feed için Firestore entegrasyonu

### Current Status
- ✅ Firebase Core integrated
- ✅ Firebase Authentication setup complete (Google Sign-In)
- ✅ Login and Splash screens added
- ✅ Profile system completed (with Sign Out)
- ⏳ Data migration to Firestore needed (currently local storage)
- ⏳ Firestore integration for social feed

### Firebase'e Geçiş Avantajları / Advantages of Moving to Firebase
- 🌐 Cihazlar arası senkronizasyon / Cross-device sync
- 👥 Sosyal özellikler (feed, yorumlar) / Social features (feed, comments)
- 📊 Gerçek zamanlı güncellemeler / Real-time updates
- 🔐 Kullanıcı kimlik doğrulama / User authentication
- ☁️ Cloud backup / Cloud yedekleme

