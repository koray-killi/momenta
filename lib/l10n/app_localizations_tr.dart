// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Momenta';

  @override
  String get home => 'Ana Sayfa';

  @override
  String get habits => 'Alışkanlıklar';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get feed => 'Akış';

  @override
  String get profile => 'Profil';

  @override
  String get addHabit => 'Alışkanlık Ekle';

  @override
  String get editHabit => 'Alışkanlığı Düzenle';

  @override
  String get habitName => 'Alışkanlık Adı';

  @override
  String get category => 'Kategori';

  @override
  String get goalOrDescription => 'Amaç veya Açıklama';

  @override
  String get checkFrequency => 'Kontrol Sıklığı';

  @override
  String get reminderEnabled => 'Hatırlatıcı Aktif';

  @override
  String get aiMessage => 'Yapay zeka tabanlı mesajlar';

  @override
  String get priority => 'Öncelik';

  @override
  String get targetTime => 'Hedef Zaman';

  @override
  String get iconImage => 'İkon/Resim';

  @override
  String get streak => 'Seri';

  @override
  String get days => 'gün';

  @override
  String get moments => 'Moment';

  @override
  String get nickname => 'Kullanıcı Adı';

  @override
  String get birthdate => 'Doğum Tarihi';

  @override
  String get profilePhoto => 'Profil Fotoğrafı';

  @override
  String get pomodoroTimer => 'Pomodoro Zamanlayıcı';

  @override
  String get workInterval => 'Çalışma Süresi';

  @override
  String get breakInterval => 'Mola Süresi';

  @override
  String get start => 'Başlat';

  @override
  String get stop => 'Durdur';

  @override
  String get reset => 'Sıfırla';

  @override
  String get minutes => 'dakika';

  @override
  String get newPost => 'Yeni Gönderi';

  @override
  String get writeCaption => 'Bir açıklama yaz...';

  @override
  String get post => 'Gönder';

  @override
  String get comments => 'Yorumlar';

  @override
  String get writeComment => 'Yorum yaz...';

  @override
  String get help => 'Yardım';

  @override
  String get feedback => 'Geri Bildirim';

  @override
  String get aboutUs => 'Hakkımızda';

  @override
  String get sendFeedback => 'Geri Bildirim Gönder';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'İptal';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String get confirm => 'Onayla';

  @override
  String get add => 'Ekle';

  @override
  String get deleteHabitConfirm =>
      'Bu alışkanlığı silmek istediğinizden emin misiniz?';

  @override
  String get customCategory => 'Özel Kategori';

  @override
  String get categoryName => 'Kategori adı';

  @override
  String get daily => 'Günlük';

  @override
  String get weekly => 'Haftalık';

  @override
  String get monthly => 'Aylık';

  @override
  String get editProfile => 'Profili Düzenle';

  @override
  String get selectBirthdate => 'Doğum Tarihi Seç';

  @override
  String get enterNickname => 'Kullanıcı Adı Girin';

  @override
  String get age => 'Yaş';

  @override
  String get totalHabits => 'Toplam Alışkanlık';

  @override
  String get memberSince => 'Üyelik Tarihi';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get noPostsYet => 'Henüz gönderi yok';

  @override
  String get beTheFirstToPost => 'İlk gönderiyi siz paylaşın!';

  @override
  String get createPost => 'Gönderi Oluştur';

  @override
  String get whatsOnYourMind => 'Ne düşünüyorsun?';

  @override
  String get postContentRequired => 'Lütfen bir şeyler yazın...';

  @override
  String get postCreatedSuccess => 'Gönderi başarıyla oluşturuldu!';

  @override
  String get settings => 'Ayarlar';

  @override
  String get theme => 'TEMA';

  @override
  String get language => 'DİL';

  @override
  String get themeDark => 'Karanlık';

  @override
  String get themeDarkDesc => 'Göz dostu koyu tema';

  @override
  String get themeAmoled => 'AMOLED';

  @override
  String get themeAmoledDesc => 'Tam siyah OLED ekranlar için';

  @override
  String get themeLight => 'Aydınlık';

  @override
  String get themeLightDesc => 'Klasik açık tema';

  @override
  String get themeColorful => 'Renkli';

  @override
  String get themeColorfulDesc => 'Canlı ve uyumlu renkler';

  @override
  String get hello => 'Merhaba! 👋';

  @override
  String get allHabitsCompleted => 'Tüm alışkanlıklar tamamlandı! 🎉';

  @override
  String habitsWaitingToday(int count) {
    return 'Bugün $count alışkanlık seni bekliyor';
  }

  @override
  String get todaysHabits => 'Bugünün Alışkanlıkları';

  @override
  String get noHabitsYet => 'Henüz alışkanlık eklemediniz';

  @override
  String get workCompleted => '✅ Çalışma Tamamlandı!';

  @override
  String get breakOver => '✅ Mola Bitti!';

  @override
  String get breakFinished => 'Mola Bitti!';

  @override
  String get workSessionCompleted => 'Çalışma Süresi Tamamlandı!';

  @override
  String deleteMultipleHabits(int count) {
    return '$count alışkanlık silinecek. Emin misiniz?';
  }

  @override
  String get selected => 'seçildi';

  @override
  String get uploadingPhoto => 'Fotoğraf yükleniyor...';

  @override
  String get bannerUploadFailed =>
      'Banner yüklenemedi. Lütfen daha küçük bir resim seçin.';

  @override
  String get signOut => 'Çıkış Yap';

  @override
  String get signOutConfirm => 'Çıkış yapmak istediğinizden emin misiniz?';

  @override
  String get deletePost => 'Gönderiyi Sil';

  @override
  String get deletePostConfirm =>
      'Bu gönderiyi silmek istediğinizden emin misiniz?';

  @override
  String addBanner(String width, String height) {
    return 'Banner Ekle (${width}x$height)';
  }

  @override
  String get themeChristmas => '🎄 Yılbaşı';

  @override
  String get themeChristmasDesc => 'Modern ve sıcak yılbaşı atmosferi';

  @override
  String get giveBadge => 'Rozet Ver';

  @override
  String get removeBadge => 'Rozeti Kaldır';

  @override
  String get badgeName => 'Rozet Adı';

  @override
  String get badgeIcon => 'İkon (emoji)';

  @override
  String get badgeGiven => 'Rozet verildi!';

  @override
  String get badgeRemoved => 'Rozet kaldırıldı!';

  @override
  String get give => 'Ver';

  @override
  String get ban => 'Banla';

  @override
  String get unban => 'Banı Kaldır';

  @override
  String get badges => 'Rozetler';

  @override
  String get all => 'Tümü';

  @override
  String get noBadgesYet =>
      'Henüz rozet kazanmadınız. Alışkanlıklarınızı tamamlayarak rozetler kazanın!';

  @override
  String get totalBadges => 'Toplam Rozet';

  @override
  String get earned => 'Kazanılan';

  @override
  String get streakBadges => 'Streak Rozetleri';

  @override
  String get pointBadges => 'Puan Rozetleri';

  @override
  String get habitBadges => 'Habit Rozetleri';

  @override
  String get socialBadges => 'Sosyal Rozetler';

  @override
  String get specialBadges => 'Özel Rozetler';

  @override
  String get streak7Title => '7 Günlük Seri';

  @override
  String get streak7Desc => 'Habiti 7 gün üst üste tamamla';

  @override
  String get streak30Title => '30 Günlük Seri';

  @override
  String get streak30Desc => 'Habiti 30 gün üst üste tamamla';

  @override
  String get streak100Title => '100 Günlük Seri';

  @override
  String get streak100Desc => 'Habiti 100 gün üst üste tamamla';

  @override
  String get streak365Title => 'Yıllık Seri';

  @override
  String get streak365Desc => 'Habiti 365 gün üst üste tamamla';

  @override
  String get points100Title => 'İlk 100 Puan';

  @override
  String get points100Desc => '100 puan topla';

  @override
  String get points500Title => '500 Puan';

  @override
  String get points500Desc => '500 puan topla';

  @override
  String get points1000Title => '1000 Puan';

  @override
  String get points1000Desc => '1000 puan topla';

  @override
  String get points5000Title => '5000 Puan Ustасı';

  @override
  String get points5000Desc => '5000 puan topla';

  @override
  String get habits5Title => '5 Habit';

  @override
  String get habits5Desc => '5 farklı habit oluştur';

  @override
  String get habits10Title => '10 Habit';

  @override
  String get habits10Desc => '10 farklı habit oluştur';

  @override
  String get habits25Title => 'Habit Koleksiyoncusu';

  @override
  String get habits25Desc => '25 farklı habit oluştur';

  @override
  String get posts10Title => 'İlk 10 Gönderi';

  @override
  String get posts10Desc => '10 gönderi paylaş';

  @override
  String get posts50Title => 'Sosyal Kelebek';

  @override
  String get posts50Desc => '50 gönderi paylaş';

  @override
  String get likes100Title => 'Popüler';

  @override
  String get likes100Desc => '100 beğeni al';

  @override
  String get comments50Title => 'Konuşkan';

  @override
  String get comments50Desc => '50 yorum yap';

  @override
  String get earlyBirdTitle => 'Sabah Kuşu';

  @override
  String get earlyBirdDesc => 'Sabah 6\'dan önce 30 habit tamamla';

  @override
  String get nightOwlTitle => 'Gece Kuşu';

  @override
  String get nightOwlDesc => 'Gece 10\'dan sonra 30 habit tamamla';

  @override
  String get weekendWarriorTitle => 'Hafta Sonu Savaşçısı';

  @override
  String get weekendWarriorDesc => '4 hafta sonu üst üste habitlerini tamamla';

  @override
  String get perfectWeekTitle => 'Mükemmel Hafta';

  @override
  String get perfectWeekDesc => 'Bir haftada tüm habitlerini tamamla';
}
