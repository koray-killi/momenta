# Firebase Google Sign-In Kurulum Rehberi

## 🔑 SHA-1 Key Bilgisi
**Debug SHA-1:** `12:DC:CA:95:CD:5F:8E:20:DB:39:1B:59:29:61:13:5C:E1:2A:E8:AA`

## 📋 Adım Adım Kurulum

### 1️⃣ Firebase Console'da Authentication'ı Etkinleştirin

1. [Firebase Console](https://console.firebase.google.com/) açın
2. **momenta2** projenizi seçin
3. Sol menüden **Authentication** (Kimlik Doğrulama) seçin
4. **Get Started** butonuna tıklayın

### 2️⃣ Google Sign-In'i Etkinleştirin

1. **Sign-in method** (Oturum Açma Yöntemi) sekmesine gidin
2. **Google** seçeneğini bulun ve tıklayın
3. **Enable** (Etkinleştir) toggle'ını açın
4. **Project support email** seçin (kendi email'iniz)
5. **Save** (Kaydet) butonuna tıklayın

### 3️⃣ SHA-1 Fingerprint Ekleyin

1. Firebase Console'da sol menüden ⚙️ **Project Settings** (Proje Ayarları)
2. Aşağı kaydırın, **Your apps** (Uygulamalarınız) bölümünü bulun
3. **Android** app'inizi seçin (com.example.momenta2)
4. **Add fingerprint** (Parmak izi ekle) butonuna tıklayın
5. SHA-1 değerini yapıştırın:
   ```
   12:DC:CA:95:CD:5F:8E:20:DB:39:1B:59:29:61:13:5C:E1:2A:E8:AA
   ```
6. **Save** (Kaydet)

### 4️⃣ google-services.json Dosyasını Güncelleyin

1. Firebase Project Settings'de **Android app** bölümünde
2. **Download google-services.json** butonuna tıklayın
3. İndirilen dosyayı şu konuma kopyalayın:
   ```
   C:\Users\ykaki\momenta2\android\app\google-services.json
   ```
4. Eski dosyanın üzerine yazın (varsa)

### 5️⃣ Uygulamayı Yeniden Başlatın

Terminal'de:
```bash
cd C:\Users\ykaki\momenta2
flutter clean
flutter run
```

## ✅ Test Etme

1. Uygulama açıldığında **Login Screen** göreceksiniz
2. **Sign in with Google** butonuna tıklayın
3. Google hesabınızı seçin
4. İzinleri onaylayın
5. Ana ekrana yönlendirileceksiniz

## 🔧 Hala Çalışmıyorsa

### A) Internet Bağlantısını Kontrol Edin
Emülatörün internete erişimi olduğundan emin olun.

### B) Google Services Plugin Kontrolü

`android/app/build.gradle.kts` dosyasının sonunda şu satır olmalı:
```kotlin
apply(plugin = "com.google.gms.google-services")
```

### C) google-services.json Kontrolü

Dosya yolu doğru mu?
```
android/app/google-services.json
```

### D) Firebase Console'da Android App Kontrolü

- Package name: `com.example.momenta2` olmalı
- SHA-1 fingerprint eklenmiş olmalı
- Google Sign-In etkin olmalı

### E) Detaylı Hata Logları

Terminal'de hatayı görmek için:
```bash
flutter run --verbose
```

## 📱 Emülatör Gereksinimleri

Google Play Services yüklü bir emülatör kullanmalısınız:
- **AVD Manager** açın
- **sdk gphone64 x86 64** cihazınızın "Play Store" ikonu olmalı
- Yoksa yeni bir emülatör oluşturun (Pixel 7 Pro with Google Play önerilir)

## 🚨 Sık Karşılaşılan Hatalar

### "Sign in failed" / "PlatformException"
**Çözüm:** SHA-1 key eksik veya yanlış. Yukarıdaki adımları tekrar kontrol edin.

### "Developer Error" / "10"
**Çözüm:** 
1. SHA-1 key'i Firebase'e ekleyin
2. google-services.json'ı yeniden indirin
3. `flutter clean` ve `flutter run`

### Google hesap seçimi çıkmıyor
**Çözüm:** Emülatörde Google hesabı ekleyin:
- Settings → Accounts → Add Account → Google

---

## 🎯 Özet Checklist

- [ ] Firebase Console'da Authentication etkin
- [ ] Google Sign-In method etkin  
- [ ] SHA-1 key Firebase'e eklendi
- [ ] google-services.json güncel
- [ ] Uygulama yeniden başlatıldı
- [ ] Emülatörde Google Play Services var
- [ ] Emülatörde Google hesabı ekli

Tüm adımları tamamladıktan sonra Google Sign-In çalışacaktır! 🎉
