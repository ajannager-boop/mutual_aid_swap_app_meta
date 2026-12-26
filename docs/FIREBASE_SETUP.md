# Firebase kurulumu — Elver

Hedef: demo moddan gerçek kullanıcılara geçiş. Kod tarafı hazır:
kurallar (`firestore.rules`), indeksler (`firestore.indexes.json`),
`firebase.json` (Firestore + Hosting/PWA), placeholder algılama
(`lib/main.dart` gerçek config görünce Firebase'i başlatır).

## Sabit değerler

| Alan | Değer |
|---|---|
| Android package | `com.nagerlabs.mutualaid` |
| Android app nickname | Elver Android (konsolda eski ad kalabilir) |
| Web app nickname | Elver Web (PWA) |
| Firestore konumu | `europe-west4` (Netherlands) — seçildi, sonradan değişmez |
| Auth yöntemi | Email/Password + Google (ikisi de etkin) |
| Plan | Spark (ücretsiz) yeterli; Blaze gerekmez |

## Ercan'ın konsol adımları (~10 dk)

1. https://console.firebase.google.com → **Add project**
   - İsim: `paylas-yardimlasma` (project id otomatik üretilir, not al)
   - Google Analytics: kapatılabilir (portföy için istersen aç)
2. Sol menü **Build → Authentication → Get started**
   - Sign-in method → **Email/Password** → Enable → Save
3. **Build → Firestore Database → Create database**
   - Location: **Netherlands (`europe-west4`)** — seçildi
   - Mode: **Production mode** (kuralları biz deploy edeceğiz)
4. Proje ana sayfası → **Add app → Android**
   - Package: `com.nagerlabs.mutualaid`, nickname: Paylaş Android
   - SHA-1 (debug, bu PC): `22:C7:79:DF:96:D4:A2:80:D7:65:1C:FF:79:74:9B:01:CF:A2:2B:A3`
   - SHA-256 (debug): `75:20:6A:47:20:DA:70:A5:5F:07:86:E7:5B:D0:BA:E0:5C:B4:84:02:0C:78:A7:FD:B5:69:21:64:BA:A6:A0:A6`
   - Release keystore oluşunca parmak izleri ayrıca eklenecek;
     ayrıca eklenecek (Google girişi/App Check için gerekir,
     email girişi için şart değil)
   - `google-services.json` indir (bana gönder veya PC'de
     `mutual-aid-src\android\app\` altına koy)
5. **Add app → Web** (`</>` ikonu)
   - Nickname: Paylaş Web, Hosting kutusunu işaretle
   - Gösterilen config değerlerini bana gönder
     (apiKey vb. gizli değildir, istemci config'idir)

## Güncel durum (2026-12-26)

- Proje: `paylas-yardimlasma` (Spark)
- Android uygulaması kayıtlı; `google-services.json` ve Gradle eklentisi bağlı
- Web uygulaması kayıtlı; config `lib/core/firebase_options.dart` içine işlendi
- Firestore konumu olarak Netherlands (`europe-west4`) seçildi
- Authentication'da Email/Password açık; Firestore Netherlands konumunda
  Production mode ile oluşturuldu (Ercan teyit etti)
- PC'de `firebase login` tamamlandı
- Firestore kuralları ve 3 bileşik indeks deploy edildi; indeksler CLI ile doğrulandı
- PWA Firebase Hosting'e deploy edildi: https://paylas-yardimlasma.web.app
  (canlı sayfa HTTP 200 döndü; Flutter canvas olduğu için metin çıkarımı yok)
- Canlı E2E doğrulama tamamlandı (2026-12-25): 3 geçici gerçek hesapla
  kayıt/giriş, profil gizliliği, ilan, başvuru, kabul öncesi sohbet engeli,
  başvuranın kendini kabul edememesi, kabul sonrası iki yönlü sohbet,
  üçüncü kullanıcının başvuru/sohbet/puan erişiminin engellenmesi,
  tamamlama ve çift yönlü tek seferlik puan test edildi. 44 kontrolün
  tamamı beklenen sonucu verdi (yinelenen başvuru 409 ile engellendi).
  Test ilan/bağlantı/profil/hesapları silindi; kurallar gereği silinemeyen
  2 test mesajı bağlantısız, 2 test puanı silinmiş test kullanıcılarına ait
  ve uygulama arayüzünde görünmüyor.
- E2E öncesi kurallar sertleştirildi: yalnızca ilan sahibi kabul/red,
  sohbet yalnızca kabul sonrası, başvuru gerçek/açık ilana ve yinelenemez
  deterministik kimliğe bağlı, profil puanı/sayaçları kullanıcı tarafından
  değiştirilemez
- API key kısıtlamaları tamamlandı ve canlı doğrulandı (2026-12-25):
  web anahtarı (sonu `ci38`) yalnızca
  `https://paylas-yardimlasma.web.app/*` ve
  `https://paylas-yardimlasma.firebaseapp.com/*` referer'larına açık;
  Android anahtarı (sonu `d2eQ`) yalnızca `com.nagerlabs.mutualaid`
  paketi + debug SHA-1 `22:C7:79:DF:96:D4:A2:80:D7:65:1C:FF:79:74:9B:01:CF:A2:2B:A3`
  ile çalışıyor. İki anahtar da yalnızca Cloud Firestore API,
  Identity Toolkit API, Token Service API ve Firebase Installations API
  ile sınırlı. Doğrulama: izinli web/Android kimliğiyle Auth isteği
  `INVALID_LOGIN_CREDENTIALS` (servise ulaştı), yabancı referer/paket
  HTTP 403 aldı.
- Release keystore oluşunca release SHA-1 (ve Play App Signing SHA-1)
  Android anahtarı kısıtına eklenmeden yayın sürümü dağıtılmamalı.
- App Check istemci kodu eklendi (2026-12-25): Android debug build'de
  debug provider, release'da Play Integrity; web reCAPTCHA Enterprise (Fraud Defense) site key; classic reCAPTCHA v3 is deprecated in the console (seen 2026-12-25)
  `lib/core/app_check_config.dart` içine girilince aktif olur.
  Emülatör ilk denemede beklenen 403'ü aldı. 2026-12-25'te Ercan
  konsol adımlarını tamamladı: Android Play Integrity kaydı, emülatör
  debug token allowlist, web Fraud Defense (reCAPTCHA Enterprise)
  kaydı + site key koda gömüldü (commit a7460df), iki API anahtarına
  da "Firebase App Check API" eklendi. Doğrulama: emülatör logunda
  "App Check active, token received"; canlı PWA onboarding'e sorunsuz
  açıldı (web token değişimi konsol metriklerinden izlenecek).
  Enforcement hâlâ kapalı: Android + web metriklerinde verified
  istekler görüldükten ve release Play Integrity kapalı testte
  doğrulandıktan sonra açılmalı; erken enforcement gerçek
  kullanıcıları kilitleyebilir.
- Kalan sertleştirme: App Check enforcement kararı (metrikler
  konsoldan izlenmeli; erken açma). Storage/Messaging/Remote Config
  eklenirse ilgili API'ler anahtar kısıtlarına da eklenmeli.
- Google girişi etkin (2026-12-25): webde kayıt doğrulandı; Android
  hesap seçici açılıyor, gerçek telefonda tam akış henüz doğrulanmadı.
  Web client ID `lib/core/google_sign_in_config.dart` içinde.
- Ürün durumu (2026-12-26): Elver kimliği (turuncu degrade eller,
  koyu çam zemin; ikonlar `python3 tool/gen_elver_icons.py` ile
  üretilir), kapasite + sohbet-sonra-seçim akışı, bekleme listesi,
  geri çekilme, grup sohbeti/RSVP/devam yoklaması, ilan fotoğrafı
  (Firebase Storage yerine Firestore'da base64, Blaze gerekmez),
  favoriler + okunmamış rozetleri (`users/{uid}/favorites` ve
  `readState`, owner-only), haftalık tekrar (otomatik yeniden yayın),
  uygulama içi bildirimler + Android yerel hatırlatmalar (FCM/push
  yok; Blaze gerektirdiği için ertelendi), moderasyon kuyruğu +
  yasaklama, engelleme kurallarda zorlanıyor, istemci tarafı
  hız sınırları, hesap silme (favoriler/okundu dahil).
- Moderasyon: `admins/{uid}` dokümanı konsoldan elle oluşturulur
  (istemci yazamaz); `banned/{uid}` yalnızca admin yazar. Ercan'ın
  ana hesabı admin; gerçek hesapla uçtan uca doğrulandı (2026-12-25).
- Doğrulama (2026-12-26): analyze temiz, birim/widget testleri,
  canlı iki hesap E2E `scripts/e2e_two_account.py` 101/101,
  hesap silme E2E `scripts/e2e_account_deletion.py` 19/19.
  E2E web API anahtarını Hosting referer'ı ile kullanır; Android
  kısıtlı anahtar Auth REST'te 403 verir.

## Sonra Muse'un yapacakları (PC üzerinden)

```powershell
# PowerShell execution policy firebase.ps1'i engelleyebilir;
# her zaman Bypass ile çalıştır ve çıktıda "Deploy complete!"
# / "released rules" satırlarını görmeden başarılı sayma.
powershell -NoProfile -ExecutionPolicy Bypass -Command "firebase deploy --only firestore:rules,firestore:indexes"
flutter build web --release
powershell -NoProfile -ExecutionPolicy Bypass -Command "firebase deploy --only hosting"
# Android debug (emülatör): android klasöründe
.\gradlew.bat :app:assembleDebug -Ptarget-platform=android-x64
```

Sonra: analyze/test, emülatörde gerçek kayıt → ilan → başvuru →
kabul → sohbet → tamamla/puanla uçtan uca testi, ikinci hesapla
kuralların başkasının sohbetini/puanını engellediğini doğrulama.

## Güvenlik notları

- `google-services.json` ve web config gizli değildir; güvenlik
  Firestore kurallarından gelir. Yine de repo public olduğu için
  konsolda API key kısıtlaması (Android package + SHA, web referrer)
  kurulum sonrası eklenmeli.
- Kurallar: sohbet sadece iki tarafa (engelleme iki yönde de
  sohbeti ve ilgiyi keser), şikayetler yalnızca admin okur,
  puan tek seferlik ve tamamlanmış bağlantı şartı, e-posta herkese
  açık profil dokümanında yok, kapasite katılımcı sayısıyla
  kurallarda sınırlı, favoriler/okundu owner-only.
- App Check (Play Integrity) kapalı teste yakın eklenmeli;
  Spark planda da çalışır.

## Google ile giriş (etkin)

Giriş/kayıt ekranlarında "Google ile devam et" çalışıyor (webde
doğrulandı); yalnızca temel profil + e-posta izni, e-posta/şifre
yedek. Android tam akış gerçek telefonda doğrulanmayı bekliyor.
Apple girişi iOS ile birlikte gelecek; Facebook/Instagram yok.

## Release / Play öncesi kontrol listesi

- [x] Google sağlayıcısı etkin + web client ID kodda
- [ ] Release keystore oluştur (Ercan'ın makinesinde, şifre onda),
      `android/app/build.gradle.kts` release signing debug yerine
      keystore'a bağlanacak
- [ ] Release + Play App Signing SHA-1/SHA-256: Firebase Android
      app, API key kısıtı ve App Check Play Integrity'ye ekle
- [ ] App Check metriklerinde verified Android/web istekleri gör,
      sonra enforcement aç
- [ ] Gizlilik politikası URL'si hazır:
      https://paylas-yardimlasma.web.app/privacy.html
- [ ] Data Safety formu: hesap (ad/e-posta), kullanıcı içeriği
      (ilan/mesaj), yaklaşık konum (şehir), cihaz içi çeviri
      (veri cihazdan çıkmaz), hesap silme uygulama içinde var
- [ ] Mağaza metinleri TR/EN/NL/DE + ekran görüntüleri
- [ ] Demo modu üretimde kalacak mı kararı
- [x] Nihai marka adı: **Elver** (2026-12-25 kararı; Firebase proje id `paylas-yardimlasma` değişmedi)
