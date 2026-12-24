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
  String get loginSubtitle => 'Yardım isteklerini keşfetmek için giriş yap.';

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
  String get addRequest => 'İstek Ekle';

  @override
  String get greeting => 'Merhaba';

  @override
  String get greetingQuestion => 'Bugün kime yardım ediyoruz?';

  @override
  String get searchRequestsHint => 'İstek ara...';

  @override
  String get categoryAll => 'Tümü';

  @override
  String get activeRequests => 'Aktif İstekler';

  @override
  String get sortTooltip => 'Sırala';

  @override
  String get demoMode => 'Demo Modu';

  @override
  String nearMe(String location) {
    return 'Yakınımdakiler · $location';
  }

  @override
  String get noRequestsFound => 'Uygun istek bulunamadı';

  @override
  String get noRequestsHint =>
      'Farklı bir kategori seçebilir veya yeni istek ekleyebilirsin.';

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
}
