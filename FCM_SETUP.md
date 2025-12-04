# Firebase Cloud Messaging (FCM) Kurulum Rehberi

## 🎯 Ne Yaptık?

Firebase Cloud Messaging (FCM) ile **gerçek push notification** sistemi ekledik! Artık:
- ✅ Başka kullanıcılar postunuzu beğenince **onlara** bildirim gidiyor
- ✅ Yorumlar da **post sahibine** ulaşıyor
- ✅ Kullanıcılar uygulama kapalıyken bile bildirim alabilir

## 📱 Kullanıcı Tarafı (Tamamlandı)

✅ **FCM Paketi Eklendi**: `firebase_messaging: ^14.9.4`
✅ **FCM Servisi Oluşturuldu**: `lib/services/fcm_service.dart`
✅ **Token Yönetimi**: Kullanıcı giriş yapınca FCM token Firestore'a kaydediliyor
✅ **Bildirim Gönderme**: Beğeni ve yorum yapınca ilgili kullanıcıya bildirim gönderiliyor
✅ **Bildirim İzinleri**: iOS ve Android için bildirim izinleri alınıyor

## ☁️ Sunucu Tarafı (Yapılması Gerekenler)

Bildirimlerin çalışması için **Firebase Cloud Functions** kurulumu gerekli:

### 1. Firebase CLI Kurulumu

```bash
npm install -g firebase-tools
firebase login
```

### 2. Cloud Functions Başlatma

Proje klasöründe:

```bash
firebase init functions
```

Seçenekler:
- TypeScript kullan
- ESLint kullan
- Dependencies'i yükle

### 3. Cloud Function Kodu

`functions/src/index.ts` dosyasını şu kodla değiştir:

```typescript
import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();

// Bildirim gönderme fonksiyonu
export const sendNotification = functions.firestore
    .document("notifications/{notificationId}")
    .onCreate(async (snapshot, context) => {
      const data = snapshot.data();
      
      // Notification zaten gönderildiyse tekrar gönderme
      if (data.sent) {
        return null;
      }

      const message = {
        token: data.token,
        notification: {
          title: data.title,
          body: data.body,
        },
        data: data.data || {},
        android: {
          priority: "high" as const,
          notification: {
            sound: "default",
            color: "#6200EA",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
              badge: 1,
            },
          },
        },
      };

      try {
        await admin.messaging().send(message);
        
        // Bildirim gönderildi olarak işaretle
        await snapshot.ref.update({sent: true});
        
        console.log("Notification sent successfully");
        return null;
      } catch (error) {
        console.error("Error sending notification:", error);
        return null;
      }
    });
```

### 4. Deploy Etme

```bash
cd functions
npm install
cd ..
firebase deploy --only functions
```

## 🔧 Android Ayarları

`android/app/src/main/AndroidManifest.xml` dosyasına ekle:

```xml
<application>
    <!-- Mevcut kodlar... -->
    
    <!-- FCM için gerekli -->
    <service
        android:name="com.google.firebase.messaging.FirebaseMessagingService"
        android:exported="false">
        <intent-filter>
            <action android:name="com.google.firebase.MESSAGING_EVENT" />
        </intent-filter>
    </service>
    
    <!-- Bildirim ikonu -->
    <meta-data
        android:name="com.google.firebase.messaging.default_notification_icon"
        android:resource="@mipmap/ic_launcher" />
    
    <!-- Bildirim rengi -->
    <meta-data
        android:name="com.google.firebase.messaging.default_notification_color"
        android:resource="@android:color/holo_purple" />
</application>
```

## 🍎 iOS Ayarları

1. **APNs Key Oluşturma**:
   - Apple Developer Console'da APNs key oluştur
   - Firebase Console'da iOS app settings'e bu key'i ekle

2. **Capabilities**:
   - Xcode'da: Signing & Capabilities → + Capability → Push Notifications

## 🧪 Test Etme

### Lokal Test:
1. İki kullanıcı hesabı oluştur
2. Kullanıcı A post paylaşsın
3. Kullanıcı B bu postu beğensin/yorumlasın
4. Kullanıcı A'nın telefonuna bildirim gelmeli

### Cloud Functions Test:
```bash
firebase emulators:start
```

## 📊 Firestore Yapısı

### Users Collection:
```json
{
  "userId": {
    "fcmToken": "device_token_here",
    "lastTokenUpdate": "timestamp"
  }
}
```

### Notifications Collection (Geçici):
```json
{
  "token": "device_token",
  "title": "Bildirim Başlığı",
  "body": "Bildirim İçeriği",
  "data": {
    "type": "like|comment",
    "postId": "post_id"
  },
  "timestamp": "timestamp",
  "userId": "recipient_id",
  "sent": false
}
```

## 🔐 Güvenlik Kuralları

`firestore.rules` dosyasına ekle:

```
// Users collection
match /users/{userId} {
  allow read: if request.auth != null;
  allow write: if request.auth != null && request.auth.uid == userId;
}

// Notifications collection
match /notifications/{notificationId} {
  allow create: if request.auth != null;
  allow read, update: if request.auth != null && request.auth.uid == resource.data.userId;
}
```

## ⚡ Hızlı Başlangıç

Cloud Functions olmadan **test etmek** için:

1. Firebase Console → Cloud Messaging
2. "Send test message" butonuna tıkla
3. FCM token'ı yapıştır (loglardan al)
4. Test bildirimi gönder

## 🚀 Production Checklist

- [ ] Firebase CLI kurulumu
- [ ] Cloud Functions deploy
- [ ] Android manifest güncelleme
- [ ] iOS APNs key ekleme
- [ ] Firestore security rules güncelleme
- [ ] Production test
- [ ] Yeni APK build (`flutter build apk --release`)

## 💡 İpuçları

- FCM token'lar periyodik olarak değişebilir (kodda otomatik güncellenir)
- Background'da bildirim almak için Cloud Functions şart
- iOS'ta bildirim izni kullanıcı açıkça vermeli
- Test için Firebase Console'dan manuel bildirim gönderebilirsiniz

## 🆘 Sorun Giderme

**Bildirim gelmiyor?**
1. Cloud Functions deploy edildi mi?
2. FCM token kaydedildi mi? (Firestore'a bak)
3. Notification permissions verildi mi?
4. Firebase Console'dan test et

**iOS'ta çalışmıyor?**
1. APNs key doğru mu?
2. Push Notifications capability eklendi mi?
3. Production/Development certificate doğru mu?

---

**Not:** Cloud Functions deploy ettikten sonra yeni APK build etmeye gerek YOK. Mevcut APK'da çalışacaktır! 🎉
