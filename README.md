# Elver — Lend a hand, nearby 🤝

> Bir el de sen ver · Steek een handje toe, in de buurt · Hilf mit, gleich in der Nähe

Komşular arası yardımlaşma, istek ve karşılıklı destek platformu.
Yardım iste, yardım et, güven kazan. **İyilik paylaştıkça çoğalır.**

Flutter ile geliştirildi; web (PWA) hedefli, Firebase (Auth + Firestore) destekli ve
tamamen çevrimdışı çalışabilen **Demo Modu** içerir.

## ✨ Özellikler

- **Onboarding** (3 sayfa, kalıcı "bir daha gösterme")
- **Giriş / Kayıt / Şifre sıfırlama / Çıkış** (Firebase Auth; demo giriş: `admin / admin`)
- **İstekler**: oluştur, düzenle, sil, kapat; kategori, konum (ilçe), süre (3/7/14 gün), karşılık notu
- **Keşfet**: arama, kategori çipleri, "Yakınımdakiler" filtresi, sıralama
- **İstek detayı**: Hero geçişli gradyan başlık, bilgi kartları
- **İlgileniyorum**: bağlantı isteği oluşturur (pending → active → completed / rejected)
- **Bağlantılar**: durum çipleri, kabul/red (İsteklerim'de), sohbete geçiş
- **Sohbet**: gerçek zamanlı mesajlar, zaman etiketi, "Tamamla & puanla" (1–5 yıldız)
- **Harita sekmesi**: CustomPaint harita + kategori pinleri (ilçe bazlı)
- **Bildirim merkezi**: zil + okunmamış rozeti, olay bildirimleri
- **Profil & Ayarlar**: profil düzenleme (ad, e-posta, konum, beceriler), koyu tema, dil, gizlilik, SSS, hakkında, hesap silme
- **Kalıcılık**: tema, onboarding, oturum ve demo verileri cihazda saklanır (`shared_preferences`)
- **Demo Modu**: Firebase yapılandırılmadan tüm akışlar yerel olarak çalışır

## 🗂 Mimari

```
lib/
├── main.dart                    # Firebase init, DemoStore init, tema, ProviderScope
├── core/
│   ├── constants.dart           # ilçeler, beceriler, süre seçenekleri
│   ├── firebase_options.dart    # Firebase web config (doldurulacak)
│   ├── providers.dart           # Riverpod provider'ları (demo/firestore switch)
│   ├── theme/                   # AppColors, AppTheme (light/dark), themeModeProvider
│   ├── models/                  # Request, User, Application, Message, Reward, AppNotification
│   ├── demo/demo_store.dart     # Yerel kalıcı depo + demo verileri
│   └── repositories/            # Soyut arayüzler + Firebase ve Demo implementasyonları
└── ui/
    ├── screens/                 # splash, onboarding, login, signup, home, detail, chat,
    │                            # request_form, my_requests, notifications, profile_edit, settings
    └── widgets/                 # app_logo (CustomPainter), request_card, map_view, shimmer, pattern...
```

## 🚀 Çalıştırma

```powershell
cd mutual_aid_swap_app
flutter pub get

# Web sunucusu (http://localhost:5001)
powershell -ExecutionPolicy Bypass -File .\RunApp.ps1
# veya
flutter run -d web-server --web-hostname=localhost --web-port=5001

# Release build
flutter build web --release
```

Hızlı test:

```powershell
flutter analyze
flutter test
```

## 🧪 Demo Modu

Giriş ekranında **"Demo olarak devam et"** ya da `admin / admin` ile girin.
Tüm veriler `SharedPreferences`'ta saklanır; sayfa yenilense bile korunur.
Ayarlar → **Hesabımı Sil** ile sıfırlanır. Köşedeki "Demo Modu" rozeti aktif olduğunu gösterir.

## 🔥 Firebase Kurulumu (gerçek mod)

1. [Firebase Console](https://console.firebase.google.com) → Proje oluştur
2. **Authentication → Email/Password** etkinleştir
3. **Firestore Database** oluştur (production mode)
4. **Project Settings → Your apps → Web** ekle → config değerlerini kopyala
5. `lib/core/firebase_options.dart` içindeki placeholder'ları doldur:

```dart
static FirebaseOptions get currentPlatform => const FirebaseOptions(
      apiKey: '...',
      authDomain: 'proje.firebaseapp.com',
      projectId: 'proje',
      storageBucket: 'proje.appspot.com',
      messagingSenderId: '...',
      appId: '...',
    );
```

6. Güvenlik kurallarını yayınla:

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

`firestore.rules` ve `firestore.indexes.json` repo kökündedir.
Koleksiyonlar: `users`, `requests`, `requests/{id}/messages`, `applications`.

## ⏱ Yardımcı Scriptler

| Script | Görev |
|--------|-------|
| `RunApp.ps1` / `RunApp.bat` | clean + pub get + web sunucusu (5001) |
| `ServeApp.ps1` | Release modda `flutter run` sunucusu |
| `ServeStatic.ps1` | `build/web` klasörünü 5001'de statik yayınlar (kalıcı, stdin gerektirmez) |
| `tool/build_web.ps1` | Release web build'ini arka planda üretir (log: `C:\tmp\bw7.txt`) |
| `AutoImprove.ps1` | clean + pub get + analyze + test + build döngüsü |
| `tool/gen_icons.ps1` | Web ikonlarını (192/512/maskable/favicon) üretir |

## 📤 GitHub'a Yayınlama

Yerel git deposu hazırdır (`main` dalı, ilk commit atılmış). GitHub'a göndermek için:

```powershell
# 1) (Bir kez) Taşınabilir Git yoksa indir:
powershell -ExecutionPolicy Bypass -File .\tool\setup_git.ps1

# 2) Yeni repoyu oluşturup push et (token gizli sorulur):
powershell -ExecutionPolicy Bypass -File .\PublishToGitHub.ps1 `
    -Username <github-kullanici-adiniz> `
    -RepoName paylas-yardimlasma-app `
    -Visibility private
```

- **Token:** GitHub → Settings → Developer settings → Personal access tokens → `repo` yetkili token.
- Script `https://api.github.com/user/repos` ile repoyu oluşturur (zaten varsa mevcut repoya push eder),
  `main` dalını gönderir ve `origin` adresini temiz URL olarak bırakır (token `.git/config`'e yazılmaz).

## 🗺 Yol Haritası (sonraki sürümler)

- Gerçek GPS + harita döşemeleri (`geolocator` + `flutter_map`)
- FCM push bildirimleri
- TR/EN çoklu dil (i18n)
- Android/iOS platform klasörleri + mağaza ikon/splash
- Görsel yükleme (Firebase Storage)

## 📄 Lisans

MIT
