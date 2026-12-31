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
  String get commonLoading => 'Yükleniyor…';

  @override
  String get onboarding1Title => 'Yardım istemek çok kolay';

  @override
  String get onboarding1Body =>
      'İhtiyacını kısaca anlat, kategorisini seç ve paylaş. Mahallendeki insanlar seni görsün.';

  @override
  String get onboarding2Title => 'Paylaş, eşleş, yardımlaş';

  @override
  String get onboarding2Body =>
      'Paylaşabileceğin şeyi teklif et ve isteklere ilgi göster. Kiminle sohbet edeceğini sahibi seçer, sonra ayrıntıları birlikte netleştirirsiniz.';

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
  String get requestTitleLabel => 'Başlık';

  @override
  String get requestDescriptionLabel => 'Açıklama';

  @override
  String get eventDateInTextHint =>
      'Buluşma veya etkinlik mi? Tarih ve saati buraya metne yaz.';

  @override
  String get rewardNoteLabel => 'Karşılık (opsiyonel)';

  @override
  String get durationLabel => 'Süre';

  @override
  String get create => 'Oluştur';

  @override
  String saveError(String error) {
    return 'Kayıt hatası: $error';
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
  String get completeHelpTitle => 'Yardımı tamamla';

  @override
  String get howWasExperience => 'Deneyimin nasıldı? Puan ver:';

  @override
  String get completeAndRateTooltip => 'Tamamla ve puanla';

  @override
  String get completed => 'Tamamlandı';

  @override
  String get noMessagesYet => 'Henüz mesaj yok — ilk mesajı sen yaz';

  @override
  String get writeMessageHint => 'Mesaj yaz...';

  @override
  String get connectionCompletedThanks => 'Bağlantı tamamlandı. Teşekkürler!';

  @override
  String get ownListingHint => 'Bu senin kendi ilanın';

  @override
  String get ownListingManage => 'İlanlarım’da yönet';

  @override
  String get reviewInterest => 'İlgiyi incele';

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
  String get connectionAcceptedTitle => 'Bağlantı kabul edildi';

  @override
  String get connectionRejectedTitle => 'Bağlantı reddedildi';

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
  String get skillsLabel => 'Beceriler / Yapabileceklerin';

  @override
  String get couldNotSaveRetry => 'Kaydedilemedi, tekrar deneyin.';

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
      'Çevrendeki istekler ve yardım teklifleri. Pinler tam adresi değil, yaklaşık bölgeyi gösterir.';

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
      'Hesabın, profilin, ilanların, başvuruların ve gönderdiğin mesajlar kalıcı olarak silinecek. Sahibi olduğun topluluklar en eski moderatöre/üyeye geçer (tek üye sensen silinir). Başkalarının sana verdiği puanlar profilin olmadan kalabilir. Bu geri alınamaz.';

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
      'Demo modunda her şey cihazında kalır, sunucuya hiçbir şey gönderilmez.\n\nHesapla verilerin Google Firebase\'de (Auth + Firestore) saklanır. E-postan gizlidir, herkese açık profilinde gösterilmez; yalnızca yaklaşık mahalle bölgesi gösterilir, kesin adres veya sokak numarası asla — adresi yalnızca istersen sohbette paylaş.\n\nBaşkalarının ilan ve mesajları desteklenen yerlerde cihazında çevrilir. Verilerin hesabında saklanır. Hesabını Ayarlar\'dan silebilirsin; silme profilini, ilanlarını, başvurularını ve gönderdiğin mesajları kaldırır.';

  @override
  String get helpFaq => 'Yardım & SSS';

  @override
  String get helpFaqSubtitle => 'Sıkça sorulan sorular';

  @override
  String get helpFaqBody =>
      '• Nasıl ilan oluştururum? Ana sayfadaki “Yeni ilan”ı kullan.\n• “Yardım edebilirim” ne yapar? İlginı (isteğe bağlı tanıtımla) gönderir. Sahibi birkaç kişiyle sohbet edip yeri kimin alacağını seçer — durumu Bağlantılar\'dan takip et.\n• Grup dolu mu? Bekleme listesine katılmak sıranı korur; yer açılırsa sahibi seninle iletişime geçebilir.\n• Yardımı nasıl tamamlarım? Sohbette tamamla düğmesine dokun; puan vermek isteğe bağlıdır.\n• Konumum neden yaklaşık? Yalnızca mahalle bölgen herkese açıktır. Kesin adresi yalnızca istersen sohbette paylaş.\n• Demo modu nedir? Yalnızca cihazındaki örnek veriler; gerçekten bağlanmak için hesap oluştur.';

  @override
  String get aboutApp => 'Uygulama Hakkında';

  @override
  String get aboutBody =>
      'Elver — Bir el de sen ver\n\nKomşular arası yardımlaşma platformu. Yardım iste, paylaşabileceğin şeyi teklif et; iyilik paylaştıkça çoğalsın.';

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
  String get kindRequest => 'Yardım istiyorum';

  @override
  String get kindOffer => 'Teklif edebilirim';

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
  String get offeredBy => 'Teklif eden';

  @override
  String get matchesYourSkills => 'Becerilerinle eşleşiyor';

  @override
  String get matchesYourRequest => 'İsteğinle eşleşiyor';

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
  String get placeSearchHint => 'Sokak, mahalle veya şehir arayın';

  @override
  String get placeSearchEmpty => 'Yer bulunamadı. Farklı bir yazım deneyin.';

  @override
  String get placeSearchFailed =>
      'Yer araması kullanılamıyor. Bağlantınızı kontrol edin.';

  @override
  String get locationPrivacyNote =>
      'Herkese açık yalnızca sokak bölgeniz, mahalleniz ve şehriniz gösterilir — kapı numaranız veya tam adresiniz asla. Tam adresinizi yalnızca isterseniz sohbette paylaşın.';

  @override
  String get useMyLocation => 'Konumumu kullan';

  @override
  String get locatingArea => 'Bölgeniz bulunuyor…';

  @override
  String get detectedAreaTitle => 'Algılanan bölge';

  @override
  String get useDetectedArea => 'Bu bölgeyi kullan';

  @override
  String get locationDenied =>
      'Konum izni reddedildi. Bunun yerine sokağınızı veya mahallenizi arayın.';

  @override
  String get locationUnavailable =>
      'Konum şu anda kullanılamıyor. Bunun yerine sokağınızı veya mahallenizi arayın.';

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
  String get myOffersTab => 'Tekliflerim';

  @override
  String get myRequestsTab => 'Taleplerim';

  @override
  String get activeTab => 'Aktif';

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
      'Seçilen katılımcılar grup sohbeti paylaşır, birlikte tamamlar. Kapasite ayrıdır: çok yardımcı bire bir de çalışabilir.';

  @override
  String get groupChat => 'Grup sohbeti';

  @override
  String spotsUpTo(int count) {
    return 'En fazla $count kişi';
  }

  @override
  String participantsOf(int count, int capacity) {
    return '$count/$capacity katılımcı';
  }

  @override
  String get groupFull => 'Grup doldu';

  @override
  String get joinGroup => 'Katılma isteği gönder';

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
      'Bekleme listesindesin. Yer açılırsa sahibi oradan seninle iletişime geçebilir.';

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
  String get notifGroupMessageTitle => 'Yeni grup mesajı';

  @override
  String notifGroupMessageBody(String actor, String title) {
    return '$actor, $title grubuna yazdı.';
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
  String get deleteReportedContent => 'Bildirilen içeriği sil';

  @override
  String get deleteReportedContentBody =>
      'Bildirilen içerik kalıcı olarak silinecek.';

  @override
  String get reportedContentDeleted => 'Bildirilen içerik silindi.';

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
      'Önce 5 kişiye kadar ilgilenenle konuşup sonra seçebilirsin. İlan yerler dolana kadar açık kalır; diğerleri ancak o zaman bekleme listesine girer.';

  @override
  String get fullBadge => 'Doldu';

  @override
  String get capacityUnlimited => 'Sınırsız';

  @override
  String get unlimitedBadge => '∞ Sınırsız';

  @override
  String get capacityUnlimitedHint =>
      'İlgilenen herkes seçilebilir ve seninle bire bir sohbet edebilir; 5 sohbet sınırı yok. İlan hiç dolmaz, kimse bekleme listesine girmez.';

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
  String get appSlogan => 'Bir el de sen ver';

  @override
  String get heroHeadline => 'Bir el de sen ver.\nKomşuna yardım et.';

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
  String get repeatWeekly => 'Süresi dolunca otomatik yeniden yayınla';

  @override
  String get repeatWeeklyHint =>
      'Süresi dolunca ilan aynı süreyle otomatik yeniden yayınlanır.';

  @override
  String get notifListingRepublishedTitle => 'İlanın yeniden yayınlandı';

  @override
  String get previewYou => 'Sen';

  @override
  String notifListingRepublishedBody(String title) {
    return '\"$title\" otomatik yeniden yayınlama açık olduğu için otomatik yeniden yayınlandı.';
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
  String get copyMessage => 'Mesajı kopyala';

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
      'İlanının süresi dolmadan nazik bir hatırlatma al — spam yok, sadece kendi hareketlerin.';

  @override
  String get onboardingNotifEnable => 'Bildirimleri aç';

  @override
  String get onboardingNotifLater => 'Şimdi değil';

  @override
  String feedShowMore(int count) {
    return '$count tane daha göster';
  }

  @override
  String get sendPhoto => 'Fotoğraf gönder';

  @override
  String get photoPreview => '📷 Fotoğraf';

  @override
  String get connFilterActive => 'Aktif';

  @override
  String get connFilterWaiting => 'Bekleyen';

  @override
  String get connFilterFinished => 'Biten';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get signUpEmailInUse =>
      'Bu e-postayla zaten bir hesap var. Giriş yapmayı dene.';

  @override
  String get signUpWeakPassword =>
      'Bu şifre çok zayıf. En az 6 karakter kullan, mümkünse daha uzun.';

  @override
  String get signUpInvalidEmail => 'Bu e-posta adresi geçerli görünmüyor.';

  @override
  String get signUpPrivacyPrefix => 'Hesap oluşturarak şunu kabul edersin: ';

  @override
  String get sessionExpired => 'Oturumun sona erdi. Lütfen tekrar giriş yap.';

  @override
  String get radiusNeedsLocation => 'Mesafe filtresi için önce şehrini ayarla.';

  @override
  String get setMyCity => 'Şehrimi ayarla';

  @override
  String get ownStatusPending =>
      'İlgin gönderildi — sahibinin yanıtı bekleniyor.';

  @override
  String get ownStatusChatting =>
      'Bu ilan hakkında sahibiyle sohbet ediyorsun.';

  @override
  String get ownStatusActive => 'Bu ilan için seçildin.';

  @override
  String get ownStatusWaitlisted => 'Bu ilanın bekleme listesindesin.';

  @override
  String get ownStatusCompleted => 'Bu bağlantı tamamlandı.';

  @override
  String get ownStatusEnded => 'Bu ilana ilgin sona erdi.';

  @override
  String get placeRequired =>
      'Komşuların tahmini bölgeyi bilmesi için mahalleni veya şehrini seç.';

  @override
  String get kindCapacityLocked =>
      'Kişiler seçiliyken tür ve kapasite kilitli. Değiştirmek için önce seçimi kaldır.';

  @override
  String get photoUploadFailedRetry =>
      'İlanın kaydedildi ama fotoğraf yüklenemedi. Fotoğrafı tekrar denemek için yeniden kaydet; kopya oluşturulmayacak.';

  @override
  String get actionFailedRetry =>
      'Bu işlem olmadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get listingClosedSnack => 'İlan kapatıldı.';

  @override
  String get listingDeletedSnack => 'İlan silindi.';

  @override
  String get listingRepublishedSnack => 'İlan yeniden yayınlandı.';

  @override
  String chatWithPartner(String name) {
    return '$name ile sohbet';
  }

  @override
  String get partnerIntroLabel => 'Tanıtım mesajı';

  @override
  String get skipRating => 'Puan vermeden tamamla';

  @override
  String get ratingPickStars =>
      'Puan vermek için bir yıldıza dokun ya da puansız tamamla.';

  @override
  String notifHelpCompletedNoStarsBody(String actor, String listing) {
    return '$actor, “$listing” ilanını tamamlandı olarak işaretledi.';
  }

  @override
  String get groupComposerClosed =>
      'Bu grup sohbetinde yalnızca seçilen katılımcılar yazabilir.';

  @override
  String get notifEventNoShowTitle => 'Katılmadın olarak işaretlendi';

  @override
  String notifEventNoShowBody(String title) {
    return 'Düzenleyen, “$title” etkinliğine katılmadığını işaretledi; bu yüzden yerin sona erdi. Yanlışsa düzenleyenle iletişime geç.';
  }

  @override
  String get markAllRead => 'Tümünü okundu işaretle';

  @override
  String get deleteNotification => 'Bildirimi sil';

  @override
  String get clearReadNotifications => 'Okunanları temizle';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get notifReminders => 'Süre hatırlatmaları';

  @override
  String get notifRemindersSubtitle =>
      'İlanının süresi dolmadan cihaz içi hatırlatmalar. Uygulama içi bildirimler her zaman gelen kutunda kalır.';

  @override
  String get changePassword => 'Şifreyi değiştir';

  @override
  String get currentPassword => 'Mevcut şifre';

  @override
  String get newPassword => 'Yeni şifre';

  @override
  String get passwordChanged => 'Şifren değiştirildi.';

  @override
  String get passwordChangeFailed =>
      'Şifre değiştirilemedi. Mevcut şifreni kontrol edip tekrar dene.';

  @override
  String get passwordChangeGoogleOnly =>
      'Google ile giriş yapıyorsun; değiştirilecek bir Elver şifren yok.';

  @override
  String appVersion(String version) {
    return 'Elver v$version';
  }

  @override
  String get demoSignUpCta => 'Ücretsiz hesap oluştur';

  @override
  String get demoBannerBody =>
      'Örnek verileri inceliyorsun. Gerçekten paylaşmak ve bağlanmak için hesap oluştur.';

  @override
  String get demoOwnerReplied =>
      'Demo: sahibi yanıt verdi ve seninle sohbet başlattı.';

  @override
  String get browseListings => 'İlanlara göz at';

  @override
  String get yourListing => 'Senin ilanın';

  @override
  String get mapTilesFailed =>
      'Harita karoları yüklenemedi. Bağlantını kontrol et; iğneler ve ilanlar hâlâ çalışır.';

  @override
  String get listingLinkUnavailable =>
      'Bu ilan bağlantısı artık kullanılamıyor.';

  @override
  String get listingLinkBlocked =>
      'Bu ilan engellediğin birine ait, bu yüzden gizli kalıyor.';

  @override
  String get sendFile => 'Dosya gönder';

  @override
  String get filePreview => '📎 Dosya';

  @override
  String get fileTooLarge =>
      'Dosya çok büyük. Sohbet dosyaları en fazla 700 KB olabilir.';

  @override
  String get fileTypeNotAllowed =>
      'Bu dosya türü gönderilemez. 700 KB’a kadar belge, görsel, ses ve zip gönderilebilir.';

  @override
  String get fileOpenFailed => 'Dosya açılamadı.';

  @override
  String get fileDownloadHint => 'Açmak veya indirmek için dokun';

  @override
  String get mapZoomIn => 'Yakınlaştır';

  @override
  String get mapResetNorth => 'Kuzeyi sıfırla';

  @override
  String get mapZoomOut => 'Uzaklaştır';

  @override
  String mapClusterCount(int count) {
    return 'Burada $count ilan var. Yakınlaştırmak için dokun.';
  }

  @override
  String mapPinLabel(String title, String location) {
    return '$title, $location';
  }

  @override
  String get chatPhotoLabel => 'Fotoğraf mesajı. Tam ekran için dokun.';

  @override
  String get messageActionsHint => 'Mesaj işlemleri için uzun bas';

  @override
  String resultsCappedNote(int count) {
    return 'En yeni $count kayıt gösteriliyor. Daha eskiler yüklenmiyor.';
  }

  @override
  String get mapListView => 'Liste görünümü';

  @override
  String get photosLabel => 'Fotoğraflar (en fazla 4)';

  @override
  String get photosTotalTooLarge =>
      'Bu fotoğraflar birlikte çok büyük. Birini kaldırın veya daha küçüklerini seçin.';

  @override
  String get photoGalleryLabel => 'İlan fotoğrafları';

  @override
  String typingIndicator(String name) {
    return '$name yazıyor…';
  }

  @override
  String get typingGeneric => 'Yazıyor…';

  @override
  String get seenLabel => 'Görüldü';

  @override
  String seenByCount(int count) {
    return '$count kişi gördü';
  }

  @override
  String get sentLabel => 'Gönderildi';

  @override
  String get settingsPresence => 'Yazıyor ve okundu bilgisi';

  @override
  String get settingsPresenceSubtitle =>
      'Yazdığınızda ve mesajları okuduğunuzda gösterilsin. Kapatırsanız başkalarınınki de gizlenir.';

  @override
  String get savedSearches => 'Kayıtlı aramalar';

  @override
  String get saveSearch => 'Bu aramayı kaydet';

  @override
  String get savedSearchSaved =>
      'Arama kaydedildi. Yeni eşleşmeler bildirimlerinizde görünür.';

  @override
  String get savedSearchDeleted => 'Kayıtlı arama silindi.';

  @override
  String get savedSearchEmpty => 'Henüz kayıtlı arama yok';

  @override
  String get savedSearchEmptyHint =>
      'Akışı filtreleyin, sonra yeni eşleşen ilanlardan haberdar olmak için yer imine dokunun.';

  @override
  String get savedSearchAlertsHint =>
      'Uygulamayı açtığınızda kontrol edilir; yeni eşleşmeler Bildirimlere düşer.';

  @override
  String get notifSavedSearchTitle => 'Kayıtlı aramanıza yeni ilan';

  @override
  String notifSavedSearchBody(String title) {
    return '\"$title\" kayıtlı aramanızla eşleşiyor.';
  }

  @override
  String get notifCommunityJoinRequestTitle => 'Yeni katılım isteği';

  @override
  String notifCommunityJoinRequestBody(String actor, String title) {
    return '$actor, \"$title\" topluluğuna katılmak istiyor.';
  }

  @override
  String get notifCommunityJoinApprovedTitle => 'Katılım isteği onaylandı';

  @override
  String notifCommunityJoinApprovedBody(String title) {
    return 'Artık \"$title\" topluluğunun üyesisiniz.';
  }

  @override
  String get notifCommunityJoinRejectedTitle => 'Katılım isteği reddedildi';

  @override
  String notifCommunityJoinRejectedBody(String title) {
    return '\"$title\" topluluğuna katılım isteğiniz reddedildi.';
  }

  @override
  String get inviteFriends => 'Arkadaşlarını davet et';

  @override
  String get inviteSubtitle => 'Elver, tanıdığınız komşularla en iyi çalışır';

  @override
  String get inviteMessage =>
      'Elver\'e katıl — bir el de sen ver. Yardım iste, yardım teklif et, komşularınla tanış.';

  @override
  String get inviteCopyLink => 'Davet bağlantısını kopyala';

  @override
  String get inviteLinkCopied => 'Davet bağlantısı kopyalandı.';

  @override
  String get inviteQrHint =>
      'Bir komşunuz Elver\'i açmak için bu kodu tarasın.';

  @override
  String get referralQuestion => 'Elver\'i nereden duydunuz? (isteğe bağlı)';

  @override
  String get referralNone => 'Belirtmek istemiyorum';

  @override
  String get referralFriend => 'Bir arkadaş veya komşu';

  @override
  String get referralQr => 'QR kod';

  @override
  String get referralPoster => 'Afiş / el ilanı';

  @override
  String get referralSocial => 'Sosyal medya';

  @override
  String get referralInvite => 'Davet bağlantısı';

  @override
  String get referralOther => 'Diğer';

  @override
  String get metricsTitle => 'Pilot metrikleri';

  @override
  String get adminAuditTitle => 'Yönetici erişim kaydı';

  @override
  String get metricsUsers => 'Kullanıcılar';

  @override
  String get metricsListings => 'İlanlar';

  @override
  String get metricsOpenListings => 'Şu an açık';

  @override
  String get metricsOffers => 'Teklifler';

  @override
  String get metricsRequests => 'İstekler';

  @override
  String get metricsApplications => 'İlgiler';

  @override
  String get metricsMatches => 'Eşleşmeler';

  @override
  String get metricsCompleted => 'Tamamlanan yardımlar';

  @override
  String get metricsResponseRate => 'Yanıt oranı';

  @override
  String get metricsCompletionRate => 'Tamamlanma oranı';

  @override
  String get metricsReferrals => 'Kayıt kaynakları';

  @override
  String get languageSelectTitle => 'Dilinizi seçin';

  @override
  String get languageSelectSubtitle =>
      'Bunu Ayarlar\'dan istediğiniz zaman değiştirebilirsiniz.';

  @override
  String get languageContinue => 'Devam et';

  @override
  String get installApp => 'Elver\'i yükle';

  @override
  String get installAppSubtitle => 'Elver\'i ana ekranınıza ekleyin';

  @override
  String get installIosTitle => 'Elver\'i Ana Ekranınıza ekleyin';

  @override
  String get installIosSteps =>
      '1. Safari\'de Paylaş düğmesine dokunun (oklu kare).\n2. Aşağı kaydırıp \"Ana Ekrana Ekle\"ye dokunun.\n3. \"Ekle\"ye dokunun — Elver artık uygulama gibi açılır.';

  @override
  String get installManualTitle => 'Elver\'i uygulama olarak yükleyin';

  @override
  String get installManualSteps =>
      '1. Chrome adres çubuğunun sağ ucundaki yükleme simgesine tıklayın ya da ⋮ menüsünü açın (Android\'de de aynı menü).\n2. \"Elver\'i yükle…\" / \"Uygulamayı yükle\"yi seçin — \"Kısayol oluştur\"u değil.\n3. Elver kendi simgesiyle kendi uygulama penceresinde açılır. APK ya da kurulum dosyası inmez; web uygulaması kurulumu normalde böyledir.';

  @override
  String get installHintBody =>
      'Hızlı erişim için Elver\'i ana ekranınıza ekleyin.';

  @override
  String get installNow => 'Yükle';

  @override
  String get installDismiss => 'Şimdi değil';

  @override
  String get inviteQrShare => 'QR kodu göster ve paylaş';

  @override
  String get platformCardSubtitle =>
      'QR kodu paylaşın ya da Elver\'i Android, iPhone ve web\'de açın.';

  @override
  String get platformPlaySoon => 'Google Play — yakında';

  @override
  String get platformPlayGet => 'Google Play\'den indir';

  @override
  String get platformIosWeb => 'iPhone / Web — Elver\'i aç';

  @override
  String get mapLockRotation => 'Harita döndürmeyi kilitle (kuzey yukarı)';

  @override
  String get mapUnlockRotation => 'Harita döndürme kilidini aç';

  @override
  String get selectAllReports => 'Tümünü seç';

  @override
  String selectedReportsCount(int count) {
    return '$count seçildi';
  }

  @override
  String get bulkMarkReviewed => 'İncelendi işaretle';

  @override
  String get bulkDismiss => 'Reddet';

  @override
  String get bulkClearSelection => 'Temizle';

  @override
  String bulkDoneSnack(int count) {
    return '$count rapor güncellendi.';
  }

  @override
  String get reportHistoryTitle => 'Rapor geçmişi';

  @override
  String historyAboutUser(String name) {
    return '$name hakkındaki raporlar';
  }

  @override
  String historyByUser(String name) {
    return '$name tarafından yapılan raporlar';
  }

  @override
  String get historyForListing => 'Bu ilan için raporlar';

  @override
  String get historyEmpty => 'Bu geçmişte rapor yok.';

  @override
  String get warnUser => 'Kullanıcıyı uyar';

  @override
  String warnUserTitle(String name) {
    return '$name kullanıcısını uyar';
  }

  @override
  String get warnReasonLabel => 'Sebep';

  @override
  String get warnNoteLabel => 'Not (isteğe bağlı)';

  @override
  String get warnNoteHint => 'Uyarıyla birlikte kullanıcıya gösterilir';

  @override
  String get warnSend => 'Uyarıyı gönder';

  @override
  String get warnSentSnack => 'Uyarı gönderildi.';

  @override
  String warningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uyarı',
      one: '1 uyarı',
      zero: 'Uyarı yok',
    );
    return '$_temp0';
  }

  @override
  String get warningsHistoryTitle => 'Uyarılar';

  @override
  String get warnReasonSpam => 'Spam veya tekrarlı paylaşım';

  @override
  String get warnReasonInappropriate => 'Uygunsuz davranış';

  @override
  String get warnReasonSafety => 'Güvenlik endişesi';

  @override
  String get warnReasonMisleading => 'Yanıltıcı ilan';

  @override
  String get warnReasonNoShow => 'Randevuya gelmedi';

  @override
  String get warnReasonOther => 'Diğer';

  @override
  String get notifAdminWarningTitle => 'Elver ekibinden bir uyarı';

  @override
  String notifAdminWarningBody(String reason) {
    return 'Sebep: $reason. Herkesin kendini güvende hissetmesi için lütfen topluluk kurallarına uyun.';
  }

  @override
  String get templatePickerTitle => 'Şablondan başla';

  @override
  String get templatePickerHint =>
      'Birini seçip yayınlamadan önce düzenleyin — hiçbir şey otomatik yayınlanmaz.';

  @override
  String get templateAppliedSnack =>
      'Şablon dolduruldu — kendinize göre düzenleyin.';

  @override
  String get templateReplaceTitle => 'Yazdıklarınız değiştirilsin mi?';

  @override
  String get templateReplaceBody =>
      'Şablon, mevcut başlık ve açıklamanın yerini alacak.';

  @override
  String get tplGroceriesRequestTitle => 'Bu hafta market alışverişinde yardım';

  @override
  String get tplGroceriesRequestDesc =>
      'Bu hafta markete gidemiyorum. Yakınlarda biri benim için küçük bir poşet alışveriş yapabilir mi? Listeyi paylaşırım, ücretini hemen öderim.';

  @override
  String get tplLadderBorrowTitle => 'Bir günlüğüne merdiven ödünç almak';

  @override
  String get tplLadderBorrowDesc =>
      'Bu hafta sonu evde küçük bir iş için merdivene ihtiyacım var. Sizinkini bir günlüğüne ödünç alabilir miyim? Gelip alırım, temiz şekilde geri getiririm.';

  @override
  String get tplMovingHelpTitle => 'Taşınma kutuları için ekstra eller';

  @override
  String get tplMovingHelpDesc =>
      'Yakınlara taşınıyorum, yaklaşık iki saat kutu ve birkaç parça mobilya taşımak için yardıma ihtiyacım var. İçecek ve atıştırmalıklar benden.';

  @override
  String get tplLanguagePracticeTitle => 'Birlikte konuşma pratiği';

  @override
  String get tplLanguagePracticeDesc =>
      'Dili öğreniyorum ve haftada bir kahve eşliğinde konuşma pratiği yapmak isterim. Karşılığında sizin de benim dilimde pratik yapmanıza yardım ederim.';

  @override
  String get tplSoupSharingTitle => 'Paylaşılacak fazladan çorba';

  @override
  String get tplSoupSharingDesc =>
      'Her hafta büyük bir tencere çorba pişiriyorum ve hep fazladan porsiyon kalıyor. Bir kapla uğrayıp evinize götürün — bir şey getirmenize gerek yok.';

  @override
  String get tplWalkingGroupTitle => 'Pazar yürüyüş grubu';

  @override
  String get tplWalkingGroupDesc =>
      'Her pazar sabahı yavaş tempoda yaklaşık bir saat birlikte yürüyor, kahveyle bitiriyoruz. Köpekler dahil herkes davetlidir.';

  @override
  String get tplBikeRepairTitle => 'Bisiklet tamirinde yardım edebilirim';

  @override
  String get tplBikeRepairDesc =>
      'Patlak lastik, gevşek fren veya gıcırdayan zincir mi? Bisikletinizi getirin, temel tamirleri birlikte yapalım. Aletler benden, yedek parçalar sizden.';

  @override
  String get tplToolsOfferTitle => 'Aletlerimi ödünç alın';

  @override
  String get tplToolsOfferDesc =>
      'Birkaç günlüğüne ödünç alabileceğiniz matkabım, merdivenim ve temel el aletlerim var. Neye, ne zaman ihtiyacınız olduğunu yazmanız yeterli.';

  @override
  String get tplLanguageHelpTitle => 'Dil yardımı ve sohbet';

  @override
  String get tplLanguageHelpDesc =>
      'Konuşma pratiği yapmanıza, mektupları birlikte okumaya veya bir randevuya hazırlanmanıza yardım etmekten mutluluk duyarım. Yakındaki bir kafede buluşabiliriz.';

  @override
  String get tplChildcareSwapTitle => 'Başka bir aileyle çocuk bakımı değişimi';

  @override
  String get tplChildcareSwapDesc =>
      'Yakındaki bir aileyle ara sıra çocuk bakımı değişimi yapmak isteriz: bir akşam biz sizin çocuklarınıza bakalım, başka bir akşam siz bizimkilere. Önce tanışıp uyup uymadığına bakalım.';

  @override
  String get communitiesTitle => 'Topluluklar';

  @override
  String get communitiesSubtitle => 'Yakınındaki mahalle grupları';

  @override
  String get myCommunities => 'Topluluklarım';

  @override
  String get discoverCommunities => 'Keşfet';

  @override
  String get createCommunity => 'Topluluk oluştur';

  @override
  String get editCommunity => 'Topluluğu düzenle';

  @override
  String get communityName => 'Topluluk adı';

  @override
  String get communityNameHint => 'örn. Strijp Komşuları';

  @override
  String get communityArea => 'Yaklaşık bölge';

  @override
  String get communityAreaHint =>
      'örn. Strijp, Eindhoven — yalnızca mahalle, kesin adres yok';

  @override
  String get communityDescription => 'Açıklama';

  @override
  String get communityDescriptionHint =>
      'Bu topluluk birbirine hangi konularda yardım ediyor?';

  @override
  String get communityNameRequired => 'Topluluğa bir ad ver.';

  @override
  String get communityAreaRequired =>
      'Yaklaşık bir bölge ekle (mahalle veya şehir).';

  @override
  String communityMembersCount(int count) {
    return '$count üye';
  }

  @override
  String get communityJoined => 'Üyesin';

  @override
  String get joinCommunity => 'Katıl';

  @override
  String get leaveCommunity => 'Ayrıl';

  @override
  String get communityOwner => 'Sahibi';

  @override
  String get communityModerator => 'Moderatör';

  @override
  String get makeModerator => 'Moderatör yap';

  @override
  String get removeModerator => 'Moderatörlüğü kaldır';

  @override
  String get removeMember => 'Üyeyi çıkar';

  @override
  String get communityMembersTitle => 'Üyeler';

  @override
  String get communityAnnouncements => 'Duyurular';

  @override
  String get postAnnouncement => 'Duyuru yayınla';

  @override
  String get announcementTitle => 'Duyuru başlığı';

  @override
  String get announcementBody => 'Duyuru';

  @override
  String get noAnnouncements => 'Henüz duyuru yok.';

  @override
  String get announcementsMembersOnly =>
      'Duyuruları okumak için bu topluluğa katıl.';

  @override
  String get communityListingsMembersOnly =>
      'Bu topluluğun ilanlarını görmek için topluluğa katıl.';

  @override
  String get communityListings => 'Bu topluluktaki ilanlar';

  @override
  String get noCommunityListings => 'Henüz ilan yok. İlk ilanı sen yayınla!';

  @override
  String get communitySearchHint => 'Topluluk veya bölge ara…';

  @override
  String get noCommunitiesFound => 'Topluluk bulunamadı';

  @override
  String get noCommunitiesHint =>
      'Başka bir arama dene veya mahallen için ilk topluluğu oluştur.';

  @override
  String get deleteCommunity => 'Topluluğu sil';

  @override
  String get deleteCommunityBody =>
      'Bu, topluluğu ve duyurularını herkes için siler. İlanlar kalır ama topluluk etiketi kalkar. Bu geri alınamaz.';

  @override
  String get deleteCommunityFailed =>
      'Topluluk silinemedi. Lütfen tekrar dene.';

  @override
  String get communitySaveFailed =>
      'Topluluk kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get communityJoinFailed =>
      'Üyeliğin güncellenemedi. Lütfen tekrar dene.';

  @override
  String get listingCommunity => 'Topluluk (isteğe bağlı)';

  @override
  String get listingCommunityNone => 'Topluluk yok — yalnızca genel akış';

  @override
  String get listingCommunityHint =>
      'Sadece katıldığın topluluklar. İlanı kimlerin görebileceğini aşağıdan seç.';

  @override
  String get myCommunitiesFilter => 'Topluluklarım';

  @override
  String get translationStatusTitle => 'Çeviri durumu';

  @override
  String get translationReady => 'Hazır — çeviriler bu cihazda çalışıyor.';

  @override
  String get translationPreparing => 'Çeviri hazırlanıyor…';

  @override
  String translationDownloadingModel(String language) {
    return '$language çeviri modeli indiriliyor…';
  }

  @override
  String translationDownloadingProgress(int percent) {
    return 'Çeviri modeli indiriliyor… %$percent';
  }

  @override
  String get translationModelDownloaded => 'İndirildi';

  @override
  String get translationModelNotDownloaded => 'Henüz indirilmedi';

  @override
  String get translationModelDownloading => 'İndiriliyor…';

  @override
  String get translationModelAvailable => 'Bu tarayıcıda kullanılabilir';

  @override
  String get translationModelDownloadable => 'Gerektiğinde indirilecek';

  @override
  String get translationUnavailableBrowser =>
      'Bu tarayıcıda çeviri kullanılamıyor. Orijinal metinler gösteriliyor.';

  @override
  String get translationUnavailable =>
      'Çeviri kullanılamıyor — orijinal gösteriliyor.';

  @override
  String get translationOffline =>
      'Çevrimdışı görünüyorsun. Çeviri modelleri şu an indirilemiyor; orijinal metinler gösteriliyor.';

  @override
  String get translationFailed =>
      'Çeviri hazırlanamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get translationRetry => 'Çeviriyi tekrar dene';

  @override
  String get translationDownloadModel => 'Modeli indir';

  @override
  String get translationCheckAgain => 'Tekrar kontrol et';

  @override
  String get translationModelsHint =>
      'Modeller dil başına bir kez indirilir (her biri yaklaşık 30 MB) ve sonra çevrimdışı çalışır. Okudukların bu cihazdan ayrılmaz.';

  @override
  String get translationWebHint =>
      'Bu tarayıcı cihaz üzerinde çeviri yapar. Modeller dil çifti başına bir kez indirilir, sonra çevrimdışı çalışır.';

  @override
  String get alreadyInterestedSnack => 'Bu ilan için ilgin zaten açık.';

  @override
  String selectConfirmBody(String name, int capacity, int active) {
    return '$name seçilsin mi? $capacity yerden birini alır (şu ana kadar $active dolu). Yer kaldıkça ilgilenen diğer kişiler yarışta kalır.';
  }

  @override
  String selectConfirmLastSpot(String name, int capacity) {
    return '$name seçilsin mi? Bu, $capacity yerin sonuncusunu doldurur. İlgilenen diğer herkes bekleme listesine alınır ve bilgilendirilir; yer açılırsa oradan seçilebilirler.';
  }

  @override
  String selectConfirmUnlimited(String name) {
    return '$name seçilsin mi? Bu teklifin yeri sınırsız, kimse bekleme listesine girmez.';
  }

  @override
  String get listingVisibility => 'Bu ilanı kimler görebilir?';

  @override
  String get visibilityCommunityOnly => 'Sadece topluluk';

  @override
  String get visibilityPublic => 'Herkes';

  @override
  String get visibilityCommunityHint =>
      'Sadece bu topluluğun üyeleri görebilir. Genel akışta, haritada ve aramada görünmez.';

  @override
  String get visibilityPublicHint =>
      'Herkes genel akışta bu topluluk etiketiyle görebilir.';

  @override
  String get communityOnlyBadge => 'Sadece topluluk';

  @override
  String get joinModeLabel => 'Kimler katılabilir?';

  @override
  String get joinModeOpen => 'Açık — herkes katılabilir';

  @override
  String get joinModeApproval => 'Onaylı — istekleri sen onaylarsın';

  @override
  String get joinModeHint =>
      'Onaylı katılımda komşular istek gönderir, sen (veya bir moderatör) onaylarsın. Davet kodu veya QR bağlantısı yine anında katılır.';

  @override
  String get approvalBadge => 'Onayla katılım';

  @override
  String get requestToJoin => 'Katılma isteği gönder';

  @override
  String get joinPending => 'İstek bekliyor';

  @override
  String get joinPendingHint =>
      'Topluluk sahibi veya bir moderatör isteğini inceleyecek. Bildirim alacaksın.';

  @override
  String get cancelJoinRequest => 'İsteği geri çek';

  @override
  String get joinRejected => 'İstek reddedildi';

  @override
  String get joinRejectedHint =>
      'İsteğin reddedildi. Tekrar deneyebilir veya davet koduyla katılabilirsin.';

  @override
  String get haveInviteCode => 'Davet kodum var';

  @override
  String get inviteCodeLabel => 'Davet kodu';

  @override
  String get joinWithCode => 'Kodla katıl';

  @override
  String get inviteCodeInvalid =>
      'Bu davet kodu bu topluluk için geçerli değil.';

  @override
  String get joinRequestSent =>
      'İstek gönderildi. İncelendiğinde bildirim alacaksın.';

  @override
  String get joinRequestsTitle => 'Katılma istekleri';

  @override
  String get approveJoin => 'Onayla';

  @override
  String get noJoinRequests => 'Bekleyen katılma isteği yok.';

  @override
  String get communityInviteTitle => 'Komşuları davet et';

  @override
  String get communityInviteHint =>
      'Bu bağlantı veya koda sahip herkes, onay açık olsa bile anında katılır. Eski bağlantıları geçersiz kılmak için kodu yenile.';

  @override
  String get regenerateCode => 'Kodu yenile';

  @override
  String get regenerateCodeConfirm =>
      'Eski kod ve bağlantılar çalışmaz olur. Devam edilsin mi?';

  @override
  String get disableCode => 'Kodu kapat';

  @override
  String get codeDisabled => 'Davet kodu kapalı. Açmak için kodu yenile.';

  @override
  String get copyInviteText => 'Davet metnini kopyala';

  @override
  String communityInviteMessage(String name, String url, String code) {
    return 'Elver topluluğumuza katıl: \"$name\" — komşular birbirine yardım ediyor. $url (davet kodu: $code)';
  }

  @override
  String get communityChat => 'Topluluk sohbeti';

  @override
  String get communityChatHint =>
      'Sadece üyeler. Tam adresler burada yalnızca sen istersen paylaşılır.';

  @override
  String get pinnedAnnouncement => 'Sabitlenmiş duyuru';

  @override
  String get pinMessage => 'Duyuru olarak sabitle';

  @override
  String get unpinMessage => 'Sabitlemeyi kaldır';

  @override
  String get deleteMessage => 'Mesajı sil';

  @override
  String get deleteMessageBody =>
      'Bu mesaj bu sohbetteki herkes için silinecek.';

  @override
  String get chatMembersOnly =>
      'Sohbeti okumak ve yazmak için bu topluluğa katıl.';

  @override
  String unreadCount(int count) {
    return '$count okunmamış';
  }

  @override
  String get pilotTemplateTitle => 'Eindhoven mahalle pilotu başlat';

  @override
  String get pilotTemplateHint =>
      'Sokağın veya mahallen için hazır, onaylı katılım topluluğu. Adı ve bölgeyi düzenle, sonra QR afişiyle komşuları davet et.';

  @override
  String get pilotTemplateName => 'Eindhoven\'da sokağımız';

  @override
  String get pilotTemplateArea => 'Eindhoven';

  @override
  String get pilotTemplateDescription =>
      'Eindhoven\'daki mahallemizde komşular birbirine yardım ediyor: alet ödünç ver, beceri paylaş, yakından yardım iste. Sadece yaklaşık bölge görünür — tam adresler sohbette, isteğe bağlı paylaşılır.';

  @override
  String get posterTitle => 'QR afişi';

  @override
  String get posterHeadline => 'Komşular birbirine yardım ediyor';

  @override
  String posterSubtitle(String name) {
    return 'Elver\'de \"$name\" topluluğuna katılmak için tara — bir el de sen ver.';
  }

  @override
  String get posterScanHint =>
      'Kameranı koda doğrult. Tam adresin asla herkese açık gösterilmez.';

  @override
  String get communityMetricsTitle => 'Topluluklar (pilot)';

  @override
  String get metricsMembers => 'Üyeler';

  @override
  String get metricsPendingJoins => 'Bekleyen katılımlar';

  @override
  String get communityLinkUnavailable =>
      'Bu topluluk bağlantısı artık geçerli değil.';

  @override
  String get openPoster => 'QR afişi';

  @override
  String get notifCommunityListingRemovedTitle =>
      'İlanların topluluktan çıkarıldı';

  @override
  String notifCommunityListingRemovedBody(String title) {
    return '\"$title\" topluluğundan çıkarıldın. Herkese açık ilanların topluluk etiketi olmadan genel akışta kalır; sadece topluluğa açık ilanların kapatıldı. Hiçbir şey silinmedi.';
  }

  @override
  String get leaveCommunityConfirm =>
      'Bu topluluktan ayrılınsın mı? Buradaki ilanların da topluluktan çıkar: herkese açık olanlar etiketsiz genel akışta kalır, sadece topluluğa açık olanlar kapatılır.';

  @override
  String get removeMemberConfirm =>
      'Bu üye çıkarılsın mı? İlanları da topluluktan çıkar: herkese açık olanlar etiketsiz genel akışta kalır, sadece topluluğa açık olanlar kapatılır ve sahibine bildirim gider.';

  @override
  String get notifCommunityOwnershipTransferredTitle =>
      'Artık bir topluluğun sahibisin';

  @override
  String notifCommunityOwnershipTransferredBody(String title) {
    return '\"$title\" topluluğunun sahibi hesabını sildi; sahiplik en eski moderatör/üye olarak sana geçti. Topluluk, sohbeti ve davet bağlantısı çalışmaya devam ediyor.';
  }

  @override
  String get notifCommunityOwnerChangedTitle => 'Topluluk sahibi değişti';

  @override
  String notifCommunityOwnerChangedBody(String title) {
    return '\"$title\" topluluğunun sahibi hesabını sildi. Sahiplik en eski moderatöre/üyeye geçti; topluluk eskisi gibi çalışmaya devam ediyor.';
  }

  @override
  String get feedbackTitle => 'Geri bildirim gönder';

  @override
  String get feedbackSubtitle =>
      'Neyin çalıştığını, neyin çalışmadığını ve ne görmek istediğini yaz. Her mesaj okunur.';

  @override
  String get feedbackPrivacyNote =>
      'Sadece buraya yazdıkların, uygulama sürümü, platform ve dil gönderilir. Hesabın ve ilanların eklenmez.';

  @override
  String get feedbackCategorySuggestion => 'Öneri';

  @override
  String get feedbackCategoryBug => 'Hata';

  @override
  String get feedbackCategoryOther => 'Diğer';

  @override
  String get feedbackNameHint => 'Adın (isteğe bağlı)';

  @override
  String get feedbackEmailHint => 'Cevap için e-posta (isteğe bağlı)';

  @override
  String get feedbackMessageHint => 'Geri bildirimin';

  @override
  String get feedbackMessageRequired => 'Önce birkaç kelime yaz lütfen.';

  @override
  String get feedbackSend => 'Gönder';

  @override
  String get feedbackSending => 'Gönderiliyor…';

  @override
  String get feedbackSentTitle => 'Teşekkürler!';

  @override
  String get feedbackSentSub =>
      'Geri bildirimin gönderildi. Elver\'in mahalle için daha iyi olmasına yardım ediyor.';

  @override
  String get feedbackError =>
      'Gönderilemedi. Bağlantını kontrol edip tekrar dene ya da e-posta için kopyala.';

  @override
  String get feedbackRetry => 'Tekrar dene';

  @override
  String get feedbackSendViaEmail => 'E-posta için kopyala';

  @override
  String get feedbackCopied =>
      'Geri bildirim kopyalandı — e-posta uygulamana yapıştır.';

  @override
  String get feedbackSettingsSubtitle => 'Hata, öneri veya fikir — bize yaz';

  @override
  String get chatArchiveTitle => 'Sohbet arşivi';

  @override
  String get chatArchiveNote =>
      'Bu yardım tamamlandı, sohbet salt okunur. Geçmiş burada senin için duruyor.';

  @override
  String get chatArchiveOpen => 'Arşiv';

  @override
  String get chatMessageAgain => 'Tekrar yaz';

  @override
  String chatReopenIncoming(String name) {
    return '$name, tamamlanan bu yardım hakkında tekrar yazmak istiyor.';
  }

  @override
  String get chatReopenRequestSent =>
      'İstek gönderildi. Kabul ederse sohbet yeniden açılır.';

  @override
  String get chatReopenDeclinedNote =>
      'İstek reddedildi. Bir hafta sonra tekrar sorabilirsin.';

  @override
  String get chatReopenAccept => 'Kabul et';

  @override
  String get chatReopenDecline => 'Reddet';

  @override
  String get chatArchiveDelete => 'Arşivi sil';

  @override
  String get chatArchiveDeleteTitle => 'Bu arşiv silinsin mi?';

  @override
  String get chatArchiveDeleteBody =>
      'Sadece senin görünümünden kaybolur. Karşı tarafın kopyası kalır.';

  @override
  String get chatArchiveDeletedSnack => 'Arşiv görünümünden silindi.';

  @override
  String get chatReopenSentSnack => 'İstek gönderildi.';

  @override
  String get chatReopenedSnack => 'Sohbet yeniden açıldı. Tekrar yazabilirsin.';

  @override
  String get chatReopenDeclinedSnack => 'İstek reddedildi.';

  @override
  String get groupChatArchiveNote =>
      'Bu grup etkinliği bitti, grup sohbeti salt okunur. Bir şey sormak için tamamlanan bağlantıdan düzenleyene tekrar yaz.';

  @override
  String get notifChatReopenRequestTitle => 'Tekrar yazma isteği';

  @override
  String notifChatReopenRequestBody(String actor, String title) {
    return '$actor, \"$title\" hakkında tekrar yazmak istiyor.';
  }

  @override
  String get notifChatReopenAcceptedTitle => 'Sohbet yeniden açıldı';

  @override
  String notifChatReopenAcceptedBody(String actor, String title) {
    return '$actor kabul etti. \"$title\" hakkında tekrar yazabilirsin.';
  }

  @override
  String get notifChatReopenDeclinedTitle => 'İstek reddedildi';

  @override
  String notifChatReopenDeclinedBody(String actor, String title) {
    return '$actor, \"$title\" hakkında tekrar yazmayı reddetti.';
  }

  @override
  String get connHintPendingApplicant =>
      'İlgin gönderildi. İlan sahibi henüz cevap vermedi.';

  @override
  String get connHintPendingOwner =>
      'Bu kişi ilgileniyor. İncele, sohbet başlat ya da seç.';

  @override
  String get connHintChatting => 'Sohbet ediyorsunuz. Henüz kimse seçilmedi.';

  @override
  String get connHintActive => 'Seçildi. Yardım kararlaştırıldı, sohbet açık.';

  @override
  String get connHintWaitlisted =>
      'Kontenjan dolu. Yer açılırsa bekleme listesindesin.';

  @override
  String get connHintWaitlistedOwner =>
      'Kontenjan dolu. Bu kişi yer açılırsa diye bekliyor.';

  @override
  String get connHintRejected => 'İlan sahibi bu ilgiyi reddetti.';

  @override
  String get connHintRejectedOwner => 'Bu ilgiyi reddettin.';

  @override
  String get connHintNotSelected => 'Bu ilan için başka biri seçildi.';

  @override
  String get connHintWithdrawn => 'Bu ilgi geri çekildi.';

  @override
  String get connHintRemoved => 'Bu kişi seçilen katılımcılardan çıkarıldı.';

  @override
  String get connHintCompleted => 'Tamamlandı. Sohbet geçmişi arşivde.';

  @override
  String get connHintReopenRequested => 'Tekrar yazma isteği cevap bekliyor.';

  @override
  String get connHintListingExpired => 'İlanın süresi doldu.';

  @override
  String get connHintListingClosed => 'İlan kapatıldı.';

  @override
  String get connStatusRemoved => 'Çıkarıldı';

  @override
  String get navEvents => 'Etkinlikler';

  @override
  String get eventsTitle => 'Mahalle etkinlikleri';

  @override
  String get eventsSubtitle =>
      'Tarihli grup etkinlikleri — katıl, tanış, birlikte yardım et.';

  @override
  String get eventsEmpty =>
      'Henüz yaklaşan etkinlik yok. Tarihli bir grup ilanıyla ilkini başlat.';

  @override
  String get addToCalendar => 'Takvime ekle';

  @override
  String get eventDateLabel => 'Etkinlik tarihi ve saati (grup etkinlikleri)';

  @override
  String get eventDatePick => 'Tarih ve saat seç';

  @override
  String get eventDateClear => 'Tarihi kaldır';

  @override
  String placesLeft(int count) {
    return '$count yer kaldı';
  }

  @override
  String get digestTitle => 'Mahalle nabzı';

  @override
  String digestBody(int listings, int events, int communities) {
    return '$listings açık ilan · $events yaklaşan etkinlik · yakınında $communities topluluk';
  }
}
