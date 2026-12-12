// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'Profil';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get friendsTitle => 'Arkadaşlar';

  @override
  String get receiveTitle => 'Al';

  @override
  String get sendTitle => 'Gönder';

  @override
  String get themeTitle => 'Tema';

  @override
  String get languageTitle => 'Dil';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get languageEnglish => 'İngilizce';

  @override
  String get languageHindi => 'Hintçe';

  @override
  String get trayOpenZap => 'Zap\'i aç';

  @override
  String get trayStatusTransferring => 'Zap — Aktarılıyor';

  @override
  String get trayStatusReady => 'Zap — Almaya hazır';

  @override
  String get trayCloseMessage =>
      'Zap sistem tepsisinde çalışmaya devam ediyor. Çıkmak için tepsi menüsünü kullanın.';

  @override
  String get onboardingSkip => 'Atla';

  @override
  String get onboardingContinue => 'Devam';

  @override
  String get onboardingFinish => 'Başlayın';

  @override
  String get onboardingSetupChecklist => 'Kurulum kontrol listesini çalıştır';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Adım $step/$total';
  }

  @override
  String get onboardingDiscoverTitle => 'Cihazları keşfedin';

  @override
  String get onboardingDiscoverDescription =>
      'Yakındaki cihazlar anında görünür. Eşleştirme yok, şifre yok; dokunun ve gönderin.';

  @override
  String get onboardingSelectTitle => 'Dosyalarınızı seçin';

  @override
  String get onboardingSelectDescription =>
      'Fotoğraflar, videolar, belgeler. Hepsini bir araya toplayın ve tek seferde gönderin.';

  @override
  String get onboardingTransferTitle => 'Anında aktarım';

  @override
  String get onboardingTransferDescription =>
      'Dosyaların odanın öbür ucuna gerçek zamanlı gidişini izleyin. Bulut yok, bekleme yok.';

  @override
  String get onboardingVerifyTitle => 'Her zaman doğrulanmış';

  @override
  String get onboardingVerifyDescription =>
      'Her aktarım uçtan uca doğrulanır; dosyalar tam gönderildiği gibi ulaşır.';

  @override
  String get qrMyCodeTitle => 'QR kodum';

  @override
  String get qrSetupNotReadyTitle => 'QR kurulumu henüz hazır değil';

  @override
  String get qrSetupNotReadyMessage =>
      'Cihaz kaydının tamamlanmasını bekleyin, ardından bu ekranı yeniden açın.';

  @override
  String get qrScanToConnect => 'Bağlanmak için tarayın';

  @override
  String get qrConnectionCode => 'Bağlantı kodu';

  @override
  String get qrCopyConnectionCode => 'Kodu kopyala';

  @override
  String get qrConnectionCodeCopied => 'Bağlantı kodu kopyalandı';

  @override
  String get qrShowConnectionDetails => 'Bağlantı ayrıntılarını göster';

  @override
  String get qrHideConnectionDetails => 'Bağlantı ayrıntılarını gizle';

  @override
  String get qrConnectionDetailsWarning =>
      'Bu kodu yalnızca bağlanmak istediğiniz kişiyle paylaşın.';

  @override
  String get ui4d2cf951 => 'Bağlanıyor…';

  @override
  String ui65393754(String p0) {
    return 'Alınıyor… %$p0';
  }

  @override
  String get ui76fc465e => 'Bir şeyler ters gitti';

  @override
  String get uife2079dc => 'Zap';

  @override
  String get ui2fce4529 => 'Signal';

  @override
  String get uidb9cc3e => 'Pulse';

  @override
  String get uib6e9217c => 'Bloom';

  @override
  String get ui7354314e =>
      'Sıcak kehribar aktarım vurgularıyla elektrik mavisi.';

  @override
  String get uif39caff4 => 'Mavi bağlantı vurgularıyla mor sosyal parıltı.';

  @override
  String get ui3c45c2e2 =>
      'Canlı yeşil tamamlanma vurgularıyla kehribar hareket.';

  @override
  String get ui29cc3b47 => 'Gün ışığı';

  @override
  String get ui3f412a9e => 'Tutulma';

  @override
  String get uifc321421 => 'Gece yarısı';

  @override
  String get uic2954bc2 => 'Geri';

  @override
  String get uicd86acc3 => 'Kapat';

  @override
  String get ui9c70263c => 'Renk örneği';

  @override
  String get ui35afca3b => 'İptal';

  @override
  String get uif28e14cf => 'Gönder';

  @override
  String get uiabcd3a39 => 'Dosyayı kaldır';

  @override
  String get uia0fee571 => 'Dosya türü';

  @override
  String get ui1a36a166 => 'İlerleme';

  @override
  String get ui826bac69 => 'Kodu kopyala';

  @override
  String get ui5a13e946 => 'Aramayı temizle';

  @override
  String get ui500e3555 => 'Şifreyi göster';

  @override
  String get uicd577cde => 'Şifreyi gizle';

  @override
  String get uid36a45c0 => 'Paylaşım hazır değil. Lütfen tekrar deneyin.';

  @override
  String get ui71ab25f5 => 'Seçilen bazı öğeler okunamadı.';

  @override
  String get ui521fb838 => 'Seçilen dosyalar değiştirilsin mi?';

  @override
  String get uif18a56fc =>
      'Mevcut taslağınız Gezgin\'deki dosyalarla değiştirilecek.';

  @override
  String get uie4d54f63 => 'Değiştir';

  @override
  String get uic7d473a => 'Zap\'ten çıkılsın mı?';

  @override
  String get uiac87c7d =>
      'Etkin aktarımlar kesintiye uğrayacak. Zap yeniden açıldığında tekrar deneyebilirsiniz.';

  @override
  String get uic7b3d356 => 'Çık';

  @override
  String get ui545ead3e => 'Pano boş';

  @override
  String get uicdff6b87 => 'Pano okunamadı';

  @override
  String get uifbaf1b33 => 'Hedef eşitleme';

  @override
  String get ui2bb86d40 => 'Cihazlar ve kayıtlı hedefler yükleniyor';

  @override
  String get ui4e570d50 => 'Arkadaş eşitleme';

  @override
  String get ui327af582 => 'Arkadaşlar ve paylaşılan hedefler yükleniyor';

  @override
  String get uiba669c74 => 'Aktarım arka planda sürüyor';

  @override
  String get uic60cabbb =>
      'iOS yaklaşık 30 saniyeye izin verir; büyük dosyalar için uygulamayı açık tutun.';

  @override
  String get uid3c61db7 => 'Bildirim merkezi';

  @override
  String get ui6d267c97 => 'Tümünü okundu işaretle';

  @override
  String get ui797a9445 => 'Tümünü temizle';

  @override
  String get ui265915f3 => 'Kapat';

  @override
  String get uib057c8ee => 'Cihaza gönder';

  @override
  String get ui766a583e => 'Aktarımı başlat';

  @override
  String get uif629ec3e => 'Kurulum kontrol listesi';

  @override
  String get ui27ad7c16 => 'Panodan yapıştır';

  @override
  String get ui381d190f => 'Bildirimler';

  @override
  String get ui9cb97ca5 => 'Gizlen';

  @override
  String get ui48363871 =>
      'Bunu yeniden açana kadar arkadaşlarınız sizi çevrimdışı görür. Kendi başlattığınız aktarımlar çalışmaya devam eder.';

  @override
  String get ui24d8dcdf => 'Durumunuz güncellenemedi';

  @override
  String get ui48ef35cc => 'Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get uie9ec213f => 'Hızlı işlemler';

  @override
  String get ui8f185e21 => 'Metin veya bağlantı gönder';

  @override
  String get ui6bbd49b1 => 'Not ve bağlantı paylaşın';

  @override
  String get ui34f48578 => 'Dosya gönder';

  @override
  String get uieae74749 => 'Her türlü dosya veya medyayı paylaşın';

  @override
  String get ui13badd69 => 'Dosya al';

  @override
  String get ui94f2d1a3 => 'Bağlanmak için QR kodunu gösterin';

  @override
  String get ui334aaf1b => 'QR tara';

  @override
  String get uiadef371b => 'Bir cihazın QR kodunu tarayın';

  @override
  String get ui4b058728 => 'Ayarlar';

  @override
  String get ui4c7552b0 => 'Tercihleri yönetin';

  @override
  String get ui50e888fe => 'Son';

  @override
  String get ui708cee6e => 'Yakın zamanda etkinlik yok';

  @override
  String get ui9e549ac6 => 'Tamamlanan aktarımlarınız burada görünür.';

  @override
  String get ui5213420e => 'Gelen kutunuzu kontrol edin';

  @override
  String get ui679a51e9 => 'Şifreyi sıfırla';

  @override
  String uidcd01328(String p0) {
    return '$p0 adresine bir sıfırlama bağlantısı gönderdik';
  }

  @override
  String get ui1742ce50 =>
      'E-postanızı girin, size bir sıfırlama bağlantısı gönderelim.';

  @override
  String get ui5b7ba2af => 'Girişe dön';

  @override
  String get ui43352167 => 'E-posta';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'Lütfen e-postanızı girin';

  @override
  String get uib3bf70c => 'Lütfen geçerli bir e-posta girin';

  @override
  String get uie10f2988 => 'Sıfırlama bağlantısı gönder';

  @override
  String get ui16437fb6 => 'Kullanıcı adı kaydedildi';

  @override
  String get uif074a3a2 => 'Kullanıcı adı artık kullanılamıyor';

  @override
  String get ui1086715 => 'Başka bir kullanıcı adı seçip tekrar deneyin.';

  @override
  String get uife04fc0 => 'Kullanıcı adı kaydedilemedi';

  @override
  String get uiddea5a0d => 'Kullanıcı adınızı seçin';

  @override
  String get uif86cc04a =>
      'Benzersiz bir kullanıcı adı, arkadaşlarınızın sizi Zap\'te bulmasını sağlar.';

  @override
  String get uiab43d664 => 'Devam';

  @override
  String get ui1ed888f4 => 'Hadi giriş yapalım';

  @override
  String get ui377594b4 => 'Kayıtlı bir hesapla başlayın';

  @override
  String get ui2cc30838 => 'Şifre';

  @override
  String get uif8b9b41 => 'Lütfen şifrenizi girin';

  @override
  String get uic936ae54 => 'Şifre en az 6 karakter olmalıdır';

  @override
  String get ui844e6efc => 'Beni hatırla';

  @override
  String get uie2619568 => 'Şifrenizi mi unuttunuz?';

  @override
  String get ui744be623 => 'Giriş yap';

  @override
  String get ui50dc6622 => 'Hesap oluştur';

  @override
  String get ui54251ef9 => 'Devam etmek için bir hesap oluşturun';

  @override
  String get ui3ec793ba => 'Doğrulama e-postası gönderildi.';

  @override
  String get uid92a8284 => 'E-posta doğrulandı. Zap açılıyor.';

  @override
  String get ui39cc21f6 => 'Hâlâ doğrulama bekleniyor.';

  @override
  String get ui50ec3767 => 'E-postanızı doğrulayın';

  @override
  String get ui8904008f =>
      'Gönderdiğimiz bağlantıyı açın, ardından buraya dönün.';

  @override
  String get uifdf49204 => 'Doğrulama durumunu kontrol et';

  @override
  String ui45102e8a(String p0) {
    return 'E-postayı tekrar gönder ($p0 sn)';
  }

  @override
  String get ui329d64e6 => 'E-postayı tekrar gönder';

  @override
  String get ui7f914f2a => 'Geçerli bir e-posta adresi girin.';

  @override
  String get uif481a681 => 'E-posta veya şifre yanlış.';

  @override
  String get ui8e631098 =>
      'E-postanızı ve şifrenizi kontrol edip tekrar deneyin.';

  @override
  String get uid3bc332e => 'Bu hesap devre dışı bırakıldı.';

  @override
  String get ui956341cc =>
      'Hesap oluşturulamadı. Giriş yapmayı deneyin veya farklı bir e-posta kullanın.';

  @override
  String get uic9e0e45c => 'Daha güçlü bir şifre seçin.';

  @override
  String get ui3d1de66e =>
      'Çok fazla deneme yapıldı. Biraz bekleyip tekrar deneyin.';

  @override
  String get ui12b2ce2a => 'E-posta ve şifreyle giriş etkin değil.';

  @override
  String get uidac1b838 => 'Bu giriş yöntemi zaten başka bir hesaba bağlı.';

  @override
  String get uia7731081 => 'Devam etmek için lütfen tekrar giriş yapın.';

  @override
  String get ui637088ba =>
      'Bu bağlantının süresi doldu. Yeni bir bağlantı isteyin.';

  @override
  String get uia20799ab =>
      'Bu bağlantı artık geçerli değil. Yeni bir bağlantı isteyin.';

  @override
  String get ui1553cfbc =>
      'Bu kullanıcı adı zaten alınmış. Lütfen başka bir tane seçin.';

  @override
  String get ui3cf999d2 => 'Kullanıcı adı gereksinimleri karşılamıyor.';

  @override
  String get uib583a9e3 => 'Kullanıcı adı biçimi geçersiz.';

  @override
  String get uib3c04cad => 'Bu işlemi yapma izniniz yok.';

  @override
  String get uiad7b0fa9 => 'Devam etmek için lütfen giriş yapın.';

  @override
  String get ui452214db =>
      'Hizmet geçici olarak kullanılamıyor. Daha sonra tekrar deneyin.';

  @override
  String get ui24546606 => 'Güncelleme yüklendi';

  @override
  String ui98f5003c(String p0) {
    return '$p0 yaması indirildi. Güncellemeyi tamamlamak için Zap\'i yeniden başlatın.';
  }

  @override
  String get uic309c973 =>
      'Yeni bir güncelleme indirildi. Uygulamak için Zap\'i yeniden başlatın.';

  @override
  String get ui8dfd6c42 => 'Zap başlatılıyor…';

  @override
  String get uibbcf88 => 'Zap açılıyor…';

  @override
  String get uid36ed6cc => '3–20 harf, rakam veya alt çizgi';

  @override
  String get ui1c08d4d9 => 'Kullanıcı adı';

  @override
  String get uic6127a81 => 'kullanici_adiniz';

  @override
  String get ui373bfc47 => '3–20 harf, rakam veya alt çizgi kullanın';

  @override
  String get uiacf22070 => 'Kullanılabilir bir kullanıcı adı seçin';

  @override
  String get ui56a785a9 => 'Kullanıcı adımla bulunabileyim';

  @override
  String get uid450faf4 =>
      'Bu ayar e-posta aramasından ayrıdır ve daha sonra değiştirilebilir.';

  @override
  String get uif88ce2e9 => 'Şifre gücü';

  @override
  String get ui49614039 => 'Şartlar ve koşulları kabul ediyorum';

  @override
  String get ui2e6acad => 'Şartların kabulü gerekli';

  @override
  String get ui909885ac => 'Lütfen şartlar ve koşulları kabul edin.';

  @override
  String get uid0c9f614 =>
      'Doğrulama e-postası gönderildi. Gelen kutunuzu kontrol edin.';

  @override
  String get ui9010932f => 'Ad soyad';

  @override
  String get ui45e079f8 => 'Ahmet Yılmaz';

  @override
  String get ui55f3e10b => 'Lütfen adınızı girin';

  @override
  String get ui5ad9dc20 => 'Şifreyi onayla';

  @override
  String get uia8bf4976 => 'Şifreler eşleşmiyor';

  @override
  String get ui2c681f6f => 'Şu anda arama yapılamıyor';

  @override
  String uifb1ac22a(String p0, String p1) {
    return '$p0/$p1 istek kabul edildi';
  }

  @override
  String uie843d29a(String p0) {
    return '$p0 istek kabul edildi';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return '$p0/$p1 istek reddedildi';
  }

  @override
  String ui1d6dd199(String p0) {
    return '$p0 istek reddedildi';
  }

  @override
  String get ui1b6055cb => 'Arkadaşı kaldır';

  @override
  String uie3423280(String p0) {
    return '$p0 adlı kişiyi kaldırmak istediğinizden emin misiniz?';
  }

  @override
  String get ui21a5901d => 'Kaldır';

  @override
  String get ui690f1139 => 'Kullanıcıyı engelle';

  @override
  String ui36189d23(String p0) {
    return '$p0 engellensin mi? Sizi bulamayacak ve yeni istek gönderemeyecek.';
  }

  @override
  String get uibd074002 => 'Engelle';

  @override
  String get uib0a2dbb9 => 'Kullanıcı engellenemedi';

  @override
  String get ui1e440972 => 'Önce ekleyebileceğiniz birini arayın';

  @override
  String get ui765bc5a9 => 'E-posta araması';

  @override
  String get ui3c2dfe59 => 'Gizli';

  @override
  String get ui9dada1a2 =>
      'Kişiler e-posta adresinizin başını kullanarak sizi bulabilir.';

  @override
  String get ui8acc49b4 => 'Profiliniz Kişi Bul e-posta aramasında görünmez.';

  @override
  String get uif955511d => 'Kişi bul';

  @override
  String get ui6e1e19e9 => 'Kullanıcı adı veya e-postayla ara';

  @override
  String get ui63cc7b7a => 'Arkadaşlar';

  @override
  String get ui65720d51 => 'Bağlantılarınızı ve isteklerinizi yönetin';

  @override
  String get ui47a22ca6 => 'Arkadaşlık isteği gönderildi';

  @override
  String get ui499ffd12 => 'Yeni arkadaşlık isteği';

  @override
  String uie3932ed8(String p0) {
    return '$p0 size arkadaşlık isteği gönderdi.';
  }

  @override
  String get ui8e251a0d => 'Arkadaş kaldırıldı';

  @override
  String get ui83750471 => 'Arkadaş kaldırılamadı';

  @override
  String get uia12c6979 => 'Favori güncellenemedi';

  @override
  String get uid4027991 => 'Arkadaşlık isteği kabul edildi';

  @override
  String get uid349b94e => 'İstek kabul edilemedi';

  @override
  String get ui3bde9a3a => 'Arkadaşlık isteği reddedildi';

  @override
  String get ui584d551d => 'İstek reddedilemedi';

  @override
  String get ui84cf15cb => 'Arkadaşlık isteği iptal edildi';

  @override
  String get ui266258b4 => 'İstek iptal edilemedi';

  @override
  String get uif4392052 => 'Kullanıcı engellendi';

  @override
  String get ui33be84c3 => 'Kullanıcının engeli kaldırıldı';

  @override
  String get ui71322d9f => 'Arkadaş ayrıntıları';

  @override
  String get ui13788018 => 'Hızlı dosya paylaş';

  @override
  String get ui95ed8147 => 'Favorilerden çıkar';

  @override
  String get ui90dc84ec => 'Favori olarak işaretle';

  @override
  String get ui67624834 => 'Arkadaş ara';

  @override
  String get ui5cf817d2 => 'Gelen';

  @override
  String get ui3171a39a => 'Toplu işlemler';

  @override
  String get ui74b18739 => 'Tüm istekler kabul edilsin mi?';

  @override
  String ui4ecbf2b9(String p0) {
    return '$p0 gelen istek kabul edilecek.';
  }

  @override
  String get ui77e04f49 => 'Tüm istekler reddedilsin mi?';

  @override
  String uib763d4a9(String p0) {
    return '$p0 gelen istek reddedilecek.';
  }

  @override
  String get uie28dfb9f => 'Gönderilen';

  @override
  String get uia183c9ef => 'Onayla';

  @override
  String get ui3074e04b => 'Diğer işlemler';

  @override
  String get uif42ffecf => 'Çevrimdışı veya gizli';

  @override
  String get ui50b26149 => 'Kabul et';

  @override
  String get ui58eaef39 => 'Reddet';

  @override
  String get uif47caeb8 => 'Yakındaki cihazları anında bulun';

  @override
  String get ui4b7508ea =>
      'Yerel Wi-Fi\'nizdeki veya hotspot\'unuzdaki cihazlar hemen görünür. Eşleştirme kodu yok, zahmet yok.';

  @override
  String get uiecaa0a37 => 'Eşleştirme gerekmez';

  @override
  String get ui3b47703b => 'Yerel Wi-Fi ve hotspot';

  @override
  String get ui91174e97 => 'Android ve Windows';

  @override
  String get ui8da5a8b1 => 'Her şeyi sıkıştırmadan gönderin';

  @override
  String get uibe5273e7 =>
      'RAW fotoğraflar, 4K videolar, tüm klasörler ve büyük arşivler. Her şey bit bit aynı şekilde ulaşır.';

  @override
  String get ui23b67f3b => 'Orijinal 4K ve RAW';

  @override
  String get ui8cd313dd => 'Boyut sınırı yok';

  @override
  String get ui2d382b77 => 'Tüm klasörler';

  @override
  String get uic6706d3a => 'En yüksek hız, buluta uğramadan';

  @override
  String get ui8dca926a =>
      'Dosyalar tam yerel bant genişliğiyle doğrudan cihazdan cihaza akar. Hiçbir şey bir bulut sunucusuna dokunmaz.';

  @override
  String get uiad890318 => '100+ MB/sn\'ye kadar';

  @override
  String get ui9cc40c3b => 'Sıfır bulut depolama';

  @override
  String get uibc3af3b2 => 'Çevrimdışı çalışır';

  @override
  String get uidf37cdd1 => 'Tasarımı gereği gizli';

  @override
  String get ui4b56bf67 =>
      'Kriptografik doğrulamalı doğrudan eşler arası bağlantı. Aktarımlarınız odadan hiç çıkmaz.';

  @override
  String get uia7f835fc => 'Uçtan uca doğrulanmış';

  @override
  String get ui15661eb9 => '%100 cihaz üzerinde';

  @override
  String get ui4265a5f2 => 'Doğrudan P2P bağlantı';

  @override
  String get uie83ca5ee => 'Başlayın';

  @override
  String get ui65f50b6b => 'Kurulum kontrol listesini çalıştır';

  @override
  String get ui49e4f6f5 => 'Tam kalite';

  @override
  String get ui9570ab7e => 'Doğrudan P2P';

  @override
  String get uid8afe88c => 'Günlük paylaşımı web\'de kullanılamıyor';

  @override
  String get ui6241dfc => 'Günlük hizmeti kullanılamıyor';

  @override
  String get uic595853 => 'Henüz günlük dosyası yok';

  @override
  String get uid7ecab2a => 'Günlük dosyası boş';

  @override
  String get ui47971dfd => 'Günlük temizleme web\'de kullanılamıyor';

  @override
  String get uid012157a => 'Günlükler temizlendi';

  @override
  String get ui5bce1716 => 'Dışa aktarma oluşturuldu';

  @override
  String get ui2ffbfcdc => 'Dışa aktarma oluşturulamadı';

  @override
  String get ui9c9a92a1 => 'Hesap silindi';

  @override
  String get ui644e46a1 => 'Hesap silinemedi';

  @override
  String get ui76a85421 => 'Hesabı sil';

  @override
  String get ui5a7b4d74 => 'Onay';

  @override
  String get uicfeba444 => 'DELETE yazın';

  @override
  String get ui7b5830fd => 'Şifrenizi girin';

  @override
  String get uid8100383 => 'Kalıcı olarak sil';

  @override
  String get ui40192f12 => 'Hesap ve veriler';

  @override
  String get ui68ed19b4 => 'Tehlikeli bölge';

  @override
  String get ui4cbbbdfc => 'Dışa aktarma iste';

  @override
  String get uie87485d0 => 'Dışa aktarma hazır';

  @override
  String get ui6964bb19 => 'İndir';

  @override
  String get ui37cb16ff => 'Gizlilik politikası';

  @override
  String get ui70ad7706 => 'Güncellemeleri denetle';

  @override
  String get uif6458364 => 'E-postayı kopyala';

  @override
  String get ui88c6d8b5 => 'Çıkış yap';

  @override
  String get ui114b5092 => 'Bu cihazda Zap\'ten çıkış yapılsın mı?';

  @override
  String get uicd17328e => 'Profil';

  @override
  String get ui81f51acc => 'Uygulama';

  @override
  String get ui58fd874f => 'Aktarımlar';

  @override
  String get ui9ea4ff9 => 'Bağlantı';

  @override
  String get ui31018b9f => 'Görünüm';

  @override
  String get uida76db83 => 'Gizlilik ve keşif';

  @override
  String get uifb84c56c => 'Hesap ve güvenlik';

  @override
  String get ui837a3d6 => 'Kurulum';

  @override
  String get ui18916907 => 'Destek ve hakkında';

  @override
  String get uia0c93121 => 'Fotoğraf ve dosya erişimi';

  @override
  String get ui6a53f14d =>
      'Gönderilecek dosyaları ve alınan dosyalar için bir klasör seçin.';

  @override
  String get ui1684f7fd => 'Kamerayla QR eşleştirme';

  @override
  String get uibb8748ee => 'QR kodları tarayarak cihazları eşleştirmek için.';

  @override
  String get uied8c0511 => 'Arka plan bildirimleri';

  @override
  String get ui8693f92b =>
      'Arka plandaki aktarımlar bittiğinde sizi uyarmak için.';

  @override
  String get ui363398db => 'Henüz dışa aktarma oluşturulmadı';

  @override
  String get uiff45ebb4 => 'Destek e-postası kopyalandı';

  @override
  String get uie90c6bba => 'İlk dosyanızı gönderin';

  @override
  String get ui829f4dad => 'Bir arkadaş ekleyin';

  @override
  String get ui3c004cbe => 'Aktarım uyarılarını ayarlayın';

  @override
  String get ui9978a05f => 'Bir QR kodu tarayın';

  @override
  String get ui547179c9 => 'QR alıcısına bağlanın';

  @override
  String get ui9eacf9c8 => 'Profil ve avatarı özelleştirin';

  @override
  String get uibc3b88aa => 'Çevrimiçi';

  @override
  String get ui31c91431 => 'QR\'ımı göster';

  @override
  String get ui27acf320 => 'Cihazlar';

  @override
  String get ui6c31e08c => 'Profili düzenle';

  @override
  String uid479447a(String p0) {
    return '$p0 adresine şifre sıfırlama bağlantısı gönderilsin mi?';
  }

  @override
  String get ui54c6f521 => 'Bağlantı gönder';

  @override
  String get ui38e640cf => 'Şifre sıfırlama e-postası gönderildi';

  @override
  String get ui336da2ba => 'Sıfırlama e-postası gönderilemedi';

  @override
  String get ui54d2ca80 => 'Hesap verileri ve dışa aktarma';

  @override
  String get uia4b2c4d7 =>
      'Aktarım geçmişini dışa aktarın veya hesap verilerini yönetin';

  @override
  String ui6d09e012(String p0) {
    return '$p0 adresine şifre sıfırlama bağlantısı gönder';
  }

  @override
  String get ui8a2b0259 => 'Dil seçin';

  @override
  String get uif93c7238 => 'Tema seçin';

  @override
  String get ui4eaf7c92 => 'Tema';

  @override
  String get ui9a73db9b => 'Dil';

  @override
  String uid238c97c(String p0) {
    return 'Geçerli: $p0';
  }

  @override
  String get uid1d5de63 => 'Bağlantı yönlendirme';

  @override
  String get ui70ef668d => 'Yönlendirme ayarları güncellendi';

  @override
  String get uifc85b24a => 'Otomatik (Önerilen)';

  @override
  String get uicfe7e163 => 'Kullanılabilir en hızlı yolu otomatik seçer.';

  @override
  String get ui22fab1fb => 'Yerel ağı zorla (LAN)';

  @override
  String get ui1569be44 =>
      'Yalnızca doğrudan bağlantılar. İnternet aktarıcıları devre dışı.';

  @override
  String get ui98651be4 => 'Gizlilik aktarıcısı (yalnızca TURN)';

  @override
  String get ui71aeb879 =>
      'Tüm trafiği aktarıcı sunuculardan geçirir. IP\'nizi gizler.';

  @override
  String get uieaa9a274 => 'Özel STUN/TURN sunucuları';

  @override
  String get ui71c0f1f0 =>
      'stun:my-server.com:3478\n(her satıra bir tane, isteğe bağlı)';

  @override
  String get ui61efb279 => 'Değişiklikleri kaydet';

  @override
  String get ui7d7f936a => 'Otomatik (en iyi yol)';

  @override
  String get uib66ebd5a => 'Gelişmiş bağlantı ayarları';

  @override
  String get ui2bf6e11a =>
      'Masaüstü ayarları güncellenemedi. Lütfen tekrar deneyin.';

  @override
  String get uidb418603 => 'Masaüstü davranışı';

  @override
  String get ui3a50cdbd => 'Zap kapatılırken';

  @override
  String get uibf2098b8 => 'Windows ile başlat';

  @override
  String get uic9d7cf4d => 'Zap\'i Gezgin\'in Gönder menüsüne ekle';

  @override
  String get uia61983c1 => 'Tamamlanan aktarımlar';

  @override
  String get uie72ef35f => 'Dosyalar tamamlandığında bildir';

  @override
  String get uic07e2bc4 => 'Aktarım istekleri';

  @override
  String get ui23d195e1 => 'Gelen dosyalarda uyar';

  @override
  String get uid40ba662 => 'Ses efektleri';

  @override
  String get ui9398a773 =>
      'Aktarımlar bittiğinde veya başarısız olduğunda ses çal';

  @override
  String get uiaf2641f5 => 'Dokunsal geri bildirim';

  @override
  String get uic21b5ad6 => 'Dokunmalarda ve sonuçlarda titreşim';

  @override
  String get uiecb1db73 => 'Sessiz saatler ve istisnalar';

  @override
  String get ui442ba761 =>
      'Sessiz zaman planlayın ve arkadaş bazında uyarıları ayarlayın';

  @override
  String get uib9d1cbf9 =>
      'Kullanıcı adı araması, e-posta görünürlüğü, davetler ve engellenen kullanıcılar';

  @override
  String get uia2e83a6c => 'İzinleri ve seçenekleri yapılandırın';

  @override
  String get uid3dc12ac => 'Destekle iletişime geç';

  @override
  String get ui541948d9 => 'Gizlilik taahhütlerimizi okuyun';

  @override
  String get ui51325705 => 'Sorun bildir';

  @override
  String get uie8f636f6 => 'E-postayla günlük veya geri bildirim gönderin';

  @override
  String get uid98ffb79 => 'Zap hakkında';

  @override
  String get uie0635379 => 'Sürüm ve yasal bilgiler';

  @override
  String get ui9ccbf986 => 'Varsayılan kayıt konumu';

  @override
  String get uic4e2f181 => 'Yükleniyor…';

  @override
  String get ui254f60a5 => 'Seçiliyor…';

  @override
  String get uia1de2fdd => 'Değiştir';

  @override
  String get uie1eb1c2f => 'Yinelenen dosyalar';

  @override
  String get uib10902e => 'Mevcut dosyalar için işlem';

  @override
  String get ui509b7286 => 'Arkadaşlardan otomatik kabul';

  @override
  String get uieeb2e737 => 'Güvenilen arkadaşlar için iletişim kutusunu atla';

  @override
  String get ui87c520ea => 'Veri ve depolama';

  @override
  String get ui2f9e56fd => 'Toplam aktarım';

  @override
  String get ui8ff341c9 => 'Gönderilen veri';

  @override
  String get ui1ebf690 => 'Alınan veri';

  @override
  String get uife7aeb98 => 'Taşınan toplam veri';

  @override
  String get uie54b24e9 => 'Aktarım geçmişini temizle';

  @override
  String get ui10a76e23 => 'Geçmiş temizlensin mi?';

  @override
  String get ui6cd71667 =>
      'Bu işlem tüm aktarım geçmişi kayıtlarını kalıcı olarak silecek.';

  @override
  String get ui4a57fc2 => 'Temizle';

  @override
  String get uif77ba266 => 'Aktarım geçmişi temizlendi';

  @override
  String get uic737aba3 => 'Ad boş olamaz';

  @override
  String get ui2247edc5 => 'Profil güncellendi';

  @override
  String get uia2efbfb7 => 'Profil güncellenemedi';

  @override
  String get ui4e167b8c => 'Görünen ad';

  @override
  String get uida35da87 => 'Adınızı girin';

  @override
  String get ui319d40af => 'Kullanıcı adı değiştirilemedi';

  @override
  String get ui7dbb062c =>
      'Alınmış olabilir. Başka bir tane seçip tekrar deneyin.';

  @override
  String get ui9560812f => 'Kullanıcı adını değiştir';

  @override
  String get ui4d2d5d68 => 'Kaydet';

  @override
  String get uibe88f667 => 'Sistem izni ve uygulama içi uyarı tercihleri';

  @override
  String get ui66fb0320 => 'Uygulama içi uyarı tercihleri';

  @override
  String get uic663e65c =>
      'Bu anahtarlar bu cihazda kaydedilir ve yalnızca Zap\'in gösterdiklerini değiştirir.';

  @override
  String get uie1ff4a96 => 'Gelen aktarım istekleri';

  @override
  String get ui87ace084 =>
      'Biri size dosya göndermek istediğinde uyarı gösterir.';

  @override
  String get ui84605b6d => 'Aktarım ilerlemesi';

  @override
  String get ui5d8a3798 => 'Aktarım sürerken güncellemeler gösterir.';

  @override
  String get ui970e09a8 => 'Aktarım tamamlanması';

  @override
  String get uibd5cf30d => 'Aktarım bittiğinde son bir uyarı gösterir.';

  @override
  String get ui721abce4 => 'Sessiz saatler';

  @override
  String get ui9eedccd0 =>
      'Bu yerel zaman aralığında tüm bildirimleri susturur.';

  @override
  String get uia5605bc0 => 'Başlangıç (SS:dd)';

  @override
  String get uid596144d => 'Bitiş (SS:dd)';

  @override
  String get uic08934ed => 'Sessiz saatleri temizle';

  @override
  String get uia61b1804 => 'Aralığı kaydet';

  @override
  String get ui79d57a06 => 'Gelişmiş istisnalar';

  @override
  String get uiea0dd92d =>
      'Arkadaş veya cihaz bazında tercih istisnalarını etkinleştirin.';

  @override
  String get ui2eed3132 => 'Arkadaş bazında istisnalar';

  @override
  String get ui99605347 => 'Kişi düzeyinde bildirim kurallarına izin verin.';

  @override
  String get ui25d3a27d => 'Arkadaş kurallarını yönet';

  @override
  String ui8d39bbdf(String p0) {
    return '$p0 yapılandırıldı';
  }

  @override
  String get ui5c7cd9d8 => 'Cihaz bazında istisnalar';

  @override
  String get ui3e9afb6a => 'Hedef cihaza özel bildirim kurallarına izin verin.';

  @override
  String get ui97aa1d3 => 'Cihaz kurallarını yönet';

  @override
  String get ui760aaee6 => 'Bildirimler etkinleştirildi';

  @override
  String get ui43bcacf1 =>
      'Bildirimler hâlâ kapalı. Daha sonra sistem ayarlarından açabilirsiniz.';

  @override
  String get uif66eef1d => 'Bildirim tercihleri kaydedilemedi';

  @override
  String get uid5487daf => 'Arkadaş bildirim kuralları';

  @override
  String get uif998f5a9 => 'Cihaz bildirim kuralları';

  @override
  String get ui340586f3 => 'İstekler';

  @override
  String get uieb58d4c7 => 'Tamamlanma';

  @override
  String get uifff00206 =>
      'Kullanıcı adı ve e-postayla keşfi, istekleri ve engellemeleri yönetin';

  @override
  String get uiedfc4af6 => 'Kullanıcı adı ayarlanmadı';

  @override
  String get uia9ac1cbb => 'Beni kullanıcı adıyla bul';

  @override
  String get uia70e3092 =>
      'Kişiler hesabınızı kullanıcı adınızın başıyla bulabilir. Bu, e-posta aramasındaki görünürlüğü değiştirmez.';

  @override
  String get ui1ac70285 => 'Yeni arkadaşlık isteklerini kabul et';

  @override
  String get ui432b5f5c =>
      'Kişi Bul ve QR\'dan yeni istek almayı durdurmak için kapatın.';

  @override
  String get ui21e3bb05 => 'Çevrimiçi durumumu göster';

  @override
  String get ui9e3aa962 =>
      'Zap\'i kullanırken arkadaşlarınıza çevrimdışı görünmek için kapatın.';

  @override
  String get ui987c7d5f => 'Engeli kaldır';

  @override
  String get ui1ed50feb => 'Tüm dosyalar';

  @override
  String get ui277ef7e2 => 'Seçilen dosyalar atılsın mı?';

  @override
  String get uifbcf46f0 =>
      'Hazır bir aktarım grubunuz var. Şimdi çıkarsanız seçilen dosyalar kaldırılır.';

  @override
  String get ui1e706c21 => 'At';

  @override
  String get uid233d38c => 'Düzenlemeye devam et';

  @override
  String get ui4dce18e => 'Dosya seç';

  @override
  String get ui17ec53cb => 'Görseller';

  @override
  String get ui63609fed => 'Videolar';

  @override
  String get ui88971439 => 'Ses';

  @override
  String get ui8fcacbf2 => 'Belgeler';

  @override
  String get ui542fed8a => 'Klasörler';

  @override
  String uifee74d6e(String p0, String p1) {
    return '$p0 seçildi - toplam $p1';
  }

  @override
  String get uib27e438d => 'Önce dosyaları, ardından bir hedef seçin.';

  @override
  String get uie71d1b30 => 'Dosyalar';

  @override
  String get uia6478e7c => 'Boyut';

  @override
  String get ui7914d749 => 'Tahmini';

  @override
  String get ui48d3f4c1 =>
      'Aynı Wi-Fi\'de daha hızlı, internet üzerinden daha yavaş.';

  @override
  String get uif99fb30d => 'Geçersiz dosyaları kaldır';

  @override
  String get ui7c773c02 => 'Dosya seçilmedi';

  @override
  String get uib1bca6e =>
      'Bir aktarım grubu oluşturmak için dosya veya klasör ekleyin.';

  @override
  String get uife07306 => 'Ad';

  @override
  String get uid155d06d => 'Tür';

  @override
  String get uieb66e456 => 'Yol';

  @override
  String get ui8dd31791 => 'Bitti';

  @override
  String get uib7b36609 => 'Hedef seç';

  @override
  String get uidd45c7bb => 'Dosya ekle';

  @override
  String get uiee6f9829 => 'Bunun yerine QR kodu tara';

  @override
  String get uiee58d1e6 => 'Geçersiz dosya';

  @override
  String get uic554a193 => 'Dosya boyutu geçerli değil.';

  @override
  String get uif1892a1a => 'Dosya çok büyük';

  @override
  String ui3ee793bb(String p0) {
    return 'En büyük boyut $p0 GB.';
  }

  @override
  String get ui625e6b4b => 'Bu cihazdan gönderilemiyor';

  @override
  String get ui15fdc3ba =>
      'Bu cihaz doğrudan bağlantı kuramıyor. Zap\'i güncelleyin veya başka bir cihazdan gönderin.';

  @override
  String get uia7785792 => 'Arkadaş olmanız gerekiyor';

  @override
  String get uif572bb6b => 'Yalnızca arkadaşlarınıza dosya gönderebilirsiniz.';

  @override
  String get ui1ad8fd82 => 'Grup çok büyük';

  @override
  String uif1a39bc(String p0) {
    return 'Toplam boyut $p0 GB\'ı aşıyor.';
  }

  @override
  String get uiad344b0c => 'Arkadaşınız çevrimdışı görünüyor';

  @override
  String ui6683a89c(String p0) {
    return '$p0 çevrimdışı görünüyor. İstek yine de gönderilsin mi?';
  }

  @override
  String get ui95b82514 => 'Yine de gönder';

  @override
  String get ui81d492e6 => 'Sınıra ulaşıldı';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return 'Aynı alıcıya her $p1 içinde en fazla $p0 istek gönderebilirsiniz. $p2 sonra tekrar deneyin.';
  }

  @override
  String ui4ef954ed(String p0) {
    return '$p0 aktarım kuyruğa alındı';
  }

  @override
  String get ui6fb649ee => 'Aktarım başlatılamadı. Lütfen tekrar deneyin.';

  @override
  String get uie3cc5c0a => 'Kuyruktan kaldırıldı';

  @override
  String get uifc966021 => 'Cihaz hazır değil';

  @override
  String get uiae9f3da4 => 'Lütfen biraz sonra tekrar deneyin.';

  @override
  String get ui9021f278 => 'Gönderenin bağlantısı bekleniyor…';

  @override
  String get ui92243173 => 'Aktarım kabul edildi';

  @override
  String get ui6c1f346c => 'İstek zaten işlendi';

  @override
  String get ui4896335f => 'Başka bir cihaz kabul etti veya reddetti.';

  @override
  String get ui14d643a6 => 'Kabul edilemedi';

  @override
  String get uiae4bc148 =>
      'Zap\'i açın ve biraz sonra yeniden kabul etmeyi deneyin.';

  @override
  String get ui9b539395 => 'Aktarım tamamlandı.';

  @override
  String get ui7c1c51d0 => 'Gönderen aktarımı durdurdu.';

  @override
  String get ui878b22e0 => 'Gönderenden ilerleme beklenirken süre doldu.';

  @override
  String get uicdb373ba => 'Gönderen ilerlemesi okunurken izin reddedildi.';

  @override
  String get ui7128e835 => 'Gönderen ilerlemesi okunamadı.';

  @override
  String ui8abd0241(String p0) {
    return '$p0 kişisinden alınıyor';
  }

  @override
  String get ui38a50b10 => 'Kayıtlı alma varsayılanlarınız kullanılıyor.';

  @override
  String get ui1aeb17a2 => 'Gelen dosyalar';

  @override
  String get uiaf565765 => 'Gelen dosya';

  @override
  String get ui708f6d67 => 'Yeterli depolama alanı yok';

  @override
  String get ui9a8f1dc1 => 'Başka bir klasör seçip tekrar deneyin.';

  @override
  String get ui7b9999aa =>
      'Göndermeye devam etmek için Tekrar dene\'ye dokunun.';

  @override
  String get uie8a961bd => 'Orijinal dosyalar artık kullanılamıyor.';

  @override
  String get ui18c6da5f => 'Eksik dosyalar bu yeniden denemeden çıkarıldı.';

  @override
  String get ui8036af59 => 'Tekrar dene';

  @override
  String get ui34a5f472 => 'Kabul bekleniyor…';

  @override
  String get uif5910557 => 'Yeniden gönder';

  @override
  String get ui8d95e2ad => 'Grubu yeniden dene';

  @override
  String get uia884d27c => 'Aktarım isteği başarısız oldu';

  @override
  String get ui3688ca7f => 'Durdurmak için İptal\'e dokunun';

  @override
  String get ui6437cb8b => 'Bağlantıyı yeniden dene';

  @override
  String get uie182a7a6 => 'Doğrudan bağlantı açık.';

  @override
  String get ui5bfa2ae0 => 'Alıcı dosyanın kaydedildiğini onayladı.';

  @override
  String ui93faae63(String p0) {
    return '$p0 tarafından iptal edildi.';
  }

  @override
  String get ui7cbb7401 => 'Aktarım iptal edildi.';

  @override
  String get ui9b839d1 => 'İstek durumu kontrol edilirken izin reddedildi.';

  @override
  String get ui1bae747e => 'Aktarım isteği artık mevcut değil';

  @override
  String get ui61753079 => 'Alıcı aktarımı kabul etmedi.';

  @override
  String get ui3434c2ff => 'Arkadaşınız aktarımı kabul etmedi.';

  @override
  String get ui3e21cc4b => 'Arkadaşınız aktarımı kabul etmedi';

  @override
  String get uia9b0c64 => 'Sizin tarafınızdan iptal edildi.';

  @override
  String get uidc1b10a2 => 'Sizin tarafınızdan iptal edildi';

  @override
  String get ui35eb80b5 => 'Aktarım iptal edildi';

  @override
  String get uif93b3e8e =>
      'Bağlantı zaman aşımına uğradı. Lütfen tekrar deneyin.';

  @override
  String get uidf515d7 => 'Aktarım iptal edilsin mi?';

  @override
  String uib454ab75(String p0) {
    return 'Bu işlem $p0 aktarımını durdurur ve geçerli oturumu sonlandırır.';
  }

  @override
  String get ui8228f82b => 'Aktarıma devam et';

  @override
  String get ui5f355512 => 'Aktarımı iptal et';

  @override
  String get ui6d23bbbc => 'Aktarım durduruluyor…';

  @override
  String get uib6e11c0e => 'Dosya alındı';

  @override
  String get ui538b10e9 => 'Aç';

  @override
  String get ui63890d31 => 'Klasörde göster';

  @override
  String get uia130993f => 'Başka bir aktarım sürüyor';

  @override
  String get ui17da6d71 => 'Mevcut aktarımı bitirip tekrar deneyin.';

  @override
  String ui10380094(String p0) {
    return 'Geçerli oturum: $p0';
  }

  @override
  String get ui3f5decad => 'Dosya ve geçmiş silindi';

  @override
  String get uifd4a0565 => 'Geçmişten kaldırıldı';

  @override
  String get uia8594442 => 'Dosya artık kullanılamıyor';

  @override
  String get uibd78d3a1 => 'Açma bu platformda kullanılamıyor';

  @override
  String get ui7607c754 => 'Klasörde gösterme bu platformda kullanılamıyor';

  @override
  String uie369b5f1(String p0) {
    return '\"$p0\" cihazı yeniden bağlandı. Başarısız aktarım sürdürülüyor…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'Arkadaşınız \"$p0\" çevrimiçi. Başarısız aktarım sürdürülüyor…';
  }

  @override
  String get ui9ed8952 => 'Seçilen dosyalar artık kullanılamıyor';

  @override
  String uic2540667(String p0) {
    return '$p0 dosya yeniden gönderime hazırlandı';
  }

  @override
  String get uifed724f6 => 'Dosya hazır. Göndermek için bir hedef seçin.';

  @override
  String get uiba26331a => 'Grup artık kullanılamıyor';

  @override
  String get uic658d87d => 'Dosyalar artık kullanılamıyor';

  @override
  String ui56056156(String p0) {
    return '$p0 kişisine yeniden gönderiliyor…';
  }

  @override
  String ui9a89f696(String p0) {
    return '$p0 dosya';
  }

  @override
  String get uia2a24532 => 'Dosya ve aktarım ayrıntıları';

  @override
  String get uic6ad2d39 => 'Dosya bilgileri';

  @override
  String get ui84aecf35 => 'Diskteki durum';

  @override
  String get ui789c166c => 'Yerelde mevcut';

  @override
  String get ui21b18e23 => 'Cihazda yok';

  @override
  String get uifd6a4df1 => 'Depolama yolu';

  @override
  String get ui8f1204 => 'Aktarım bilgileri';

  @override
  String get ui61fefc0a => 'Yön';

  @override
  String get ui1e9b3a8b => 'Gönderilen dosya';

  @override
  String get uifb1b510 => 'Alınan dosya';

  @override
  String get ui3d8e8284 => 'Karşı taraf';

  @override
  String get ui282db3b3 => 'Tamamlanma zamanı';

  @override
  String get ui6ed44af3 => 'Aktarım yolu';

  @override
  String get uic2fe21db => 'Güvenlik';

  @override
  String get ui5a874e8 => 'Uçtan uca şifreli';

  @override
  String get uic01ba290 => 'Standart bağlantı';

  @override
  String get uibd385078 => 'Panoya kopyalandı';

  @override
  String get uiaf6bd13a => 'Yeniden bağlanınca otomatik sürdür';

  @override
  String get ui53557dd =>
      'Karşı taraf çevrimiçi olduğunda aktarımı otomatik başlatır';

  @override
  String get ui210d68ec => 'Makbuzu paylaş';

  @override
  String get ui2514b55c => 'Dosyayı yeniden gönder';

  @override
  String get ui74b93237 => 'Makbuz başarıyla dışa aktarıldı';

  @override
  String get ui2094b3ad => 'Kanıt dışa aktarılamadı';

  @override
  String get ui500bcacd => 'Dosya yolu geçersiz';

  @override
  String get ui1acb7a85 => 'Dosya açılamadı';

  @override
  String get ui8d6d2c2f => 'Dosya açılamadı';

  @override
  String get ui59caa9be => 'Dosya paylaşılamadı';

  @override
  String get ui3e890e04 => 'Şurada aç…';

  @override
  String get ui4f856dd8 => 'Paylaş';

  @override
  String get uiec24245 => 'Ayrıntılar';

  @override
  String get uie3e47f => 'Dosya artık diskte yok';

  @override
  String get uiff50eb3 => 'Bu dosya türü için önizleme desteklenmiyor';

  @override
  String get ui7beee351 => 'Dosyaları sil';

  @override
  String ui91b42fd0(String p0) {
    return 'Seçilen $p0 aktarım bu cihazdan kalıcı olarak silinecek ve geçmişten kaldırılacak.';
  }

  @override
  String get ui5797ea6a => 'Sil';

  @override
  String get uie7409664 => 'Henüz aktarım yok';

  @override
  String get uie7ed6381 =>
      'Tamamlanan, başarısız olan, zaman aşımına uğrayan ve iptal edilen aktarımlar burada görünür; böylece onları hızlıca yeniden açabilir, yeniden gönderebilir ve kurtarabilirsiniz.';

  @override
  String get ui3f5279c5 => 'Veri';

  @override
  String get ui9c85df05 => 'Dosyayı aç';

  @override
  String get ui136a35ae => 'Ayrıntıları görüntüle';

  @override
  String get uib26d54ce => 'Seç / Toplu işlem';

  @override
  String get ui5f9ef9c3 => 'Geçmişten kaldır';

  @override
  String get uicc200e59 => 'Bilinmiyor';

  @override
  String get uif333e253 => 'Şifreli';

  @override
  String get ui7d96597f => 'Geçmiş';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return '$p0 aktarım  •  $p1 gönderildi  •  $p2 hacim';
  }

  @override
  String get ui3813826e => 'Geçmişi temizle';

  @override
  String get uic8612678 => 'Dosyayı sil';

  @override
  String uiea033631(String p0) {
    return '\"$p0\" bu cihazdan kalıcı olarak silinecek ve geçmişten kaldırılacak.';
  }

  @override
  String get uid485938d => 'Birlikte aç…';

  @override
  String get ui1236df3e => 'Dosyayı paylaş';

  @override
  String get ui38781f66 => 'Grubu yeniden gönder';

  @override
  String get ui121c8c1e => 'Yeniden gönder';

  @override
  String get ui5d8d5261 => 'Güvenilen cihazdan otomatik kabul edildi';

  @override
  String uid2ed9494(String p0) {
    return '$p0 konumuna kaydediliyor';
  }

  @override
  String uiddec938b(String p0) {
    return '$p0 indiriliyor…';
  }

  @override
  String get ui7348bc60 => 'Seçilen cihaz otomatik almaya hazırlanıyor.';

  @override
  String get ui1c278f46 => 'Alıcı cihaz dosyanın kaydedildiğini onayladı.';

  @override
  String get uibf2605b5 => 'Alıcı cihaz zamanında bağlanmadı.';

  @override
  String get ui7ecf7d6a => 'Bağlantı zaman aşımına uğradı';

  @override
  String get ui9d6aad16 => 'Ağınızı kontrol edip tekrar deneyin.';

  @override
  String get ui57610f00 => 'Aktarım iptal edilemedi';

  @override
  String get ui7a27ff7d => 'Kodu tara';

  @override
  String get ui912a6556 => 'Kodu gir';

  @override
  String get ui5d7875 => 'Bağlantı kodu veya bağlantısı';

  @override
  String get uidb89a899 => 'Bağlan';

  @override
  String ui69e2109a(String p0) {
    return '$p0 kişisine gönderiliyor';
  }

  @override
  String get ui213e90fa => 'Tekrar dene';

  @override
  String get ui14f08730 => 'Manuel kod';

  @override
  String get ui87f62cb7 => 'Kontrol ediliyor…';

  @override
  String get uicc19f4c0 => 'Kodum';

  @override
  String get ui9662f8e6 => 'Bağlantı panoya kopyalandı';

  @override
  String get uia15f37e4 => 'Bağlantı linkini kopyala';

  @override
  String get ui8aa23e3f => 'Ayrıntıları gizle';

  @override
  String get uidc152062 => 'Ayrıntıları göster';

  @override
  String get ui81adfaaa => 'Bağlantı kodu kopyalandı';

  @override
  String get ui26237259 => 'Bağlantı kodu \"Zap://connect\" ile başlamalıdır';

  @override
  String get uia726bd10 => 'Geçersiz bağlantı kodu biçimi';

  @override
  String get uid1dcc966 => 'Bağlantı kodunda gerekli bilgiler eksik';

  @override
  String get ui1db070cf =>
      'Bağlantı kodunda kullanıcı bilgisi eksik. Lütfen bağlantının tamamını yapıştırın.';

  @override
  String uifeb00abc(String p0) {
    return '$p0 cihazına bağlanılıyor…';
  }

  @override
  String get uidfbac333 =>
      'Cihaz henüz kaydedilmedi. Biraz sonra tekrar deneyin.';

  @override
  String get ui91379574 => 'Bağlanmak için giriş yapmalısınız';

  @override
  String get ui70048249 => 'Bağlantı kodu işlenemedi';

  @override
  String get uic5358468 => 'QR kodu tara';

  @override
  String get uida059c79 => 'Kamerayı bir Zap QR koduna doğrultun';

  @override
  String ui330fe8a5(String p0) {
    return '$p0 kişisine gönderilsin mi?';
  }

  @override
  String get ui86b3c8a8 => 'Göndermeden önce diğer cihazdaki adı kontrol edin.';

  @override
  String get ui65293d55 => 'Manuel bağlantı';

  @override
  String get uia16fe8e4 =>
      'Bu platformda QR tarama kullanılamıyor. Lütfen bağlantı kodunu elle girin:';

  @override
  String get uicbc2fe2 => 'Bağlantı kodu';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'Kamera izni gerekli';

  @override
  String get uid014e1bd =>
      'Kamera erişimi sistem ayarlarında engellenmiş. Etkinleştirmek için Ayarlar\'ı açın veya bağlantı kodunu elle girin.';

  @override
  String get uic55522fc =>
      'QR kodları taramak için kamera erişimi gerekiyor. Etkinleştirmek için Ayarlar\'ı açın veya bağlantı kodunu elle girin.';

  @override
  String get ui1336b4d6 => 'Ayarları aç';

  @override
  String get ui34462 => 'Elle gir';

  @override
  String get uif96641ba => 'Lütfen önce paylaşılacak dosyaları seçin';

  @override
  String get ui79b86482 => 'Yakındaki cihazı seç';

  @override
  String get ui14c7dcec => 'Hesabınızla giriş yapıldı';

  @override
  String ui5f6451c1(String p0) {
    return 'Cihaz $p0';
  }

  @override
  String get uiad97af38 => 'Etkin bağlantı bekleniyor.';

  @override
  String get uidb6dc985 => 'Grup kullanıcı tarafından iptal edildi.';

  @override
  String ui24e3c7be(String p0) {
    return 'Okunamayan dosya atlandı: $p0';
  }

  @override
  String get uif5dcb0bb => 'Arkadaş seç';

  @override
  String get ui6d441aba => 'Yerel bağlantı kullanılamıyor';

  @override
  String get ui9620257b =>
      'Aynı Wi-Fi veya hotspot\'taki yakın bir cihazı seçin ya da İnternet\'i seçin.';

  @override
  String ui6e664a47(String p0) {
    return '$p0 e-postasına sahip kullanıcı bulunamadı';
  }

  @override
  String get ui567eaecc => 'Aktarım alıcı tarafından reddedildi.';

  @override
  String get ui5717ee8e => 'Kabul edilen istekte hedef cihaz eksik.';

  @override
  String get ui28765aea => 'Alıcıdan yanıt yok.';

  @override
  String get uie1be7ddb => 'Klasörler burada desteklenmiyor';

  @override
  String get uia55cd584 =>
      'Klasör seçme mobil ve masaüstü sürümlerde kullanılabilir.';

  @override
  String get ui52b8bfaa => 'Klasör boş';

  @override
  String get uiaa3f8ce0 => 'Paylaşılacak dosyalar içeren bir klasör seçin.';

  @override
  String get ui58742b43 => 'Klasör eklendi';

  @override
  String uiec8c7db2(String p0, String p1) {
    return '$p1 konumundan $p0 dosya eklendi.';
  }

  @override
  String uicc0eb1a(String p0) {
    return '$p0 yinelenen dosya atlandı';
  }

  @override
  String get ui835808fb => 'Aktarım başladı';

  @override
  String ui856d5122(String p0, String p1) {
    return '$p1 için $p0 dosya kuyruğa alındı.';
  }

  @override
  String get ui300cf4c9 =>
      'Her iki cihazı da aynı Wi-Fi\'ye veya hotspot\'a bağlayın ya da İnternet\'i seçin.';

  @override
  String get uibdb86db1 => 'Önce dosya seçin';

  @override
  String get ui1d90bf8e =>
      'Hedef seçmeden önce bir veya daha fazla dosya seçin.';

  @override
  String get ui894da8a3 => 'Dosya göndermek için giriş yapmalısınız';

  @override
  String get uiee3b7825 => 'Son dosyayı yeniden gönderme burada kullanılamıyor';

  @override
  String get ui7898aac4 =>
      'Tarayıcıda dosya seçmek için normal seçiciyi kullanın.';

  @override
  String get uie6036a04 => 'Son dosya artık kullanılamıyor';

  @override
  String ui4757389d(String p0) {
    return '$p0 kişisine göndermek için başka bir dosya seçin.';
  }

  @override
  String get uie70470ef =>
      'Aynı Wi-Fi veya hotspot\'taki bir cihazı seçin ya da İnternet\'i kullanın.';

  @override
  String get ui8aca607b => 'Bu cihazda kabul edildi.';

  @override
  String get uid365c52f => 'Bağlantı bekleniyor…';

  @override
  String get uia83cf3e4 => 'Giriş gerekli';

  @override
  String get uifc27d663 => 'Dosya göndermeden önce lütfen giriş yapın.';

  @override
  String get ui141b4d41 => 'Önce e-postanızı doğrulayın';

  @override
  String get ui82ed0536 =>
      'Gelen kutunuzu kontrol edin, hesabınızı doğrulayın ve tekrar deneyin.';

  @override
  String get uic66ecba3 =>
      'Çıkarıldı: en fazla etkin uzak aktarım sayısına ulaşıldı.';

  @override
  String get ui9710b1e6 => 'Aktarım çıkarıldı';

  @override
  String ui222d636a(String p0) {
    return '$p0 etkin uzak aktarım sınırına ulaşıldı. En eski aktarım iptal edildi.';
  }

  @override
  String get uia20e7220 => 'Gelen dosya isteği';

  @override
  String get ui9396bdf6 => 'Seçtiğiniz klasöre kaydediliyor.';

  @override
  String uif03a7352(String p0) {
    return 'Bu işlem $p0 aktarımını durdurur ve geçerli bağlantıyı kaldırır.';
  }

  @override
  String get ui7a1a59cc => 'Gönderilecek kişi';

  @override
  String get ui792e2160 => 'Bir alıcı seçin, ardından dosyaları seçin.';

  @override
  String ui31d6d95d(String p0) {
    return '$p0 için bir alıcı seçin.';
  }

  @override
  String get uic627bfbe => 'Dosyaları değiştir';

  @override
  String get ui95bc003f => 'Alıcı ara';

  @override
  String get ui301a1bca => 'Yakında';

  @override
  String get ui17b9f9c => 'Cihazlarım';

  @override
  String get ui2db80312 => 'Doğrudan Wi-Fi alma kullanılamıyor';

  @override
  String get uif71092f2 =>
      'Bu cihaz yerel aktarım sunucusunu başlatamadı, bu yüzden diğer cihazlar ona doğrudan Wi-Fi üzerinden gönderemez. İnternet aktarımları çalışmaya devam eder.';

  @override
  String get uid740be84 => 'Yol: LAN soketi';

  @override
  String get ui44cad7a6 => 'LAN üzerinden bu cihaza kaydedildi.';

  @override
  String get uif9663874 => 'Dosya zaten mevcut olduğu için atlandı.';

  @override
  String get ui2b5d3fd5 => 'LAN üzerinden alıcı cihaza kaydedildi.';

  @override
  String ui32ab404a(String p0) {
    return 'LAN aktarımı başarısız: $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'Yol: LAN soketi | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'Yol: LAN soketi | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'Yol: Yerel Yakındaki';

  @override
  String get ui5e6f1bf1 => 'Yerel Yakındaki üzerinden bu cihaza kaydedildi.';

  @override
  String get ui2a951d42 => 'Gelen yakındaki dosya';

  @override
  String get ui48eddaf4 => 'Alıcı yerel Yakındaki aktarımını reddetti.';

  @override
  String get ui69cd4420 => 'Yakındaki\'yi kullanmak için tekrar giriş yapın.';

  @override
  String get ui54878ff8 =>
      'Yakındaki için bu cihazın kaydının tamamlanması gerekiyor.';

  @override
  String get uif36a7f67 => 'Yakındaki başlatılamadı. Lütfen tekrar deneyin.';

  @override
  String uic06fb671(String p0) {
    return '$p0 boyunca yakında görünür';
  }

  @override
  String uib026ff84(String p0) {
    return 'Yakındaki başlatılamadı. $p0';
  }

  @override
  String get uif0447a17 =>
      'Yerel Paylaşım\'ı kullanmak için aynı Wi-Fi\'ye veya hotspot\'a bağlanın.';

  @override
  String get uic52d5021 => 'Yakındaki hazır.';

  @override
  String get ui3b79aa8 => 'Alıcı tarafından iptal edildi.';

  @override
  String get ui1a22b397 =>
      'Aynı yerel ağda devam etmek için Tekrar dene\'ye dokunun.';

  @override
  String get ui584b2813 => 'Yakındaki cihazı doğrula';

  @override
  String get uie526e4a9 => 'Kod eşleşiyor';

  @override
  String get uiaef49b77 => 'Yakındaki oturumunun süresi doldu';

  @override
  String get ui1172895a => 'Yakındaki paylaşımını açıp tekrar deneyin.';

  @override
  String get uibff05de0 => 'Yakındaki kullanılamıyor';

  @override
  String get ui7dd1497a => 'Yakındaki aktarımı reddedildi';

  @override
  String get uic48aaa77 => 'Aktarım iptal edilsin mi?';

  @override
  String get ui76e862a => 'Devam et';

  @override
  String get ui8f6e8163 => 'Aktarım başarısız oldu';

  @override
  String get ui8e848f3 => 'Seçilen dosya bu oturumda okunamadı.';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => 'Doğrudan';

  @override
  String get uibeea5c62 => 'Aktarıcı';

  @override
  String get uic0cc603d => 'Dengeli';

  @override
  String get uie7f50dc1 => 'LAN için optimize';

  @override
  String get ui55e92233 => 'Aktarıcı için optimize';

  @override
  String get uibecb56cc => 'Devam etmek için aktarımı bu cihazda inceleyin.';

  @override
  String get ui8061cac0 => 'Gelen aktarım';

  @override
  String ui66888157(String p0) {
    return '$p0 incelemeye hazır.';
  }

  @override
  String get uieaf9dad1 => 'Yalnızca doğrudan bağlantılar';

  @override
  String get uia966d0f0 =>
      'Aktarıcı sunuculara şu anda ulaşılamıyor. Aktarımlar doğrudan bağlantı kullanacak ve kısıtlı ağlarda başarısız olabilir.';

  @override
  String uid66e00f2(String p0) {
    return 'İşlem gerekli: $p0 öğesini inceleyin';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 size bir dosya göndermek istiyor';
  }

  @override
  String get ui7f9bd4c => 'Bu dosya alınamadı';

  @override
  String get uia62c1875 => 'Bu dosya gönderilemedi';

  @override
  String get uia4392345 => 'Alınıyor';

  @override
  String get ui83fd00e9 => 'Gönderiliyor';

  @override
  String get uie84a8faf => 'Teslim edildi';

  @override
  String get uiffb5b7dd => 'Alıcının kaydetmesi bekleniyor';

  @override
  String get ui4d2c3701 => 'Biri size dosya göndermek istediğinde sizi uyarır';

  @override
  String get ui5be345b4 => 'Gönderilen veya alınan dosyaları gösterir';

  @override
  String get ui1d2c3b8b => 'Biten aktarımlar';

  @override
  String get uif92c11a3 =>
      'Bir aktarım bittiğinde veya başarısız olduğunda bildirir';

  @override
  String get uiae17e2d0 => 'Canlı aktarım güncellemeleri';

  @override
  String get ui9d70a4 =>
      'Etkin aktarımları durum çubuğunda canlı olarak gösterir';

  @override
  String get ui4f5a851d => 'Arka plan aktarımları';

  @override
  String get ui8cc7feb0 => 'Zap arka plandayken aktarımların sürmesini sağlar';

  @override
  String get ui682e977 => 'Diğer güncellemeler';

  @override
  String get uid5e1cfac => 'Zap\'ten diğer bildirimler';

  @override
  String get ui3ecdc898 => 'Aktarım sürüyor';

  @override
  String get uid63ab2d5 => 'Aktarımınız arka planda sürdürülüyor';

  @override
  String get ui9ddc09b => 'Bu cihaza kaydedildi';

  @override
  String get uib3eed218 => 'Alıcı cihaza kaydedildi';

  @override
  String get ui7d00138b => 'Bu cihazda aktarım sürüyor';

  @override
  String get uie51a102 => 'Alıcıya aktarım sürüyor';

  @override
  String get ui8877d311 => 'Bu güncellemeyi görmek için Zap\'i açın';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 size \"$p1\" göndermek istiyor';
  }

  @override
  String get ui2ac7a3f9 => 'Almaya hazırlanılıyor';

  @override
  String get uif74cf0e => 'Aktarım hazırlanıyor';

  @override
  String get uic9854ac => 'Aktarım reddedildi';

  @override
  String get uidb2a1cea => 'Aktarım kabul edilemedi';

  @override
  String get uif7b0257e => 'Aktarım reddedilemedi';

  @override
  String get ui4f748fdf => 'Aktarım isteği';

  @override
  String get ui183bdd3 =>
      'Bu aktarımı kabul etmeyi tamamlamak için Zap\'i açın.';

  @override
  String get ui85d95242 => 'Bu isteği reddetmeyi tamamlamak için Zap\'i açın.';

  @override
  String get uicc29904e =>
      'Uygulama zamanında açılamadı. Lütfen yeniden paylaşmayı deneyin.';

  @override
  String get uic5e1f8b =>
      'Doğrudan Wi-Fi kullanılamıyor — internet yolu kullanılıyor';

  @override
  String get ui126befb6 => 'Otomatik';

  @override
  String get ui8570d5 => 'Doğrudanı zorla';

  @override
  String get uid8ab261d => 'Aktarıcıyı zorla';

  @override
  String get ui7a9b0017 => 'İkisini de tut';

  @override
  String get ui60d134c0 => 'Mevcut olanı değiştir';

  @override
  String get ui75072687 => 'Yineleneni atla';

  @override
  String get ui3d54363b => 'Kimliği doğrulanmış bağlantı hazır.';

  @override
  String get uie030dc74 => 'Yoklama zaman aşımına uğradı.';

  @override
  String get ui9dd9ee2a =>
      'Aktarım başladıktan sonra LAN yüklemesi başarısız oldu';

  @override
  String get ui28b223a8 => 'Yerel';

  @override
  String get uida0f373 => 'Uzak';

  @override
  String get ui96668938 =>
      'Yerel bağlantıyı tercih eder, yoksa interneti kullanır.';

  @override
  String get ui328845a1 =>
      'Aynı Wi-Fi\'yi veya hotspot\'u kullanın. İnternete geçiş yok.';

  @override
  String get ui2ea7ce3d =>
      'Başka bir cihaza ulaşmak için internet bağlantısı kullanın.';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return '\"$p0\" dosyası $p1 kişisine gönderilemedi';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return '\"$p0\" dosyası $p1 kişisinden alınamadı';
  }

  @override
  String get ui3352afdc => 'Beklemede';

  @override
  String get ui383a8dc6 => 'Kabul bekleniyor';

  @override
  String get ui41d09a60 => 'Kabul edildi';

  @override
  String get ui30e84ec7 => 'Bağlanıyor';

  @override
  String get uiabc58ffc => 'Aktarılıyor';

  @override
  String get uif47b555d => 'Kurtarılıyor';

  @override
  String get uiec88aab2 => 'Tamamlandı';

  @override
  String get ui5579c3d4 => 'Başarısız';

  @override
  String get uia62b09bc => 'İptal edildi';

  @override
  String get ui478d190e => 'Doğrulanmadı';

  @override
  String get uic89721e5 => 'Doğrulandı';

  @override
  String get uicfc2598b => 'Doğrulama başarısız';

  @override
  String get uife5bd142 => 'Doğrulama atlandı';

  @override
  String get uif7f62b49 => 'Sonra';

  @override
  String get ui8614a9ee => 'Etkinleştir';

  @override
  String get ui2e823442 => 'Al';

  @override
  String get uic4e23f84 => 'QR kodunu göster';

  @override
  String get ui3bc0e3b7 => 'Bağlanmak için tarayın';

  @override
  String get ui3dd0a1d9 =>
      'Bir dosya seçin, ardından hesabınızdaki başka bir cihaza gönderin.';

  @override
  String get uie13c6bd0 =>
      'Önce tarayın, dosyaları yalnızca bir cihaz bulunduktan sonra seçin.';

  @override
  String get uic0a8e29e =>
      'Bir dosya seçin, ardından kişilerinizden birine gönderin.';

  @override
  String get ui2fce5efe =>
      'Kendi cihazlarınızın hızlıca tarayıp bağlanmasını sağlayın.';

  @override
  String get ui90344cd2 => 'Yakından alma durduruldu';

  @override
  String get uib3e104e6 => 'Bu cihaz artık yerel ağda görünmüyor.';

  @override
  String get uid9b1545a => 'Yakından alma etkinleştirildi';

  @override
  String get uidb25d2e4 =>
      'Bu cihaz aynı yerel ağda 15 dakika boyunca görünür.';

  @override
  String get ui37c9f0fa => 'İnterneti kullan';

  @override
  String get ui6a7bbb34 => 'Arkadaş ekle';

  @override
  String get uiaff0c27f => 'Bağlantı seçenekleri';

  @override
  String get uiafa6c0a3 => 'Yeniden ara';

  @override
  String get uib46dd872 => 'Bu içerik önizlenemedi.';

  @override
  String get ui658f3664 => 'Kopyala';

  @override
  String get ui173a8def => 'Bağlantıyı aç';

  @override
  String get ui1ecc4ef9 => 'Bu bağlantı açılamadı.';

  @override
  String get ui6d2a6275 =>
      'Mevcut taslağınız bu metin veya bağlantıyla değiştirilecek.';

  @override
  String get uiff76963e => 'Bu içerik hazırlanamadı. Lütfen tekrar deneyin.';

  @override
  String get ui8cffd9d1 => 'Metin veya HTTP/HTTPS bağlantısı';

  @override
  String get uif2d8afbf => 'Alıcı seç';

  @override
  String get ui98bfff6f => 'Hazırlanıyor';

  @override
  String get uic9450e48 => 'Bekleniyor';

  @override
  String get ui299ee3d4 => 'Doğrulanıyor';

  @override
  String get uied8ccc73 => 'Güvenli kanal hazırlanıyor';

  @override
  String get ui4a737cc6 => 'Karşı tarafın onayı bekleniyor';

  @override
  String get uib0a79728 => 'Dosyalar taşınıyor';

  @override
  String get uic9bf778 => 'Bütünlük denetimi yapılıyor';

  @override
  String get ui6dc68a8b => 'Makbuz Geçmiş\'te mevcut';

  @override
  String get ui675d458e => 'İşlem düğmelerinden yeniden deneyin';

  @override
  String get ui5207cfce => 'Geçmiş\'ten sürdürün veya yeniden gönderin';

  @override
  String get ui59ec076 => 'Devam etmek için güncelleme gerekiyor.';

  @override
  String get ui5edca568 => 'Uygulama güncel.';

  @override
  String get ui40c424d6 => 'Uygulama güncelleme durumu henüz yüklenmedi.';

  @override
  String get ui27b05f68 => 'Güncellemeler denetleniyor';

  @override
  String get ui825b7695 => 'Güncelleme gerekli';

  @override
  String get uibbbbda26 => 'Güncellemek için yeniden başlat';

  @override
  String get ui676409df => 'Güncelleme mevcut';

  @override
  String get ui889579c => 'Güncelleme başlatılamadı';

  @override
  String uib883fc60(String p0) {
    return 'Bulut işlevi başarısız oldu (HTTP $p0)';
  }

  @override
  String get ui4941342a =>
      'İşlem zaman aşımına uğradı. Bağlantıyı kontrol edip tekrar deneyin.';

  @override
  String get uia7c8539 => 'Ağ kullanılamıyor. Yeniden bağlanıp tekrar deneyin.';

  @override
  String get ui20fb27c9 =>
      'Depolama erişimi başarısız. Dosyanın varlığını ve izinleri kontrol edin.';

  @override
  String get ui79280c61 =>
      'Devam etmek için izin gerekiyor. Erişim ayarlarını güncelleyin.';

  @override
  String get ui7fc42596 =>
      'Hizmet geçici olarak kullanılamıyor. Kısa süre sonra tekrar deneyin.';

  @override
  String get ui73a78f5c =>
      'Erişim reddedildi. Hesap izinlerini doğrulayıp tekrar deneyin.';

  @override
  String get ui4877bc61 =>
      'Kimlik doğrulamanın süresi doldu. Tekrar giriş yapıp yeniden deneyin.';

  @override
  String get uib61a81f9 =>
      'Hizmete ulaşılamıyor. Bağlantıyı kontrol edip tekrar deneyin.';

  @override
  String get uibaf32f26 =>
      'Hizmet şu anda kullanılamıyor. Biraz sonra tekrar deneyin.';

  @override
  String get uib3e407d5 =>
      'Ağ sorunu algılandı. Bağlantıyı kontrol edip tekrar deneyin.';

  @override
  String get ui6a8b7280 =>
      'Hizmet şu anda kullanılamıyor. Kısa süre sonra tekrar deneyin.';

  @override
  String get ui4670fe76 =>
      'Geçersiz giriş veya desteklenmeyen veri. Lütfen kontrol edip tekrar deneyin.';

  @override
  String get uif7eb6dc4 => 'Zaman aşımı';

  @override
  String get uiddf203fe => 'Bu sürümde güncellemeler kullanılamıyor.';

  @override
  String get ui23ca2c1c =>
      'Uygulama içi güncellemeleri test etmek için bir Shorebird yayın sürümü kullanın.';

  @override
  String get uia96577a4 => 'Uygulama zaten güncel.';

  @override
  String get uib37ba663 => 'Güncelleme mevcut.';

  @override
  String get ui2ea337a6 =>
      'Shorebird henüz yama boyutunu ve indirme ilerlemesini sunmuyor.';

  @override
  String get ui429ca228 => 'Güncelleme başarıyla indirildi.';

  @override
  String ui4f0090fc(String p0) {
    return '$p0 yaması hazır ve yeniden başlatmadan sonra uygulanacak.';
  }

  @override
  String get uia7fb6121 =>
      'İndirilen yamayı uygulamak için uygulamayı yeniden başlatın.';

  @override
  String get uibe6379ec => 'İndirilmiş bir güncelleme uygulanmayı bekliyor.';

  @override
  String uidd414563(String p0) {
    return '$p0 yaması hazır. Güncellemeyi tamamlamak için uygulamayı yeniden başlatın.';
  }

  @override
  String get ui2aebbf4 =>
      'Güncellemeyi tamamlamak için uygulamayı yeniden başlatın.';

  @override
  String get ui910d6c54 => 'Yığın izi:';

  @override
  String get uicb4844e6 => 'Reddet';

  @override
  String get ui744f18ca => 'Seçilenleri kabul et';

  @override
  String uia8ce5bdf(String p0) {
    return 'Boş alan: $p0';
  }

  @override
  String get ui539307de => 'İndirilenler';

  @override
  String get uif8f3c436 => 'Diğer dosyalar';

  @override
  String get ui6749c5ea => 'Bir metin veya bağlantı girin.';

  @override
  String get ui403528f5 => 'Metin en fazla 64 KiB olmalıdır.';

  @override
  String get uibafcdd26 => 'Geçerli bir HTTP veya HTTPS bağlantısı girin.';

  @override
  String get ui93a27e55 => 'Sıfırlama başarısız';

  @override
  String get ui743c7de0 => 'Lütfen tekrar deneyin.';

  @override
  String get uib62966b7 => 'Giriş başarısız';

  @override
  String get uibb5088ab => 'Yeniden gönderme başarısız';

  @override
  String get ui5a5fd5d => 'Kısa süre sonra tekrar deneyin.';

  @override
  String get ui6dc44571 => 'Yenileme başarısız';

  @override
  String get uicd97d886 => 'Kayıt başarısız';

  @override
  String get uia57007d7 => 'Ad güncellenemedi';

  @override
  String get uia636709e => 'Günlükler gönderilemedi';

  @override
  String get uiddf4f36b => 'Depolama erişimini kontrol edip tekrar deneyin.';

  @override
  String get ui68939bad => 'Günlükler temizlenemedi';

  @override
  String get ui96b112a1 => 'Ayarlar güncellenemedi';

  @override
  String get uif74b459a => 'Kullanıcının engeli kaldırılamadı';

  @override
  String get ui433d7a46 => 'Aktarım isteği kabul edilemedi.';

  @override
  String get uidab04c8e => 'Lütfen yeniden iptal etmeyi deneyin.';

  @override
  String get ui111d6118 => 'Geçmiş temizlenemedi';

  @override
  String get uid85891e0 => 'Öğe kaldırılamadı';

  @override
  String get ui37b532df => 'Yeniden gönderme hazırlanamadı';

  @override
  String get ui659e4021 =>
      'Lütfen dosyaların varlığını kontrol edip tekrar deneyin.';

  @override
  String get ui9a1e579f => 'Uzak aktarım başarısız oldu';

  @override
  String get ui43abdc9 =>
      'Bağlantıyı ve hedefin erişilebilirliğini kontrol edip tekrar deneyin.';

  @override
  String get ui4593fae8 => 'Kullanıcı bulunamadı';

  @override
  String get ui6631dde3 =>
      'E-postayı ve bağlantıyı kontrol edip tekrar deneyin.';

  @override
  String get ui91d68789 => 'Dosyalar seçilemedi';

  @override
  String get ui2194336e => 'Depolama erişimini kontrol edip tekrar deneyin.';

  @override
  String get ui939972b6 => 'Klasör seçilemedi';

  @override
  String get uif99572e0 =>
      'Klasör erişim izinlerini kontrol edip tekrar deneyin.';

  @override
  String get ui6e13cbcb =>
      'Bağlantıyı kontrol edip yeniden göndermeyi deneyin.';

  @override
  String get uiff9fd14e =>
      'Alıcının erişilebilirliğini kontrol edip tekrar deneyin.';

  @override
  String get ui5f8d9a4a => 'Yakındaki aktarımı başlatılamadı. Tekrar deneyin.';

  @override
  String get uia79b77ff =>
      'Hedef cihaza ulaşılamadı. Biraz sonra tekrar deneyin.';

  @override
  String get ui55c5943a => 'Yakındaki aktarımı başarısız oldu';

  @override
  String get uiebb598e8 =>
      'Her iki cihazın da aynı ağda olduğundan emin olup tekrar deneyin.';

  @override
  String get ui5dd76094 => 'Beklenmeyen bir hata oluştu. Ekip bilgilendirildi.';

  @override
  String get ui14515e31 => 'Bilinmeyen cihaz';

  @override
  String get uicc810ae4 => 'Kopyalanan bağlantıyı paylaş';

  @override
  String get ui27e1123 => 'Kopyalanan metni paylaş';

  @override
  String get ui4b0fd830 => 'Kapatmak için × simgesine dokunun';

  @override
  String get uibbd12f21 => 'Cihazdan cihaza doğrudan paylaşım';

  @override
  String get uib71d4612 =>
      'Yakındaki cihazlara veya arkadaşlarınıza doğrudan göndermek için fotoğraf, video veya klasör seçin.';

  @override
  String get uicb7a044f => 'Arkadaşlara görünür';

  @override
  String get uidbaec539 => 'Gizli — görünür olmak için dokunun';

  @override
  String get uia9789e95 => 'Zap güncellemesi';

  @override
  String get ui642d8934 => 'Güncelleme denetimi';

  @override
  String get uiedd06259 => 'Sürüm bilgisi yok';

  @override
  String ui1609c444(String p0) {
    return 'Geçerli sürüm: $p0';
  }

  @override
  String get ui6f2c7466 => 'Devam ederek şunu kabul etmiş olursunuz:';

  @override
  String get ui2526541f => 'Gizlilik Politikası';

  @override
  String get uid63843d4 => 'Işık hızında aktarın';

  @override
  String get uic47c37c8 => 'Çevrimdışı';

  @override
  String get uid0efcbee => 'Tümünü kabul et';

  @override
  String get ui60937e5e => 'Tümünü reddet';

  @override
  String get uiccc53ed6 => 'Favorilerden çıkar';

  @override
  String get ui7c6c19ed => 'Favorilere ekle';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · Beklemede';
  }

  @override
  String get uic197c7e2 => 'Atla';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => 'Almaya hazır';

  @override
  String get uif3e05a2c => 'Alex\'in Pixel 9\'u';

  @override
  String get ui5f1c1daf => 'Aynı Wi-Fi ağı';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 dosya · 4,8 GB';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8,2 GB';

  @override
  String get uie427b7c => 'Uçtan uca doğrulanmış';

  @override
  String get ui959e38be => 'Güvenlik kodu:';

  @override
  String get uic02ae80 => 'Aktarımlar asla yerel ağınızdan çıkmaz';

  @override
  String get ui694c5671 => '58 MB/sn';

  @override
  String get uibdaa9426 => '3,2 GB / 4,5 GB';

  @override
  String get uife5eef91 => '18 sn kaldı';

  @override
  String get uia143683f =>
      'Bu işlem hesabınızı, profilinizi ve aktarım meta verilerinizi kalıcı olarak siler. Son işlemin kilidini açmak için DELETE yazın.';

  @override
  String get ui819f3fe => 'Verileriniz';

  @override
  String get uib307f160 =>
      'Hesap ayarlarınızı ve aktarım meta verisi istatistiklerinizi içeren bir paket oluşturun.';

  @override
  String uic748bef3(String p0) {
    return 'Son istek: $p0';
  }

  @override
  String get uib10d4f4e => 'Hesabınızı sildikten sonra geri dönüş yoktur.';

  @override
  String get uia620b366 => 'Sorularınız veya veri talepleriniz mi var?';

  @override
  String get ui3d2097b4 => 'İlk kurulum';

  @override
  String get ui32e60e16 => 'Sonra bitireceğim';

  @override
  String get uib281961f => 'Denenecek başka şeyler';

  @override
  String get ui603ef3f7 => 'Etkinlik ve depolama';

  @override
  String get ui6a180d15 => 'Dosyaları yönet';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'Zap, $p1 aktarımda $p0 taşıdı.';
  }

  @override
  String get ui7ca39490 => 'Tüm sistemler etkin';

  @override
  String get ui77006e3e => 'Sistem yapılandırması';

  @override
  String get ui884edc85 => 'Dosyaları anında göndermeye ve almaya hazırsınız.';

  @override
  String get ui72bb6e29 =>
      'Yakın paylaşımı etkinleştirmek için aşağıdaki gerekli izinleri verin.';

  @override
  String ui917dae9(String p0, String p1) {
    return '$p1 öğeden $p0 tanesi yapılandırıldı';
  }

  @override
  String get ui7da450dc =>
      'Zap\'in bağlantınızı nasıl yönlendireceğini seçin ve özel STUN/TURN sunucuları yapılandırın.';

  @override
  String get uie352a53a => 'Sistem tepsisine küçült';

  @override
  String get uief198661 => 'Uygulamadan çık';

  @override
  String get uib4bb78d9 => 'Avatar seç';

  @override
  String get ui6e3c0713 => 'Arka plan rengi seç';

  @override
  String get uif9528907 =>
      'Sistem iznini aşağıdaki üç uyarı kategorisinden ayrı olarak yönetin.';

  @override
  String get ui97c1cc57 =>
      'Sistem bildirimleri şu anda engelli; bu tercihler izin geri verildiğinde uygulanacak.';

  @override
  String get ui83fd046f => 'E-posta aramasında görünürlük';

  @override
  String get ui1fc1a882 => 'Engellenen kişiler';

  @override
  String get ui4a4ae4ba => 'Şu anda kimse engellenmedi.';

  @override
  String get uic2c76cb1 => 'Düzenle';

  @override
  String get ui138f40b0 => 'Dosyalara göz at';

  @override
  String get ui43efba47 => 'Fotoğraf, video, belge veya arşiv seçin';

  @override
  String get uif4acc73a => 'Hedef seçimine hazır';

  @override
  String get ui74a0ae7 => 'Gönderim kuyruğunuzu oluşturun';

  @override
  String uid7a29917(String p0) {
    return '$p0 dosyanın yolu eksik. Göndermeden önce kaldırın veya değiştirin.';
  }

  @override
  String get ui13d0aec => '0 dosya · 0 KB';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 hazır | $p1';
  }

  @override
  String get ui3bef723f => 'Ayrıntı yok';

  @override
  String get ui72a02209 => 'Medya dosyası bulunamadı';

  @override
  String get ui927aaf9a => 'Video oynatılamadı';

  @override
  String get uibcade02b => 'Analiz';

  @override
  String ui3826ddde(String p0) {
    return '$p0 seçildi';
  }

  @override
  String get ui2124c3c5 => '7 günlük hacim';

  @override
  String uidfa4f7c7(String p0) {
    return 'En fazla: $p0';
  }

  @override
  String get uibba2a3f0 => 'Göster';

  @override
  String get uiade3b28d => 'Dosyayı ve geçmişi sil';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 dosya';
  }

  @override
  String get ui8300979f => 'Grup özeti';

  @override
  String get uiee83229e => 'Aktarım özeti';

  @override
  String get uic5f11e28 => 'Aktarım başarılı';

  @override
  String get ui1b927d2 => 'Gönderilen:';

  @override
  String get ui72ad2498 => 'Gönderen:';

  @override
  String get uib4a5eeab => 'Kamerayla tarama kullanılamıyor';

  @override
  String get ui4bc33d06 =>
      'Eşleştirmek ve dosyalarınızı göndermek için diğer cihazda gösterilen bağlantı kodunu girin.';

  @override
  String get ui21350d43 => 'Bağlantı kuruldu';

  @override
  String get uicba1427f => 'Bağlantı QR\'ı taranıyor…';

  @override
  String get uid781bc61 => 'Kodunuz henüz gösterilemiyor';

  @override
  String get ui9391d555 =>
      'Bu cihazın kurulumu tamamlanıyor. Biraz sonra tekrar deneyin.';

  @override
  String get ui90a7e9cd =>
      'Yakındaki cihazların gerçekten siz olduğunuzu doğrulayabilmesi için Zap\'e giriş yapın.';

  @override
  String ui7d564449(String p0) {
    return 'Cihaz: $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'Kullanıcı: $p0';
  }

  @override
  String get uifd349395 => 'Şu anda yakında kullanılabilir cihaz yok';

  @override
  String get ui5808e843 => 'Yerel yakın';

  @override
  String get ui5c29b1fb => 'Arkadaş bulunamadı';

  @override
  String ui1cae4d3b(String p0) {
    return '$p0 kişisinden otomatik kabul edildi — aktarım başlıyor';
  }

  @override
  String ui6199fa64(String p0) {
    return 'Göndermeden önce bu kodu $p0 ile karşılaştırın.';
  }

  @override
  String ui5455f616(String p0) {
    return 'Dosya almadan önce $p0 kişisinden bu kodu onaylamasını isteyin.';
  }

  @override
  String ui4289de6b(String p0) {
    return '$p0 şimdi durdurulsun mu? Kısmi veriler silinecek ve aktarım sürdürülmeyecek.';
  }

  @override
  String get uif174705b => 'Durum çubuğu güncellemelerini etkinleştir';

  @override
  String get ui1d350ed9 =>
      'Dosya aktarım ilerlemesini gerçek zamanlı olarak durum çubuğu çipinde ve sürekli bildirimlerde görün.';

  @override
  String get ui4da23db0 => 'Önce alıcıyı, sonra dosyaları seçin';

  @override
  String get uib7833b1d =>
      'Önce dosyaları, ardından nereye gönderileceğini seçin.';

  @override
  String get ui5ba40b6c =>
      'Diğer cihazların bu cihaza nasıl dosya göndereceğini seçin.';

  @override
  String get ui9a76fea7 => 'Etkin aktarımlar';

  @override
  String get ui4e66f4c5 => 'Kullanılabilir alıcı yok';

  @override
  String get ui18f82bd3 =>
      'Her iki cihazı da aynı Wi-Fi\'ye veya hotspot\'a bağlayıp Zap\'i açın. Yerel mod internete geçmez.';

  @override
  String get uid3ffc33f =>
      'Her iki cihazı da internete bağlayıp Zap\'i açın. Bağlanmak için bir arkadaş ekleyin veya QR kodunu tarayın.';

  @override
  String get ui76d1b7d7 =>
      'Zap\'i başka bir cihazda açın. Yerel bağlantı için aynı Wi-Fi\'yi kullanın ya da internet üzerinden göndermek için bir arkadaş ekleyin.';

  @override
  String get ui8fd4cc07 => 'Son etkinlik';

  @override
  String get uia475d9f3 => 'Tümünü gör';

  @override
  String get ui1b4eb2a => 'Otomatik (önerilen)';

  @override
  String get ui3e142d5e => 'Metin';

  @override
  String get ui8e08e589 => 'Bağlantı';

  @override
  String ui7e289577(String p0, String p1) {
    return 'Dosya $p0/$p1';
  }

  @override
  String get uide98eb3e => 'Bu ekran gösterilemedi:';

  @override
  String get uif1c67ab1 => 'Kaydetme yeri';

  @override
  String get uief87c8fb => 'Dosya zaten varsa';

  @override
  String get uic6e4fcbf =>
      'Sonraki istekler kayıtlı klasörünüzü ve yineleme kuralınızı kullanacak.';

  @override
  String ui3f51462b(String p0) {
    return 'Seçilen boyut: $p0';
  }

  @override
  String get ui823681e8 => 'Alınacak dosyalar';

  @override
  String uie7855fa0(String p0, String p1) {
    return '$p0/$p1 seçildi';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return '$p0 dosya · $p1';
  }

  @override
  String get ui52f50eae => 'Ana sayfa';

  @override
  String get ui6de87ae9 => 'Zayıf';

  @override
  String get ui82fa0d53 => 'Orta';

  @override
  String get ui7a8c7df8 => 'İyi';

  @override
  String get uidad409a => 'Güçlü';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => 'Sıcak parşömen açık tema';

  @override
  String get ui55e3ba2f => 'Derin kömür koyu tema';

  @override
  String get uif6fe6860 => 'Saf OLED siyahı';

  @override
  String get ui6a4179d8 => 'Ek izin gerekmiyor';

  @override
  String get ui3966b4e5 =>
      'Bu cihaz, ayrı bir bildirim izni istemeden Zap uyarılarını gösterebilir.';

  @override
  String get ui59a6ebea => 'Bildirimler açık';

  @override
  String get uiab0ffc47 => 'Bu cihazda aktarım uyarıları etkin.';

  @override
  String get uibdb15edc => 'Bildirimler kapalı';

  @override
  String get ui81aead6b =>
      'Aktarım isteklerini ve ilerleme uyarılarını almak için açın.';

  @override
  String get ui3fe0ca70 => 'Sistem ayarlarında engellendi';

  @override
  String get uiea76c8ab =>
      'Bildirimleri yeniden açmak için sistem ayarlarını açın.';

  @override
  String get ui79d04770 => 'Geçmişi görüntüle';

  @override
  String get ui4e4885ac => 'Makbuzu görüntüle';

  @override
  String get ui5353e207 => 'Zap aktarımı';

  @override
  String get uid48ce16f => 'Almaya hazırlanılıyor…';

  @override
  String get uid6a53243 => 'Bu cihazda işlem gerekli';

  @override
  String get ui67dde974 => 'Gelen istek';

  @override
  String get ui444dd63a => 'Göndermeye hazırlanılıyor';

  @override
  String get ui349f4172 => 'Giden aktarım';

  @override
  String get uie6cbf045 => 'Gönderene bağlanılıyor';

  @override
  String get ui980aa8d3 => 'Alıcıya bağlanılıyor';

  @override
  String get ui1c282c33 => 'Kabul edildi. Gönderen bekleniyor';

  @override
  String get ui92a54e06 => 'Onay bekleniyor';

  @override
  String get ui38be57e4 => 'Bu cihazda alınıyor';

  @override
  String get ui5d93a339 => 'Alıcıya gönderiliyor';

  @override
  String get ui6e0a640c => 'Alma sürdürülüyor';

  @override
  String get uif4f6d601 => 'Gönderme sürdürülüyor';

  @override
  String get uid285f18e => 'Bu cihaza kaydediliyor';

  @override
  String get uia613a292 => 'Alıcının kaydetme onayı bekleniyor';

  @override
  String get ui652ef2f5 => 'Alma tamamlanıyor';

  @override
  String get ui4a9494b6 => 'Gönderme tamamlanıyor';

  @override
  String get ui699ef19 => 'Aktarım tamamlandı';

  @override
  String get ui36df4431 => 'Bu cihazdaki mevcut dosya korundu';

  @override
  String get ui3bd2fc46 => 'Alıcı mevcut dosyayı korudu';

  @override
  String get uia5d944ca => 'Aktarım atlandı';

  @override
  String get uia16b60bf => 'Bu cihaza kaydedilemedi';

  @override
  String get ui1cd10190 => 'Alıcı dosyayı kaydedemedi';

  @override
  String get ui5290260f => 'Aktarım durduruldu';

  @override
  String get uid95075eb => 'Aktarım güncellemesi';

  @override
  String get ui9e437c74 => 'Kuyrukta';

  @override
  String get ui86e0e3ee => 'Tamamlanıyor';

  @override
  String get uiSidebarExpand => 'Kenar çubuğunu genişlet';

  @override
  String get uiSidebarCollapse => 'Kenar çubuğunu daralt';

  @override
  String get uiManageSavedDevice => 'Kayıtlı cihazı yönet';

  @override
  String get uiRemoveSavedDevice => 'Kayıtlı cihazı kaldır';

  @override
  String uiQueuePosition(String p0) {
    return 'Kuyruk #$p0';
  }

  @override
  String get uiaf34335c => 'İnternet';

  @override
  String get ui62fda38d => 'Nasıl bağlanır';

  @override
  String get ui4b91d34b => 'Bunun yerine interneti kullan';

  @override
  String get uic5f1f3fb => 'Mümkünse yakından, değilse internet üzerinden.';

  @override
  String get ui982b5338 =>
      'Yalnızca aynı Wi-Fi veya hotspot. İnternet gerekmez.';

  @override
  String get ui1b5b590f => 'Her iki cihaz da çevrimiçiyse her yerde çalışır.';

  @override
  String get uie99bd022 => 'Cihazlar aranıyor…';

  @override
  String get uie3f24339 =>
      'Zap\'i diğer cihazınızda açın veya bir arkadaş ekleyin.';

  @override
  String get uife31b3f8 =>
      'Zap\'i aynı Wi-Fi veya hotspot\'taki bir cihazda açın.';

  @override
  String get ui13820c38 =>
      'Bağlanmak için bir arkadaş ekleyin veya QR kodunu tarayın.';

  @override
  String get uifd8a0849 =>
      'Gönderdiğiniz veya aldığınız her şey burada görünür.';

  @override
  String uif61870e7(String p0) {
    return '$p0 aktarım sürüyor';
  }

  @override
  String get ui502b7d7a => 'Bu işlem bitene kadar Zap\'i açık tutun';

  @override
  String get ui1aed6aaa =>
      'iOS, uygulamadan çıktıktan yaklaşık 30 saniye sonra aktarımları duraklatır.';

  @override
  String get ui5d0f1e01 => 'Göndermek için dosyaları bırakın';

  @override
  String get ui32d7a557 => 'Atlandı';

  @override
  String get uif050c067 => 'Reddedildi';

  @override
  String get uid29421ef => 'Eşleşme yok';

  @override
  String get uic7dd223e => 'Aramanız veya filtrelerinizle eşleşen bir şey yok.';

  @override
  String get ui240d53c9 => 'Filtreleri temizle';

  @override
  String get ui4c107cc7 => 'Eski aktarımlar aranıyor…';

  @override
  String get uie7c0775e => 'Bugün';

  @override
  String get ui93ae68c7 => 'Dün';

  @override
  String get uif0a1b2c3 => 'Paylaşılacak klasörü seçin';

  @override
  String ui3c9d5e71(String p0) {
    return '$p0 okunamayan öğe atlandı';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'Klasör taranıyor… $p0 dosya';
  }

  @override
  String get uid4e6f803 =>
      'İnternet üzerinden cihazlarınız ve arkadaşlarınızla paylaşın.';

  @override
  String get uiSenderCancelled => 'Gönderen iptal etti';

  @override
  String get uiChooseReceiveFolder =>
      'Alınan dosyaların nereye kaydedileceğini seçin';

  @override
  String get uiVerifyEmailPending =>
      'Henüz doğrulanmadı. Gönderdiğimiz e-postadaki bağlantıyı açın, ardından tekrar kontrol edin. Bu bir dakika sürebilir; spam klasörünüzü de kontrol edin.';

  @override
  String get uiVerifyEmailWrongAddress => 'Adres yanlış mı?';

  @override
  String get uiVerifyEmailUseDifferent => 'Farklı bir e-posta kullan';

  @override
  String get uiTransferSendingNow => 'Gönderiliyor…';

  @override
  String get uiTransferReceivingNow => 'Alınıyor…';

  @override
  String get uiTransferSending => 'Gönderiliyor';

  @override
  String get uiTransferReceiving => 'Alınıyor';

  @override
  String uiTransferTimeLeft(String p0) {
    return 'Yaklaşık $p0 kaldı';
  }

  @override
  String uiTransferToTarget(String p0) {
    return 'Alıcı: $p0';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return 'Gönderen: $p0';
  }

  @override
  String get uiTransferWaitingForSender => 'Gönderen bekleniyor';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return '$p0 kişisinin göndermesi bekleniyor';
  }

  @override
  String get uiTransferFailedSendHint =>
      'Bu dosya bitmeden bağlantı koptu. Geçmiş\'ten yeniden gönderebilirsiniz.';

  @override
  String get uiTransferFailedReceiveHint =>
      'Bu dosya bitmeden bağlantı koptu. Gönderenden yeniden göndermesini isteyin.';

  @override
  String get uiTargetNearbyDevice => 'Yakındaki cihaz';

  @override
  String get uiTargetOnYourNetwork => 'Ağınızda';

  @override
  String get uiTargetCloseBy => 'Yakında';

  @override
  String get uiTargetOpenZapOnDevice => 'Bu cihazda Zap\'i açın';

  @override
  String get uiTargetOnYourWifi => 'Wi-Fi\'nizde';

  @override
  String get uiTargetNotFoundNearby => 'Henüz yakında bulunamadı';

  @override
  String get uiTargetOverInternet => 'İnternet üzerinden';

  @override
  String get uiTargetOfflineRequest => 'Çevrimdışı · bir istek alacak';

  @override
  String get uiTargetFriendFallback => 'Arkadaş';

  @override
  String get uiTargetRoleMyDevice => 'Cihazım';

  @override
  String get uiTargetAvailable => 'Kullanılabilir';

  @override
  String get uiModeAutoSummary =>
      'Otomatik bağlanır: mümkünse yakından, değilse internet üzerinden.';

  @override
  String get uiHotspotHelpLink => 'Wi-Fi yok mu? Hotspot kullanın';

  @override
  String get uiHotspotHelpTitle => 'Wi-Fi olmadan paylaşın';

  @override
  String get uiHotspotHelpIntro =>
      'Bir telefonun hotspot\'u ağ olabilir. Zap da iki cihaz arasında doğrudan gönderir.';

  @override
  String get uiHotspotStepTurnOn =>
      'Bir telefonda Ayarlar\'dan mobil hotspot\'u açın.';

  @override
  String get uiHotspotStepJoin =>
      'Diğer cihazda o hotspot\'un Wi-Fi ağına katılın.';

  @override
  String get uiHotspotStepOpen =>
      'İkisinde de Zap\'i açın. Diğer cihaz Yakında altında görünür.';

  @override
  String get uiHotspotHelpNoData =>
      'Bu şekilde gönderilen dosyalar mobil veri kullanmaz.';

  @override
  String get uiHotspotHelpDone => 'Anladım';

  @override
  String uiPickerNoMatches(String p0) {
    return '\"$p0\" ile eşleşen kimse yok';
  }

  @override
  String get uiFileCountOne => '1 dosya';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 dosya';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '$p0 için 1 dosya kuyruğa alındı.';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return '$p0 konumundan 1 dosya eklendi.';
  }

  @override
  String get uiDuplicatesSkippedOne => '1 yinelenen dosya atlandı';

  @override
  String get uiMissingPathOne =>
      '1 dosyanın yolu eksik. Göndermeden önce kaldırın veya değiştirin.';

  @override
  String get uiPickerNoOneYet => 'Henüz gönderilecek kimse yok';

  @override
  String get uiSelectionDirectPicks => 'Seçilen dosyalar';

  @override
  String get uiSelectionRootFolder => 'Üst klasör';

  @override
  String get uiCancelAll => 'Tümünü iptal et';

  @override
  String get uiCancelAllTitle => 'Tüm aktarımlar iptal edilsin mi?';

  @override
  String uiCancelAllBody(String p0) {
    return 'Süren $p0 aktarım durdurulacak.';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 / $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'Arkadaşlar internet üzerinden gönderim başına en fazla $p0 alabilir. Kendi cihazlarınız daha fazlasını alabilir.';
  }

  @override
  String get uiDropToAddFiles => 'Dosya eklemek için bırakın';

  @override
  String get uiBrowseOrDropFiles =>
      'Dosyaları buraya bırakın veya fotoğraf, video, belge ya da arşiv seçin';

  @override
  String get uiUndo => 'Geri al';

  @override
  String get uiSelectionClearedOne => 'Seçiminizden 1 dosya kaldırıldı';

  @override
  String uiSelectionClearedMany(String p0) {
    return 'Seçiminizden $p0 dosya kaldırıldı';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0 sn';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0 dk';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0 sa';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0, $p1 yeni';
  }

  @override
  String get uiSignOut => 'Oturumu kapat';

  @override
  String get uiHandleRules =>
      'Kullanıcı adları yalnızca harf, rakam ve alt çizgi içerebilir (3-20 karakter)';

  @override
  String get uiHandleAvailable => 'Kullanılabilir';

  @override
  String get uiHandleTaken => 'Bu kullanıcı adı alınmış';

  @override
  String get uiHandleCheckFailed =>
      'Uygunluk kontrol edilemedi. Tekrar deneyin.';

  @override
  String get uiRestartApp => 'Uygulamayı yeniden başlat';

  @override
  String get uiZapUser => 'Zap kullanıcısı';

  @override
  String get uiSetupFilesReady => 'Dosya seçici kullanıma hazır.';

  @override
  String get uiSetupNoSetupNeeded => 'Kurulum gerekmez';

  @override
  String get uiSetupCameraWeb =>
      'Tarama yaptığınızda tarayıcınız kamera izni ister.';

  @override
  String get uiSetupCameraReady => 'Şimdiden resmi görünüyor!';

  @override
  String get uiSetupNearbyTitle => 'Yakın paylaşım';

  @override
  String get uiSetupNearbyReady => 'Zap çevrenizdeki telefonları bulabilir.';

  @override
  String get uiSetupNotificationsReady => 'Aktarım uyarıları açıldı!';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '~ $p0 sn';
  }

  @override
  String get uiChecklistAllActive => 'Her şey etkin!';

  @override
  String get uiChecklistHalfway => 'Yarıdan fazlası tamam!';

  @override
  String get uiChecklistGreatStart => 'Harika başlangıç! Devam edin.';

  @override
  String get uiChecklistAlreadyDone => 'Zaten tamam';

  @override
  String get uiSaveFolderIos =>
      'Uygulama belgeler klasörüne kaydediliyor (iOS tarafından yönetilir)';

  @override
  String get uiSaveFolderAndroid =>
      'Downloads/Zap klasörüne kaydediliyor (Android tarafından yönetilir)';

  @override
  String get uiChooseDefaultReceiveFolder => 'Varsayılan alma klasörünü seçin';

  @override
  String get uiSaveFolderWeb => 'İndirmeleri tarayıcınız kaydeder.';

  @override
  String get uiAnalyticsTitle => 'Ürünü geliştirmemize yardım edin';

  @override
  String get uiAnalyticsSubtitle =>
      'Anonim bağlantı ve performans verilerini paylaş';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'Güncelleme tercihi kaydedilemedi. Tekrar deneyin.';

  @override
  String get uiDiscoveryOn => 'Artık kullanıcı adınızla bulunabilirsiniz';

  @override
  String get uiDiscoveryOff => 'Kullanıcı adıyla bulunma kapatıldı';

  @override
  String get uiVisibilityUpdated => 'Görünürlük güncellendi';

  @override
  String get uiFriendRequestsOn => 'Arkadaşlık istekleri açıldı';

  @override
  String get uiFriendRequestsOff => 'Arkadaşlık istekleri kapatıldı';

  @override
  String get uiPresenceOnline => 'Arkadaşlarınız sizi çevrimiçi görür';

  @override
  String get uiPresenceOffline => 'Artık çevrimdışı görünüyorsunuz';

  @override
  String get uiTurnOnNotifications => 'Bildirimleri aç';

  @override
  String get uiOpenSystemSettings => 'Sistem ayarlarını aç';

  @override
  String get uiNoDevicesFound => 'Cihaz bulunamadı';

  @override
  String get uiFriendRequestSent => 'İstek gönderildi';

  @override
  String get uiFriendRequestReceived => 'İstek alındı';

  @override
  String get uiNoPendingRequests => 'Bekleyen istek yok';

  @override
  String get uiNoPendingRequestsBody => 'Yeni istekler burada görünür.';

  @override
  String get uiAddFirstFriend => 'İlk arkadaşınızı ekleyin';

  @override
  String get uiAddFirstFriendBody =>
      'Güvendiğiniz kişilerle internet üzerinden dosya paylaşın.';

  @override
  String uiIncomingRequestFrom(String p0) {
    return 'Gelen istek • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => 'Kayıtlı cihaz kaldırılsın mı?';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return '“$p0” cihaz listenizden kaldırılsın mı? Zap\'i o cihazda açarsanız yeniden görünür.\n\nSon etkinlik: $p1';
  }

  @override
  String get uiSavedDeviceRemoved => 'Kayıtlı cihaz kaldırıldı';

  @override
  String get uiRemoveDeviceFailed => 'Cihaz kaldırılamadı. Tekrar deneyin.';

  @override
  String uiSentToPeer(String p0) {
    return '$p0 kişisine gönderildi';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return '$p0 kişisinden alındı';
  }

  @override
  String get uiDismissPreview => 'Önizlemeyi kapat';

  @override
  String get uiCategoryMusicAudio => 'Müzik ve Ses';

  @override
  String get uiCategoryDocuments => 'Belgeler';

  @override
  String get uiCategoryArchives => 'Arşivler';

  @override
  String get uiTransferWasCancelled => 'Aktarım iptal edildi.';

  @override
  String get uiTransferFailedToComplete => 'Aktarım tamamlanamadı.';

  @override
  String get uiInvalidQrCode => 'Geçersiz QR kodu';

  @override
  String get uiFileSendFailed => 'Dosya gönderilemedi';

  @override
  String get uiNoNotificationsYet => 'Henüz bildirim yok';

  @override
  String get uiNoNotificationsBody =>
      'Aktarım güncellemeleri ve arkadaşlık istekleri burada görünür.';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0 açık';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0 kapalı';
  }

  @override
  String get uiGreetingAnonymous => 'Merhaba';

  @override
  String uiGreetingNamed(String p0) {
    return 'Merhaba, $p0';
  }

  @override
  String get uiKeychainError =>
      'Zap güvenli Anahtar Zinciri\'ne erişemedi. En yeni Mac sürümünü yükleyin ve sorulursa macOS Anahtar Zinciri erişimine izin verin.';

  @override
  String get uiDesktopUpdateTitle => 'Uygulama güncellemeleri';

  @override
  String get uiDesktopUpdatePreference => 'Güncelleme tercihi';

  @override
  String get uiDesktopUpdateManual => 'Yalnızca elle denetim';

  @override
  String get uiDesktopUpdateNotify => 'Başlangıçta bildir';

  @override
  String get uiDesktopUpdateAutomatic => 'Başlangıçta otomatik yükle';

  @override
  String get uiDesktopUpdateCheck => 'Güncellemeleri denetle';

  @override
  String get uiDesktopUpdateInstall => 'Yükle ve yeniden başlat';

  @override
  String get uiDesktopUpdateCancel => 'Bekleyen güncellemeyi iptal et';

  @override
  String get uiDesktopUpdateDescription =>
      'Zap çalışırken denetim her 6 saatte bir tekrarlanır. Güncellemeler etkin aktarımların bitmesini bekler.';

  @override
  String get uiDesktopUpdateManualDescription =>
      'Zap yalnızca Güncellemeleri denetle\'yi seçtiğinizde denetler. Yükleme etkin aktarımların bitmesini bekler.';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'Bu sürümde güncellemeler kullanılamıyor. Resmi bir sürüm yükleyin.';

  @override
  String get uiDesktopUpdateAvailableTitle => 'Zap güncellemesi var';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 hazır. Yüklemek için Ayarlar → Uygulama güncellemeleri\'ni açın.';
  }

  @override
  String get uiDesktopUpdateIdle => 'Hazır olduğunuzda denetleyin.';

  @override
  String get uiDesktopUpdateChecking => 'Güncellemeler denetleniyor…';

  @override
  String get uiDesktopUpdateCurrent => 'En son sürüme sahipsiniz.';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return '$p0 sürümü kullanılabilir.';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'Güncelleme indiriliyor… %$p0';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'Güncelleme indirildi. Yeniden başlatmadan önce aktarımların bitmesi bekleniyor.';

  @override
  String get uiDesktopUpdateInstalling =>
      'Güncelleme yükleniyor. Zap yeniden açılacak…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'Zap\'i yazılabilir bir Uygulamalar klasörüne taşıyın ve güncellemeyi tekrar deneyin.';

  @override
  String get uiDesktopUpdateFailed =>
      'Güncelleme tamamlanamadı. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get uiChecklistGetStarted => 'Hadi kurulumu yapalım!';

  @override
  String get uiThemeMatchDevice => 'Cihazla aynı';

  @override
  String get uiThemeMatchDeviceHint => 'Cihazınıza göre açık veya koyu';

  @override
  String get uiLanguageMatchDevice => 'Cihaz dili';

  @override
  String get uiRiskyFilesWarning =>
      'Bazı dosyalar cihazınızda kod çalıştırabilir (örneğin .apk veya .exe). Yalnızca göndericiye güveniyorsanız kabul edin.';

  @override
  String uiTransferFromSender(String p0) {
    return 'Gönderen: $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return 'Her zaman $p0 kişisinden kabul et';
  }

  @override
  String get uiSomeone => 'Biri';

  @override
  String get uiThisFriend => 'bu arkadaş';

  @override
  String get uiDeclineFailed => 'İstek reddedilemedi';

  @override
  String get uiShareUsageDataTitle => 'Kullanım verileri paylaşılsın mı?';

  @override
  String get uiShareUsageDataBody =>
      'Anonim çökme raporları ve kullanım istatistikleri hataları düzeltmemize yardımcı olur. Dosyalarınız asla dahil edilmez. Bunu istediğiniz zaman Ayarlar’dan değiştirebilirsiniz.';

  @override
  String get uiNotNow => 'Şimdi değil';

  @override
  String get uiAllow => 'İzin ver';

  @override
  String get uiOpenWithDefaultApp => 'Varsayılan uygulamayla aç';

  @override
  String get uiSendWithAnotherApp => 'Başka bir uygulamayla gönder';

  @override
  String get uiSendRequest => 'İstek gönder';

  @override
  String get uiResendMessageCopied =>
      'Mesaj kopyalandı. Göndericiye yapıştırın.';

  @override
  String get uiCopyResendRequest => 'Yeniden gönderme isteğini kopyala';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0, \"$p1\" bana tam ulaşmadı. Tekrar gönderebilir misin? Zap kaldığı yerden devam eder.';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '\"$p0\" bana tam ulaşmadı. Tekrar gönderebilir misin? Zap kaldığı yerden devam eder.';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return '$p0 kişisinden tekrar göndermesini isteyin.';
  }

  @override
  String get uiConnectionDroppedBeforeFinish =>
      'Bu dosya tamamlanmadan bağlantı koptu.';

  @override
  String get uiStalled => 'Takıldı';

  @override
  String get uiCalculating => 'Hesaplanıyor…';

  @override
  String get uiBulkRemovedOne => 'Geçmişten 1 öğe kaldırıldı';

  @override
  String uiBulkRemovedOther(String p0) {
    return 'Geçmişten $p0 öğe kaldırıldı';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return '$p0 kaldırıldı, $p1 başarısız oldu';
  }

  @override
  String get uiBulkSkippedOne => '1 atlandı: dosya artık bu cihazda yok';

  @override
  String uiBulkSkippedOther(String p0) {
    return '$p0 atlandı: dosyalar artık bu cihazda yok';
  }

  @override
  String get uiSearchHistory => 'Geçmişte ara';

  @override
  String get uiSharedStat => 'Paylaşılan';

  @override
  String get uiFileKindImage => 'Görsel';

  @override
  String get uiFileKindVideo => 'Video';

  @override
  String get uiFileKindDocument => 'Belge';

  @override
  String get uiFileKindArchive => 'Arşiv';

  @override
  String get uiFileKindFile => 'Dosya';

  @override
  String get uiSelect => 'Seç';

  @override
  String get uiReview => 'İncele';

  @override
  String get uiWaitingForYourDecision => 'Kararınız bekleniyor';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'Yerel bağlantı kullanılamıyor. Aynı Wi-Fi ağındaki yakın bir cihazı seçin veya İnternet’i kullanın.';

  @override
  String get uiCouldNotSignOut => 'Oturum kapatılamadı. Tekrar deneyin.';

  @override
  String get uiAddFriendCodeOnlyId =>
      'Bu kodda yalnızca bir kimlik var. Kişiden @kullanıcı adını paylaşmasını isteyin, ardından burada arayın.';

  @override
  String get uiAddFriendScanMismatch =>
      'Bu kişi taranan kodla eşleşmiyor. Hiçbir istek gönderilmedi.';

  @override
  String uiAddPersonTitle(String p0) {
    return '$p0 eklensin mi?';
  }

  @override
  String get uiAddPersonBody =>
      'Zap ona bir arkadaşlık isteği gönderecek. Doğru kişi olduğundan emin olun.';

  @override
  String get uiFriendCodeScanHint =>
      'Bu bir arkadaş kodu. Arkadaş eklemek için Kişi bul’u kullanın.';

  @override
  String get uiTorchOff => 'Feneri kapat';

  @override
  String get uiTorchOn => 'Feneri aç';

  @override
  String get uiShareConnectionLink => 'Bağlantı linkini paylaş';

  @override
  String get uiQrConnectLabel => 'Bu cihaza bağlanmak için QR kodu';

  @override
  String uiInternetLimitBanner(String p0) {
    return '$p0 üzerinde: Wi-Fi veya yakındaki cihazla gönderin, aksi halde internet üzerinden başarısız olur.';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return '$p0 içinde yeterli alan yok: başka bir klasör seçin.';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return '$p0 içine kaydedilemiyor: başka bir klasör seçin.';
  }

  @override
  String get uiYou => 'Siz';

  @override
  String get uiAdd => 'Ekle';

  @override
  String get uiYourEmail => 'e-posta adresiniz';

  @override
  String get uiAboutLegalese => '© 2026 Zap Yazarları';

  @override
  String get uiDeleteConfirmPhrase => 'KALDIR';

  @override
  String uiTypePhrase(String p0) {
    return '$p0 yazın';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'Bu işlem hesabınızı, profilinizi ve aktarım meta verilerinizi kalıcı olarak siler. Son işlemin kilidini açmak için $p0 yazın.';
  }
}
