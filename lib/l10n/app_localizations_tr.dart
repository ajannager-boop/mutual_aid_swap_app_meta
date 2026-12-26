// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get commonSkip => 'Atla';

  @override
  String get commonNext => 'İleri';

  @override
  String get commonGetStarted => 'Başlayalım';

  @override
  String get commonCancel => 'İptal';

  @override
  String get commonSend => 'Gönder';

  @override
  String get commonOk => 'Tamam';

  @override
  String get onboarding1Title => 'Yardım istemek çok kolay';

  @override
  String get onboarding1Body =>
      'İhtiyacını kısaca anlat, kategorisini seç ve paylaş. Mahallendeki insanlar seni görsün.';

  @override
  String get onboarding2Title => 'Sun, eşleş, yardımlaş';

  @override
  String get onboarding2Body =>
      'Sunabileceğin şeyi paylaş, isteklere bağlan ve hemen sohbete başla.';

  @override
  String get onboarding3Title => 'İyilik döngüsü başlasın';

  @override
  String get onboarding3Body =>
      'Yardım ettikçe güven kazan, topluluğun değerli bir parçası ol.';

  @override
  String get loginWelcome => 'Tekrar hoş geldin';

  @override
  String get loginSubtitle =>
      'Çevrendeki istek ve teklifleri keşfetmek için giriş yap.';

  @override
  String get email => 'E-posta';

  @override
  String get password => 'Şifre';

  @override
  String get forgotPassword => 'Şifremi unuttum';

  @override
  String get signIn => 'Giriş Yap';

  @override
  String get orDivider => 'veya';

  @override
  String get continueDemo => 'Demo olarak devam et';

  @override
  String get noAccountSignUp => 'Hesabın yok mu? Kayıt ol';

  @override
  String get demoLoginHint => 'Demo giriş: admin / admin';

  @override
  String get validEmailError => 'Geçerli e-posta girin';

  @override
  String get enterPasswordError => 'Şifre girin';

  @override
  String get signInFailed =>
      'Giriş yapılamadı. Bilgileri kontrol edin veya demo modunu kullanın.';

  @override
  String get passwordReset => 'Şifre Sıfırlama';

  @override
  String get passwordResetSent =>
      'Şifre sıfırlama bağlantısı e-postana gönderildi.';

  @override
  String get passwordResetFailed =>
      'Gönderilemedi. Firebase bağlı değilse demo modunu kullanın.';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navMap => 'Harita';

  @override
  String get navConnections => 'Bağlantılar';

  @override
  String get navProfile => 'Profil';

  @override
  String get addRequest => 'Yeni İlan';

  @override
  String get greeting => 'Merhaba';

  @override
  String get greetingQuestion => 'Bugün kime yardım ediyoruz?';

  @override
  String get searchRequestsHint => 'İlan ara...';

  @override
  String get categoryAll => 'Tümü';

  @override
  String get activeRequests => 'Aktif İlanlar';

  @override
  String get sortTooltip => 'Sırala';

  @override
  String get demoMode => 'Demo Modu';

  @override
  String nearMe(String location) {
    return 'Yakınımdakiler · $location';
  }

  @override
  String get noRequestsFound => 'Uygun ilan bulunamadı';

  @override
  String get noRequestsHint =>
      'Farklı bir kategori seçebilir veya yeni ilan ekleyebilirsin.';

  @override
  String get iCanHelp => 'Yardım edebilirim';

  @override
  String get expired => 'Süresi doldu';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get darkTheme => 'Koyu Tema';

  @override
  String get language => 'Dil';

  @override
  String get languageSystem => 'Sistem dili';

  @override
  String get selectLanguage => 'Dil seç';

  @override
  String get categoryFood => 'Yemek';

  @override
  String get categoryCleaning => 'Temizlik';

  @override
  String get categoryHandcraft => 'El İşi';

  @override
  String get categoryRepair => 'Tamir';

  @override
  String get categoryLessons => 'Ders';

  @override
  String get categoryShopping => 'Alışveriş';

  @override
  String get categoryCare => 'Bakım';

  @override
  String get categoryOther => 'Diğer';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün kaldı',
      one: '1 gün kaldı',
    );
    return '$_temp0';
  }

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonEdit => 'Düzenle';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonAccept => 'Kabul Et';

  @override
  String get commonReject => 'Reddet';

  @override
  String get commonComplete => 'Tamamla';

  @override
  String get commonGiveUp => 'Vazgeç';

  @override
  String get fullName => 'Ad Soyad';

  @override
  String get enterYourName => 'Adınızı girin';

  @override
  String get location => 'Konum';

  @override
  String get category => 'Kategori';

  @override
  String get userFallback => 'Kullanıcı';

  @override
  String get requestFallback => 'İstek';

  @override
  String get signUp => 'Kayıt Ol';

  @override
  String get signUpTitle => 'Aramıza katıl';

  @override
  String get signUpSubtitle => 'Yardım iste, yardım et, güven kazan.';

  @override
  String get createAccount => 'Hesap Oluştur';

  @override
  String get signUpFailed =>
      'Kayıt başarısız. Firebase bağlı değilse demo modunu kullanın.';

  @override
  String get signUpNote =>
      'E-postan gizli kalır. Herkese açık profilinde asla gösterilmez.';

  @override
  String get newRequestTitle => 'Yeni İstek Oluştur';

  @override
  String get editRequestTitle => 'İsteği Düzenle';

  @override
  String get requestTitleLabel => 'Başlık';

  @override
  String get requestDescriptionLabel => 'Açıklama';

  @override
  String get rewardNoteLabel => 'Karşılık / teşekkür notu (opsiyonel)';

  @override
  String get durationLabel => 'Süre';

  @override
  String get create => 'Oluştur';

  @override
  String get enterTitleDescription => 'Lütfen başlık ve açıklama girin';

  @override
  String saveError(String error) {
    return 'Kayıt hatası: $error';
  }

  @override
  String get requestPublishedTitle => 'İstek yayınlandı';

  @override
  String requestPublishedBody(String title) {
    return '\"$title\" paylaşıldı.';
  }

  @override
  String get requestUpdatedTitle => 'İstek güncellendi';

  @override
  String requestUpdatedBody(String title) {
    return '\"$title\" güncellendi.';
  }

  @override
  String get requestedBy => 'İsteyen';

  @override
  String get inReturn => 'Karşılık';

  @override
  String get deadline => 'Son tarih';

  @override
  String get appTagline => 'İyilik paylaştıkça çoğalır';

  @override
  String get communityNetwork => 'Yardımlaşma Ağı';

  @override
  String get completeHelpTitle => 'Yardımı tamamla';

  @override
  String get howWasExperience => 'Deneyimin nasıldı? Puan ver:';

  @override
  String get completeAndRateTooltip => 'Tamamla ve puanla';

  @override
  String get completed => 'Tamamlandı';

  @override
  String get online => 'Çevrimiçi';

  @override
  String get noMessagesYet => 'Henüz mesaj yok — ilk mesajı sen yaz';

  @override
  String get writeMessageHint => 'Mesaj yaz...';

  @override
  String get connectionCompletedThanks => 'Bağlantı tamamlandı. Teşekkürler!';

  @override
  String chatMessageSentBody(String title) {
    return '\"$title\" sohbetine mesaj gönderdin.';
  }

  @override
  String completedWithStarsBody(String title, int stars) {
    return '\"$title\" tamamlandı ve $stars yıldız verildi.';
  }

  @override
  String get myRequests => 'İlanlarım';

  @override
  String get noRequestsYet => 'Henüz ilan oluşturmadın';

  @override
  String get noRequestsYetHint =>
      'Ana sayfadaki \"Yeni İlan\" ile başlayabilirsin.';

  @override
  String get deleteRequestTitle => 'İsteği sil?';

  @override
  String deleteRequestBody(String title) {
    return '\"$title\" kalıcı olarak silinecek.';
  }

  @override
  String get requestDeletedTitle => 'İstek silindi';

  @override
  String requestDeletedBody(String title) {
    return '\"$title\" silindi.';
  }

  @override
  String get requestClosedTitle => 'İstek kapatıldı';

  @override
  String requestClosedBody(String title) {
    return '\"$title\" kapatıldı.';
  }

  @override
  String get connectionAcceptedTitle => 'Bağlantı kabul edildi';

  @override
  String get connectionRejectedTitle => 'Bağlantı reddedildi';

  @override
  String get interestAcceptedBody => 'İlgi kabul edildi, sohbet başlayabilir.';

  @override
  String get interestRejectedBody => 'İlgi reddedildi.';

  @override
  String get statusOpen => 'Açık';

  @override
  String get statusClosed => 'Kapatıldı';

  @override
  String get statusPending => 'Bekliyor';

  @override
  String get statusActive => 'Aktif';

  @override
  String get statusRejected => 'Reddedildi';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get noNotifications => 'Henüz bildirim yok';

  @override
  String get noNotificationsHint =>
      'İstek ve bağlantı hareketlerinde burada görünür.';

  @override
  String get timeNow => 'şimdi';

  @override
  String minutesAgo(int count) {
    return '$count dk önce';
  }

  @override
  String hoursAgo(int count) {
    return '$count saat önce';
  }

  @override
  String daysAgo(int count) {
    return '$count gün önce';
  }

  @override
  String get editProfile => 'Profili Düzenle';

  @override
  String get locationDistrict => 'Konum (semt / ilçe)';

  @override
  String get skillsLabel => 'Beceriler / Yapabileceklerin';

  @override
  String get couldNotSaveRetry => 'Kaydedilemedi, tekrar deneyin.';

  @override
  String get interestSentTitle => 'İlgi gönderildi';

  @override
  String interestSentBody(String title) {
    return '\"$title\" için ilgi kaydedildi. Bağlantılar sekmesinden sohbete başlayabilirsin.';
  }

  @override
  String get interestSavedSnack =>
      'İlgi kaydedildi — Bağlantılar sekmesine eklendi.';

  @override
  String get interestFailedSnack => 'İlgi kaydedilemedi, tekrar deneyin.';

  @override
  String get requestNoLongerAvailable => 'İstek artık mevcut değil.';

  @override
  String openRequestsCount(int count) {
    return '$count açık ilan';
  }

  @override
  String get sortNewest => 'En yeni';

  @override
  String get sortEndingSoon => 'Süresi yakın';

  @override
  String get nearbyRequests => 'Yakındaki İstekler';

  @override
  String get nearbyRequestsHint =>
      'Çevrendeki istekler ve sunulanlar. Pinler tam adresi değil, yaklaşık bölgeyi gösterir.';

  @override
  String get connectionsSubtitle => 'İlgilendiğin istekler ve durumları';

  @override
  String get noConnectionsYet => 'Henüz bağlantı yok';

  @override
  String get noConnectionsHint =>
      'Bir isteğe \"Yardım edebilirim\" deyince burada görünür.';

  @override
  String get chat => 'Sohbet';

  @override
  String get statInterests => 'İlgi';

  @override
  String get statHelps => 'Yardım';

  @override
  String get statRating => 'Puan';

  @override
  String get logOut => 'Çıkış Yap';

  @override
  String get deleteAccountTitle => 'Hesabı sil?';

  @override
  String get deleteAccountBody =>
      'Hesabın, profilin, ilanların, başvuruların ve gönderdiğin mesajlar kalıcı olarak silinecek. Başkalarının sana verdiği puanlar profilin olmadan kalabilir. Bu geri alınamaz.';

  @override
  String get deleteMyAccount => 'Hesabımı Sil';

  @override
  String get cannotBeUndone => 'Bu işlem geri alınamaz';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get privacySubtitle => 'Verileriniz nasıl kullanılıyor?';

  @override
  String get privacyBody =>
      'Demo modunda tüm veriler yalnızca cihazınızda saklanır ve sunucuya gönderilmez.\n\nFirebase modunda veriler Google Firebase (Auth + Firestore) altyapısında saklanır. Konumunuz yalnızca semt/ilçe düzeyinde paylaşılır; kesin konumunuz kimseyle paylaşılmaz.';

  @override
  String get helpFaq => 'Yardım & SSS';

  @override
  String get helpFaqSubtitle => 'Sıkça sorulan sorular';

  @override
  String get helpFaqBody =>
      '• Nasıl istek oluştururum? Ana sayfadaki \"İstek Ekle\" butonunu kullan.\n• \"Yardım edebilirim\" ne yapar? İsteğe bağlantı isteği gönderir; Bağlantılar sekmesinden sohbete başlayabilirsin.\n• Yardımı nasıl tamamlarım? Sohbet ekranındaki ✓ butonuyla tamamlayıp puan verebilirsin.\n• Demo modu nedir? Sunucusuz çalışan örnek veri modudur; veriler cihazında saklanır.';

  @override
  String get aboutApp => 'Uygulama Hakkında';

  @override
  String get aboutBody =>
      'Elver — Bir el de sen ver\nSürüm 1.0.0\n\nKomşular arası yardımlaşma ve karşılıklı destek platformu. İyilik paylaştıkça çoğalır.';

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get newMessageTitle => 'Yeni mesaj';

  @override
  String get kindRequest => 'Yardım istiyorum';

  @override
  String get kindOffer => 'Sunabilirim';

  @override
  String get badgeRequest => 'İstek';

  @override
  String get badgeOffer => 'Teklif';

  @override
  String get filterRequests => 'İstekler';

  @override
  String get filterOffers => 'Teklifler';

  @override
  String get newOfferTitle => 'Teklif Oluştur';

  @override
  String get editListingTitle => 'İlanı Düzenle';

  @override
  String get iAmInterested => 'İlgileniyorum';

  @override
  String get offeredBy => 'Sunan';

  @override
  String get matchesYourSkills => 'Becerilerinle eşleşiyor';

  @override
  String get matchesYourRequest => 'İsteğinle eşleşiyor';

  @override
  String get listingPublishedTitle => 'İlan yayınlandı';

  @override
  String get listingUpdatedTitle => 'İlan güncellendi';

  @override
  String get report => 'Şikayet et';

  @override
  String get blockUser => 'Kullanıcıyı engelle';

  @override
  String get unblock => 'Engeli kaldır';

  @override
  String get blockedUsers => 'Engellenen kullanıcılar';

  @override
  String get noBlockedUsers => 'Kimseyi engellemedin.';

  @override
  String get reportListingTitle => 'Bu ilanı şikayet et';

  @override
  String get reportReasonSpam => 'Spam veya dolandırıcılık';

  @override
  String get reportReasonInappropriate => 'Uygunsuz içerik';

  @override
  String get reportReasonSafety => 'Güvenlik endişesi';

  @override
  String get reportReasonOther => 'Diğer';

  @override
  String get reportSent => 'Teşekkürler, şikayetin gönderildi. İnceleyeceğiz.';

  @override
  String blockConfirmTitle(String name) {
    return '$name engellensin mi?';
  }

  @override
  String get blockConfirmBody =>
      'İlanlarını artık görmeyeceksin. Daha sonra Ayarlar’dan engeli kaldırabilirsin.';

  @override
  String get userBlocked => 'Kullanıcı engellendi. İlanları gizlendi.';

  @override
  String get safetyTipsTitle => 'Güvende kal';

  @override
  String get safetyTipsBody =>
      'İlanlarda yalnızca tahmini bölge görünür. Mümkünse önce kamusal bir yerde buluş, birine nereye gittiğini söyle ve tam adresini yalnızca anlaştıktan ve kendini rahat hissettikten sonra sohbette paylaş. Ödeme bilgilerini asla paylaşma.';

  @override
  String get waitingForAcceptance => 'Bekleniyor';

  @override
  String get passwordTooShort => 'En az 6 karakter';

  @override
  String get signInRequired => 'Devam etmek için lütfen tekrar giriş yap.';

  @override
  String get notifApplicationReceivedTitle => 'Yeni ilgi';

  @override
  String notifApplicationReceivedBody(String actor, String listing) {
    return '$actor, “$listing” ilanınla ilgileniyor.';
  }

  @override
  String get notifApplicationAcceptedTitle => 'İlgin kabul edildi';

  @override
  String notifApplicationAcceptedBody(String listing) {
    return '“$listing” için ilgin kabul edildi. Sohbete başlayabilirsin.';
  }

  @override
  String get notifApplicationRejectedTitle => 'İlgin kabul edilmedi';

  @override
  String notifApplicationRejectedBody(String listing) {
    return '“$listing” için ilgin bu sefer kabul edilmedi.';
  }

  @override
  String get notifMessageReceivedTitle => 'Yeni mesaj';

  @override
  String notifMessageReceivedBody(String actor, String listing) {
    return '$actor, “$listing” hakkında sana mesaj gönderdi.';
  }

  @override
  String get notifHelpCompletedTitle => 'Yardım tamamlandı';

  @override
  String notifHelpCompletedBody(String actor, String listing, int stars) {
    return '$actor, “$listing” yardımını tamamlandı işaretledi ve $stars yıldız verdi.';
  }

  @override
  String get mapApproximateArea => 'Yaklaşık bölge';

  @override
  String get mapNoListings => 'Haritada henüz ilan yok';

  @override
  String mapListingsCount(int count) {
    return '$count ilan';
  }

  @override
  String mapDistanceKm(String km) {
    return '$km km uzakta';
  }

  @override
  String get mapYourArea => 'Bölgen';

  @override
  String get sortDistance => 'Önce en yakın';

  @override
  String get recentSearches => 'Son aramalar';

  @override
  String get clearRecentSearches => 'Son aramaları temizle';

  @override
  String get clearAllFilters => 'Tüm filtreleri temizle';

  @override
  String get similarListings => 'Benzer ilanlar';

  @override
  String get shareListing => 'İlanı paylaş';

  @override
  String get listingLinkCopied => 'İlan bağlantısı kopyalandı';

  @override
  String get radiusAll => 'Mesafe fark etmez';

  @override
  String radiusKm(int km) {
    return '$km km';
  }

  @override
  String get verifyEmailTitle => 'E-postanı doğrula';

  @override
  String get verifyEmailBody =>
      'Güven oluşturmak ve ilanlarında doğrulanmış rozeti almak için e-postanı onayla.';

  @override
  String get verifyEmailResend => 'E-postayı tekrar gönder';

  @override
  String get verifyEmailCheck => 'Doğruladım';

  @override
  String get verifyEmailSent =>
      'Doğrulama e-postası gönderildi. Gelen kutunu kontrol et.';

  @override
  String get verifyEmailDone => 'E-posta doğrulandı. Teşekkürler!';

  @override
  String get verifyEmailPending =>
      'Henüz doğrulanmadı. E-postadaki bağlantıyı açıp tekrar dene.';

  @override
  String get verifiedBadge => 'Doğrulanmış e-posta';

  @override
  String get profileCompleteTitle => 'Profilini tamamla';

  @override
  String get profileCompleteBody =>
      'Komşuların seni bulup güvenebilmesi için şehrini ve becerilerini ekle.';

  @override
  String get profileCompleteAction => 'Profili düzenle';

  @override
  String get placeSearchHint => 'Şehrini ara (dünya geneli)';

  @override
  String get placeSearchEmpty => 'Şehir bulunamadı. Farklı yazmayı dene.';

  @override
  String get placeSearchFailed =>
      'Şehir araması kullanılamıyor. Bağlantını kontrol et.';

  @override
  String get locationPrivacyNote =>
      'Herkese yalnızca tahmini bölgen (şehir) gösterilir. Tam adresini istersen sohbette kendin paylaşırsın.';

  @override
  String get showOriginal => 'Orijinal';

  @override
  String get showTranslation => 'Çeviri';

  @override
  String get translating => 'Çevriliyor…';

  @override
  String get settingsTranslateMessages => 'Gelen mesajları çevir';

  @override
  String get settingsTranslateSubtitle =>
      'Cihazında uygulama diline çevrilir. Yazılanı görmek için mesajdaki “Orijinal”e dokun.';

  @override
  String get continueWithGoogle => 'Google ile devam et';

  @override
  String get googleNotEnabled =>
      'Google ile giriş henüz etkin değil. Şimdilik e-posta ile gir.';

  @override
  String get accountExistsDifferent =>
      'Bu e-posta ile farklı giriş yöntemiyle açılmış bir hesap var. Önce şifrenle giriş yap.';

  @override
  String get deleteAccountFailed => 'Hesap silinemedi. Lütfen tekrar dene.';

  @override
  String get deleteNeedsRelogin =>
      'Güvenlik için çıkış yapıp tekrar giriş yap, ardından hesabını hemen sil.';

  @override
  String listingsWithinKm(int count, int km) {
    return '$km km içinde $count ilan';
  }

  @override
  String get republish => 'Tekrar yayınla';

  @override
  String incomingInterests(int count) {
    return 'Gelen ilgiler ($count)';
  }

  @override
  String get myOffersTab => 'Sunduklarım';

  @override
  String get myRequestsTab => 'Taleplerim';

  @override
  String get activeTab => 'Aktif';

  @override
  String get viewListingHint => 'İlanı görmek için dokun';

  @override
  String get notifListingExpiredTitle => 'İlanın süresi doldu';

  @override
  String notifListingExpiredBody(String listing) {
    return '“$listing” süresi doldu ve pasife alındı. Tekrar yayınlamak için dokun.';
  }

  @override
  String get cat_home_repair => 'Ev ve tamirat';

  @override
  String get cat_cleaning => 'Temizlik ve ev işleri';

  @override
  String get cat_food => 'Yemek';

  @override
  String get cat_care => 'Bakım ve refakat';

  @override
  String get cat_education => 'Eğitim ve dil';

  @override
  String get cat_tech => 'Teknoloji';

  @override
  String get cat_transport => 'Ulaşım ve taşıma';

  @override
  String get cat_vehicle => 'Araç ve bisiklet';

  @override
  String get cat_official => 'Resmi işler ve çeviri';

  @override
  String get cat_crafts => 'El işi ve üretim';

  @override
  String get cat_social => 'Spor ve sosyalleşme';

  @override
  String get cat_other => 'Diğer';

  @override
  String get skill_electrical => 'Elektrik';

  @override
  String get skill_plumbing => 'Su tesisatı';

  @override
  String get skill_painting => 'Boyama';

  @override
  String get skill_furniture_assembly => 'Mobilya montajı';

  @override
  String get skill_carpentry => 'Marangozluk';

  @override
  String get skill_locks => 'Kilit / anahtar';

  @override
  String get skill_garden => 'Bahçe işleri';

  @override
  String get skill_small_repairs => 'Küçük tamiratlar';

  @override
  String get skill_home_cleaning => 'Ev temizliği';

  @override
  String get skill_ironing => 'Ütü';

  @override
  String get skill_windows => 'Cam silme';

  @override
  String get skill_moving_help => 'Taşınma yardımı';

  @override
  String get skill_organizing => 'Ev düzenleme';

  @override
  String get skill_laundry => 'Çamaşır';

  @override
  String get skill_home_cooking => 'Ev yemeği';

  @override
  String get skill_baking => 'Pasta / börek';

  @override
  String get skill_grocery_shopping => 'Market alışverişi';

  @override
  String get skill_meal_delivery => 'Yemek teslimi';

  @override
  String get skill_special_diet => 'Özel diyet yemekleri';

  @override
  String get skill_childcare => 'Çocuk bakımı';

  @override
  String get skill_elderly_companion => 'Yaşlı refakat';

  @override
  String get skill_patient_visit => 'Hasta ziyareti';

  @override
  String get skill_pet_care => 'Evcil hayvan bakımı';

  @override
  String get skill_plant_watering => 'Bitki sulama';

  @override
  String get skill_house_sitting => 'Evde yokken göz kulak olma';

  @override
  String get skill_math => 'Matematik';

  @override
  String get skill_science => 'Fen bilimleri';

  @override
  String get skill_homework => 'Ödev yardımı';

  @override
  String get skill_exam_prep => 'Sınav hazırlık';

  @override
  String get skill_english => 'İngilizce';

  @override
  String get skill_turkish => 'Türkçe';

  @override
  String get skill_dutch => 'Hollandaca';

  @override
  String get skill_german => 'Almanca';

  @override
  String get skill_conversation_practice => 'Konuşma pratiği';

  @override
  String get skill_music => 'Müzik aleti';

  @override
  String get skill_phone_computer_help => 'Telefon / bilgisayar yardımı';

  @override
  String get skill_internet_setup => 'İnternet kurulumu';

  @override
  String get skill_software => 'Yazılım';

  @override
  String get skill_website => 'Web sitesi';

  @override
  String get skill_photo_video => 'Fotoğraf / video';

  @override
  String get skill_cv_documents => 'CV ve belge hazırlama';

  @override
  String get skill_car_transport => 'Arabayla taşıma';

  @override
  String get skill_airport_ride => 'Havaalanı götürme/getirme';

  @override
  String get skill_heavy_lifting => 'Eşya taşıma yardımı';

  @override
  String get skill_moving_transport => 'Nakliye';

  @override
  String get skill_bike_delivery => 'Bisikletle teslimat';

  @override
  String get skill_bike_repair => 'Bisiklet tamiri';

  @override
  String get skill_tire_change => 'Lastik değişimi';

  @override
  String get skill_jump_start => 'Akü takviye';

  @override
  String get skill_car_maintenance => 'Küçük araç bakımı';

  @override
  String get skill_form_filling => 'Form doldurma';

  @override
  String get skill_letter_reading => 'Mektup okuma/açıklama';

  @override
  String get skill_interpreting => 'Tercümanlık';

  @override
  String get skill_appointment_companion => 'Randevuya refakat';

  @override
  String get skill_application_help => 'Başvuru yardımı';

  @override
  String get skill_sewing => 'Dikiş';

  @override
  String get skill_clothing_repair => 'Kıyafet tamiri';

  @override
  String get skill_knitting => 'Örgü';

  @override
  String get skill_woodwork => 'Ahşap işleri';

  @override
  String get skill_handmade_gifts => 'Hediyelik yapımı';

  @override
  String get skill_walking_buddy => 'Yürüyüş arkadaşı';

  @override
  String get skill_running => 'Koşu';

  @override
  String get skill_cycling_tour => 'Bisiklet turu';

  @override
  String get skill_yoga => 'Yoga';

  @override
  String get skill_board_games => 'Oyun / kağıt oyunu';

  @override
  String get skill_chat_companion => 'Sohbet arkadaşı';

  @override
  String get bioLabel => 'Hakkımda';

  @override
  String get bioHint => 'Kendin hakkında bir iki cümle (isteğe bağlı)';

  @override
  String get languagesLabel => 'Konuştuğum diller';

  @override
  String memberSince(String date) {
    return 'Üyelik: $date';
  }

  @override
  String get reviewsLabel => 'Yorumlar';

  @override
  String get noReviewsYet => 'Henüz yorum yok';

  @override
  String get activeListingsLabel => 'Aktif ilanlar';

  @override
  String get completedHelpsLabel => 'Tamamlanan yardım';

  @override
  String get subCategoryLabel => 'Daha spesifik (isteğe bağlı)';

  @override
  String get skillsHint => 'En fazla 12 seç. Herkese açık profilinde görünür.';

  @override
  String get ratingCommentHint => 'Kısa bir yorum ekle (isteğe bağlı)';

  @override
  String get viewProfile => 'Profili gör';

  @override
  String get noActiveListings => 'Aktif ilan yok';

  @override
  String get groupActivity => 'Grup etkinliği';

  @override
  String get groupActivityHint =>
      'Birden çok kişiyi kabul et, grupça sohbet edin.';

  @override
  String get capacityLabel => 'Katılımcı sayısı';

  @override
  String get eventDateLabel => 'Etkinlik tarihi ve saati';

  @override
  String get pickDateTime => 'Tarih ve saat seç';

  @override
  String get groupChat => 'Grup sohbeti';

  @override
  String spotsUpTo(int count) {
    return 'Grup · en fazla $count kişi';
  }

  @override
  String participantsOf(int count, int capacity) {
    return '$count/$capacity katılımcı';
  }

  @override
  String get groupFull => 'Grup doldu';

  @override
  String get joinGroup => 'Gruba katıl';

  @override
  String get settingsAccount => 'Hesap';

  @override
  String get settingsPreferences => 'Tercihler';

  @override
  String get settingsPrivacySafety => 'Gizlilik ve güvenlik';

  @override
  String get settingsHelp => 'Yardım ve hakkında';

  @override
  String get joinWaitlist => 'Bekleme listesine katıl';

  @override
  String get waitlisted => 'Bekleme listesinde';

  @override
  String get waitlistSnack =>
      'Grup dolu — bekleme listesindesin. Yer açılırsa haber vereceğiz.';

  @override
  String get members => 'Üyeler';

  @override
  String get organizer => 'Düzenleyen';

  @override
  String get removeParticipant => 'Gruptan çıkar';

  @override
  String removeParticipantBody(String name) {
    return '$name gruptan çıkarılsın mı? Grup sohbetine erişimi kapanır.';
  }

  @override
  String get participantRemovedSnack => 'Katılımcı çıkarıldı.';

  @override
  String get cancelEvent => 'Etkinliği iptal et';

  @override
  String get cancelEventBody =>
      'Etkinlik iptal edilsin mi? Tüm katılımcılara bildirim gider.';

  @override
  String get eventCancelledSnack =>
      'Etkinlik iptal edildi, katılımcılara bildirildi.';

  @override
  String get rsvpComing => 'Geliyorum';

  @override
  String get rsvpNotComing => 'Gelemiyorum';

  @override
  String comingCount(int count) {
    return '$count kişi geliyor';
  }

  @override
  String get notifGroupMessageTitle => 'Yeni grup mesajı';

  @override
  String notifGroupMessageBody(String actor, String title) {
    return '$actor, $title grubuna yazdı.';
  }

  @override
  String get notifEventReminderTitle => 'Etkinlik yaklaşıyor';

  @override
  String notifEventReminderBody(String title) {
    return '$title 24 saat içinde başlıyor.';
  }

  @override
  String get notifEventCancelledTitle => 'Etkinlik iptal edildi';

  @override
  String notifEventCancelledBody(String title) {
    return '$title düzenleyen tarafından iptal edildi.';
  }

  @override
  String get notifParticipantRemovedTitle => 'Gruptan çıkarıldın';

  @override
  String notifParticipantRemovedBody(String title) {
    return '$title grubundan çıkarıldın.';
  }

  @override
  String get addPhoto => 'Fotoğraf ekle';

  @override
  String get changePhoto => 'Fotoğrafı değiştir';

  @override
  String get removePhoto => 'Kaldır';

  @override
  String get photoTooLarge =>
      'Fotoğraf sıkıştırmadan sonra bile çok büyük. Başka bir tane dene.';

  @override
  String get signInWrongCredentials => 'E-posta veya şifre hatalı.';

  @override
  String get signInTooManyAttempts =>
      'Çok fazla deneme yapıldı. Birkaç dakika bekleyip tekrar dene.';

  @override
  String get signInNetworkError =>
      'Ağ hatası. Bağlantını kontrol edip tekrar dene.';

  @override
  String get moderation => 'Moderasyon';

  @override
  String get moderationSubtitle =>
      'Şikâyetleri incele, ilan sil, kullanıcı yasakla';

  @override
  String get noReports => 'Burada şikâyet yok.';

  @override
  String get reportsOpen => 'Açık';

  @override
  String get reportsAll => 'Tümü';

  @override
  String get markReviewed => 'İncelendi işaretle';

  @override
  String get dismissReport => 'Reddet';

  @override
  String get deleteListing => 'İlanı sil';

  @override
  String get deleteListingBody =>
      'Bu ilan ve fotoğrafı kalıcı olarak silinecek.';

  @override
  String get banUser => 'Kullanıcıyı yasakla';

  @override
  String banUserBody(String name) {
    return '$name artık ilan oluşturamayacak, başvuramayacak ve mesaj gönderemeyecek.';
  }

  @override
  String get unbanUser => 'Yasağı kaldır';

  @override
  String get userBanned => 'Kullanıcı yasaklandı.';

  @override
  String get userUnbanned => 'Yasak kaldırıldı.';

  @override
  String get listingDeleted => 'İlan silindi.';

  @override
  String reportedBy(String name) {
    return 'Şikâyet eden: $name';
  }

  @override
  String reportOwner(String name) {
    return 'İlan sahibi: $name';
  }

  @override
  String get statusReviewed => 'İncelendi';

  @override
  String get statusDismissed => 'Reddedildi';

  @override
  String get completeEvent => 'Etkinliği tamamla';

  @override
  String get completeEventBody =>
      'Bu etkinlik tamamlandı olarak işaretlensin mi? Katılımcılar birbirini puanlayabilecek.';

  @override
  String get rateParticipants => 'Katılımcıları puanla';

  @override
  String get rateOrganizer => 'Organizatörü puanla';

  @override
  String get submitRatings => 'Puanları gönder';

  @override
  String get ratingsSent => 'Teşekkürler, puanların kaydedildi.';

  @override
  String get eventCompletedSnack =>
      'Etkinlik tamamlandı. Artık katılımcıları puanlayabilirsin.';

  @override
  String get notifEventCompletedTitle => 'Etkinlik tamamlandı';

  @override
  String notifEventCompletedBody(String title) {
    return '\"$title\" tamamlandı. Grup sohbetinden organizatörü puanlayabilirsin.';
  }

  @override
  String get tapStarsHint => 'Her kişi için yıldızlara dokun, sonra gönder.';

  @override
  String get viewListing => 'İlanı gör';

  @override
  String get introTitle => 'Kendini tanıt';

  @override
  String get introHint =>
      'İsteğe bağlı: ne zaman müsaitsin, ne getirebilirsin?';

  @override
  String get sendInterest => 'İlgimi gönder';

  @override
  String get startChat => 'Sohbet başlat';

  @override
  String get selectPerson => 'Seç';

  @override
  String get selectedSnack => 'Seçildi. Diğerleri bekleme listesine alındı.';

  @override
  String get statusChatting => 'Görüşülüyor';

  @override
  String get statusNotSelected => 'Seçilmedi';

  @override
  String get capacityNeedLabel => 'Kaç kişi lazım?';

  @override
  String get capacityOfferLabel =>
      'Kaç kişi katılabilir / kaç kişiye yardım edebilirsin?';

  @override
  String get capacityHint =>
      'Yerler dolunca yeni ilgilenenler bekleme listesine girer. Önce birkaç kişiyle konuşup sonra seçebilirsin.';

  @override
  String get fullBadge => 'Doldu';

  @override
  String get chatLimitReached =>
      'Bu ilan için zaten 5 açık sohbetin var. Önce birini seç veya kapat.';

  @override
  String get chatClosedNote => 'Bu görüşme kapandı.';

  @override
  String get whoCameTitle => 'Gerçekten kimler geldi?';

  @override
  String get whoCameHint => 'Sadece gelenler puanlayabilir ve puanlanabilir.';

  @override
  String get notifChatStartedTitle => 'İlan sahibi sohbet başlattı';

  @override
  String notifChatStartedBody(String title) {
    return '\"$title\" için — merhaba de ve detayları konuşun.';
  }

  @override
  String get notifNotSelectedTitle => 'Başka biri seçildi';

  @override
  String notifNotSelectedBody(String title) {
    return '\"$title\" için sahibi başka biriyle anlaştı. Bekleme listesindesin; yer açılırsa haber vereceğiz. İlgin için teşekkürler!';
  }

  @override
  String get notifSpotOpenedTitle => 'Bir yer açıldı';

  @override
  String notifSpotOpenedBody(String title) {
    return '\"$title\" için bir yer açıldı. Sahibi bekleme listesinden seninle iletişime geçebilir.';
  }

  @override
  String get removeSelected => 'Seçimi kaldır';

  @override
  String get reportReviewedSnack =>
      'İncelendi işaretlendi. Tüm şikâyetler gösteriliyor.';

  @override
  String get reportDismissedSnack =>
      'Şikâyet kapatıldı. Tüm şikâyetler gösteriliyor.';

  @override
  String get withdrawInterest => 'Geri çek';

  @override
  String get giveUpSpot => 'Yerimden vazgeç';

  @override
  String get withdrawConfirmTitle => 'Bu ilandan çekilmek istiyor musun?';

  @override
  String get withdrawConfirmBody =>
      'Sahibine haber verilecek. Yerin vardıysa bekleme listesindeki kişilere açılır.';

  @override
  String get statusWithdrawn => 'Çekildi';

  @override
  String get withdrawnSnack => 'Çekildin. Sahibine haber verildi.';

  @override
  String get notifApplicantWithdrawnTitle => 'Bir kişi çekildi';

  @override
  String notifApplicantWithdrawnBody(String title) {
    return '\"$title\" için ilgilenen bir kişi çekildi.';
  }

  @override
  String get notifListingClosedTitle => 'İlan kapandı';

  @override
  String notifListingClosedBody(String title) {
    return '\"$title\" kapandı veya süresi doldu, ilgin sona erdi. Teklifin için teşekkürler!';
  }

  @override
  String get reportReasonPhoto => 'Uygunsuz fotoğraf';

  @override
  String get photoReportChip => 'Fotoğraf şikâyeti';

  @override
  String get rateLimitReached =>
      'Bunu çok sık yapıyorsun. Biraz bekleyip tekrar dene.';

  @override
  String get blockedChatNote =>
      'Bu kişiyi engelledin, bu sohbet kapalı. Tekrar yazmak için Ayarlar’dan engeli kaldır.';

  @override
  String get clearDate => 'Tarihi temizle';

  @override
  String get appSlogan => 'Bir el de sen ver';

  @override
  String get favorites => 'Favoriler';

  @override
  String get favoriteAdd => 'Favorilere ekle';

  @override
  String get favoriteRemove => 'Favorilerden çıkar';

  @override
  String get noFavoritesYet => 'Henüz favori yok';

  @override
  String get noFavoritesHint => 'Bir ilandaki kalbe dokun, burada saklansın.';

  @override
  String get repeatWeekly => 'Her hafta tekrarla';

  @override
  String get repeatWeeklyHint =>
      'Süresi dolunca ilan aynı süreyle otomatik yeniden yayınlanır.';

  @override
  String get notifListingRepublishedTitle => 'İlanın yeniden yayınlandı';

  @override
  String get previewYou => 'Sen';

  @override
  String notifListingRepublishedBody(String title) {
    return '\"$title\" haftalık tekrar açık olduğu için otomatik yeniden yayınlandı.';
  }

  @override
  String timeMinutesAgo(int m) {
    return '$m dk';
  }

  @override
  String timeHoursAgo(int h) {
    return '$h sa';
  }

  @override
  String timeDaysAgo(int d) {
    return '$d g';
  }

  @override
  String get sendMessage => 'Mesaj gönder';

  @override
  String get clearSearch => 'Aramayı temizle';

  @override
  String get decreaseCapacity => 'Kapasiteyi azalt';

  @override
  String get increaseCapacity => 'Kapasiteyi artır';

  @override
  String get chatToday => 'Bugün';

  @override
  String get chatYesterday => 'Dün';

  @override
  String get messageCopied => 'Mesaj kopyalandı';

  @override
  String get linkCopied => 'Bağlantı kopyalandı';

  @override
  String get errorStateTitle => 'Bir şeyler ters gitti';

  @override
  String get errorStateHint => 'Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get commonRetry => 'Tekrar dene';

  @override
  String get listingDraftRestored => 'Taslak geri yüklendi';

  @override
  String get discardDraft => 'Taslağı sil';

  @override
  String titleTooShort(int min) {
    return 'Başlık en az $min karakter olmalı';
  }

  @override
  String descriptionTooShort(int min) {
    return 'Açıklama en az $min karakter olmalı';
  }

  @override
  String get onboardingExploreDemo => 'Önce demoyu keşfet';

  @override
  String get onboardingNotifTitle => 'Haberdar ol';

  @override
  String get onboardingNotifBody =>
      'İlanının süresi dolmadan ve katıldığın grup etkinliklerinden önce nazik bir hatırlatma al — spam yok, sadece kendi hareketlerin.';

  @override
  String get onboardingNotifEnable => 'Bildirimleri aç';

  @override
  String get onboardingNotifLater => 'Şimdi değil';

  @override
  String get exportData => 'Verilerimi dışa aktar';

  @override
  String get exportDataSubtitle =>
      'Profil, ilanlar, başvurular ve favoriler (JSON)';

  @override
  String exportDataCopied(String size) {
    return 'Verilerin JSON olarak kopyalandı ($size). Güvenli bir yere yapıştır.';
  }

  @override
  String exportDataDownloaded(String size) {
    return 'Verilerin JSON olarak indirildi ($size).';
  }

  @override
  String get exportDataFailed => 'Dışa aktarılamadı. Lütfen tekrar dene.';

  @override
  String feedShowMore(int count) {
    return '$count tane daha göster';
  }
}
