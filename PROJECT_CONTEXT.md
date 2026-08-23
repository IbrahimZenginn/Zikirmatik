# Zikirmatik — Proje Bağlamı

## Projenin Amacı

Tamamen çevrimdışı çalışan, kullanıcının zikir sayaçlarını cihazında güvenle saklayan bir Flutter mobil uygulaması geliştirmek.

## Değişmez Ürün ve Yazılım İlkeleri

Bu ilkeler projenin bütün ekranlarında ve geliştirme adımlarında bağlayıcıdır:

- Arayüz modern, sade ve görsel olarak tutarlı olmalıdır.
- Tüm ekranlar farklı telefon boyutlarına ve yönlerine responsive uyum sağlamalıdır.
- Açık ve koyu tema eksiksiz desteklenmelidir.
- Kullanıcının yaptığı her işlem; görsel durum değişimi, mesaj veya uygun başka bir yöntemle geri bildirim vermelidir.
- Her veri akışında yüklenme, boş içerik, başarı ve hata durumları bilinçli şekilde tasarlanmalıdır.
- Kod; sorumlulukları ayrılmış, modüler, ölçeklenebilir, test edilebilir ve okunabilir olmalıdır.
- Açılış süresi, akıcılık, veritabanı erişimi ve gereksiz yeniden çizimler açısından performans gözetilmelidir.
- Ekran okuyucu etiketleri, yeterli dokunma alanları, metin ölçekleme ve renk kontrastı dahil erişilebilirlik öncelikli olmalıdır.
- Temel işlemler mümkün olan en az adımda tamamlanmalı; gereksiz ekran, onay ve kullanıcı girdilerinden kaçınılmalıdır.

### Her Geliştirme Sonrası Kontrol

- Responsive görünüm ve metin ölçekleme
- Açık/koyu tema uyumu ve kontrast
- Yüklenme, boş durum, hata ve işlem geri bildirimi
- Klavye, ekran okuyucu ve dokunma hedefleri
- Performans, hata yönetimi ve test edilebilirlik

## Teknoloji ve Mimari Kararları

- Flutter; Android ve iOS için tek kod tabanı.
- SQLite (`sqflite`); tüm temel veriler cihazda tutulur, internet zorunluluğu yoktur.
- Katmanlar: kullanıcı arayüzü, repository, veritabanı ve modeller.
- Veritabanı sürümü: `2`.
- Sayaç her artırmada doğrudan SQLite'a yazılır; uygulama yeniden açıldığında kaldığı yerden devam eder.
- Premium, tema ve gece modu `settings` tablosundaki tek kalıcı ayar kaydında saklanır.

## Veri Modeli

- `categories`: `id`, `name`
- `dhikrs`: `id`, `name`, `target_count`, `current_count`, `category_id`, `arabic_text`, `transliteration`, `meaning`
- `settings`: `id=1`, `is_premium=false`, `theme_id=0`, `night_mode=false`
- `count_events`: her sayaç dokunuşu için `dhikr_id`, `amount`, `occurred_at`

## Tamamlanan Çalışmalar

### Adım 1 — Proje Kurulumu, Çevrimdışı Mimari ve Premium Durumu

- Flutter Android/iOS proje iskeleti oluşturuldu.
- SQLite şeması, foreign key desteği ve varsayılan ayarlar eklendi.
- Veritabanı boş olduğunda otomatik çalışan başlangıç veri yüklemesi eklendi.
- Günlük zikirler, dualar, kısa sureler ve Esma-ül Hüsna kategorilerinden örnek içerikler eklendi.
- Sayaç, sıfırlama, premium ve görünüm ayarları için repository işlemleri oluşturuldu.
- Kalıcılığı göstermek üzere veritabanına bağlı başlangıç liste ekranı eklendi.
- 11 Ağustos 2026'da güncellenen gereksinimlere göre yeniden denetlendi.
- Başlangıç veri kontrolü kategori ve zikir tabloları için ayrı ayrı güvenli hale getirildi.
- Sayaç ve premium durumunun gerçek SQLite dosyası kapatılıp yeniden açıldığında korunduğu otomatik testle doğrulandı.
- Tekrar açılışlarda hazır kütüphanenin çoğaltılmadığı doğrulandı.

### Sayaç Ana Ekranı, Kullanıcı Zikirleri ve Geçmiş

- Ana ekran yalnızca aktif zikre odaklanan büyük, responsive ve erişilebilir sayaç olarak yeniden tasarlandı.
- Aktif zikir seçimi kalıcı ayarlara eklendi; uygulama yeniden açıldığında seçim korunur.
- Hazır zikir listesi ana ekrandan ayrılarak `Zikirler` sekmesine taşındı.
- Kullanıcı; isim, hedef, kategori ve isteğe bağlı Arapça metin, okunuş ve meal ile kendi zikrini ekleyebilir.
- Eklenen zikir otomatik olarak aktif sayaca taşınır ve işlem geri bildirimi gösterilir.
- Her sayaç dokunuşu zaman damgalı, atomik bir hareket olarak SQLite'a kaydedilir.
- `Geçmiş` ekranı günlük, haftalık ve aylık dönemler ile zikir bazında filtreleme sunar.
- Zikirler ekranındaki ilerleme toplam sayaç yerine bugünün zaman damgalı kayıtlarından hesaplanır; yeni takvim gününde otomatik olarak sıfırdan başlar, eski kayıtlar silinmez.
- Ana ekrandaki büyük sayaç da toplam sayaç yerine bugünün zaman damgalı kayıtlarını gösterir; gün değişiminde ve uygulama yeniden öne geldiğinde yeni gün için sıfırlanır, geçmiş kayıtlar korunur.
- Ana sayaçtan başka bir sekmeye geçildiğinde zikir ve geçmiş verileri yeniden yüklenerek güncel değerler gösterilir.
- Geçmiş ilerleme baremleri dönem hedefine göre hesaplanır: günlük `hedef`, haftalık `hedef × 7`, aylık `hedef × ilgili ayın gün sayısı`.
- Aylık hedef hesabı 28, 29, 30 ve 31 günlük ayları takvimden otomatik belirler.
- Geçmiş ekranına yıllık dönem eklendi; yıllık kayıtlar takvim yılına göre filtrelenir ve hedef 365/366 gün üzerinden hesaplanır.
- Ana sayaç başlığına açık/koyu tema düğmesi eklendi; seçim veritabanı işlemini beklemeden anında uygulanır, SQLite'ta kalıcı saklanır ve kayıt hatasında önceki temaya güvenle geri dönülür.
- Yüklenme, boş içerik ve hata durumları ortak ve erişilebilir bileşenlerle ele alınır.
- Veritabanı v1→v2 migrasyonu mevcut sayaç ve ayar verilerini korur.

## Doğrulama Durumu

- `flutter analyze`: başarılı, sorun bulunmadı.
- `flutter test`: 8/8 test başarılı.
- Test kapsamı: ilk açılış seed verisi, varsayılan/görünüm ayarları, gerçek kapat-aç kalıcılığı, seed tekrar güvenliği, kullanıcı zikri ve aktif seçim, dönem filtreleri, hızlı dokunuşların atomik kaydı ve takvim tabanlı dönem hedefleri.
- DNP NX9 (Android 16) gerçek cihaz kurulumu ve v1→v2 açılışı başarılı.

## Bilinen Sınırlar ve Sonraki İşler

- Başlangıç kütüphanesi örnek bir çekirdektir; içerik doğrulaması ve tam kütüphane ayrı içerik çalışması gerektirir.
- Premium satın alma doğrulaması henüz yoktur; bu adım yalnızca premium durumunun yerel kalıcılığını sağlar.
- Ayrıntılı ürün arayüzü sonraki promptlarla geliştirilecektir.
- v2 migrasyonundan önce birikmiş toplam sayaç değeri korunur; geçmiş hareket kaydı tutulmadığı için eski sayımlar dönemsel geçmişe geriye dönük dağıtılamaz.
- Android derlemesi başarılıdır; `sqflite_android` için önerilen NDK 27 sürüm uyumu daha sonra temizlenmelidir.

### Adım 2 — Reklam Yöneticisi ve Abonelik Sistemi

- `AdsManager` merkezi reklam kapısı olarak eklendi; her reklam işleminden önce SQLite içindeki güncel `is_premium` değerini kontrol eder.
- Premium kullanıcıda reklam gateway/SDK fonksiyonları hiç çağrılmaz.
- Premium olmayan kullanıcıda reklam SDK çağrısından önce kısa zaman aşımlı gerçek DNS erişim kontrolü yapılır.
- İnternet yokluğu, DNS hatası, SDK başlatma/yükleme/gösterme hataları ve reklam zaman aşımı uygulama akışına hata olarak taşınmaz.
- Tam ekran reklam akışı kullanıcı deneyimi kararıyla tamamen kaldırıldı; sekme geçişi veya sayaç işlemi reklam tetiklemez.
- Premium olmayan ve interneti bulunan kullanıcıda alt menünün üzerinde adaptif banner reklam gösterilir.
- Banner cihazın güncel yönüne ve ekran genişliğine uyum sağlar; yüklenemezse sıfır alan kaplar ve uygulama düzeninde boşluk bırakmaz.
- Premium etkinleştiğinde banner uygulama akışından anında kaldırılır.
- Android/iOS geliştirme yapılandırmasına yalnızca Google'ın resmi test reklam kimlikleri eklendi.
- `PurchaseService`, resmi `in_app_purchase` mağaza akışını ve `purchaseStream` güncellemelerini merkezi olarak yönetir.
- Premium ürün kimliği: `zikirmatik_premium_monthly`.
- Satın alma veya geri yükleme başarılı olduğunda `settings.is_premium=true` kalıcı olarak yazılır; AdsManager bunu bir sonraki çağrıda anında uygular.
- Bekleyen, iptal edilen, başarısız ve mağazaya ulaşılamayan satın alma durumları kullanıcıya donmadan ve anlaşılır geri bildirimle gösterilir.
- Responsive ve erişilebilir `Premium` sekmesi; özellikler, mağaza fiyatı, satın alma ve geri yükleme işlemlerini içerir.

#### Adım 2 Üretim Ön Koşulları

- AdMob hesabı açıldıktan sonra Android/iOS test kimlikleri gerçek uygulama ve reklam birimi kimlikleriyle değiştirilmelidir.
- Google Play Console ve App Store Connect'te `zikirmatik_premium_monthly` abonelik ürünü oluşturulup fiyatlandırılmalıdır.
- Yayın sürümünde satın alma makbuzu ve abonelik geçerlilik/yenileme durumu güvenilir bir sunucuda doğrulanmalıdır. Yerel `is_premium` kaydı çevrimdışı son bilinen durumu saklar; tek başına güvenli satın alma kanıtı değildir.
- Gizlilik/izin ve reklam rızası (UMP/GDPR) akışı hedef ülkeler netleştiğinde yayından önce eklenmelidir.

#### Adım 2 Doğrulama

- `flutter analyze`: başarılı, sorun bulunmadı.
- `flutter test`: 12/12 test başarılı.
- Reklam testleri: premium banner engeli, çevrimdışı banner engeli, SDK hata yutma ve satın alma sonrası bannerı anında durdurma.
- DNP NX9 (Android 16) gerçek cihaz güncellemesi başarılı; uygulama kurulum sonrası çalışan süreç olarak doğrulandı.
- Adaptif Google test bannerı DNP NX9 üzerinde alt navigasyonun üstünde görsel olarak doğrulandı.
- Android minimum SDK, Google Mobile Ads gereksinimi nedeniyle API 23 olarak sabitlendi.
- Reklam, IAP, SQLite ve WebView eklentilerinin ortak gereksinimi doğrultusunda Android NDK `27.0.12077973` olarak sabitlendi.

### Android Kilit Ekranı Sayacı

- Ana sayaç başlığına Android için kilit ekranı sayacını açıp kapatan erişilebilir bir bildirim düğmesi eklendi.
- Kullanıcı sayacı etkinleştirdiğinde yalnızca aktif zikir bilgilerini gösteren ayrı bir kilit üstü sayım ekranı açılır; ekranın geniş dokunma alanı her dokunuşta sayacı bir artırır.
- Kilit üstü sayım ekranı normal ana sayaçla tutarlı biçimde zikir adı, varsa sağdan sola Arapça metin, bugünkü sayı ve hedefi gösterir; Arapça metni olmayan zikirlerde alan otomatik gizlenir.
- Kilit üstü sayım ekranı Android 8.1 ve sonrasında resmi `setShowWhenLocked` API'sini, Android 6–8.0 arasında uyumlu eski pencere bayrağını kullanır; ekran kilidini kaldırmaz ve kapatıldığında cihazın gerçek kilit ekranına döner.
- Kilit üstü ekran; farklı ekran genişlikleri, yönler, uzun zikir adları, erişilebilirlik etiketleri ve dokunsal geri bildirim gözetilerek responsive tasarlanmıştır.
- Üretici kilit ekranı kısıtları nedeniyle özel ekranı gösteremeyen cihazlarda özellik hata vermeden kalıcı kilit ekranı bildirimini yedek yöntem olarak kullanır.
- Kilit üstü ekran için erişilebilirlik, diğer uygulamaların üzerinde gösterim veya alarm/arama amaçlı tam ekran bildirim izinleri kötüye kullanılmaz; yalnızca Android'in resmi kilit üstü Activity mekanizması kullanılır.
- Etkinleştirildiğinde aktif zikir, bugünkü sayı ve günlük hedef herkese açık, sessiz ve kalıcı bir kilit ekranı bildiriminde gösterilir.
- Bildirimdeki `+1 Zikir` eylemi uygulamayı açmadan aktif zikrin toplam sayısını ve zaman damgalı `count_events` kaydını atomik olarak artırır.
- Uygulamaya geri dönüldüğünde kilit ekranından yapılan sayımlar ana sayaçta yeniden yüklenir.
- Android 13 ve sonrasında bildirim izni çalışma zamanında istenir; izin verilmezse özellik açılmaz ve kullanıcıya geri bildirim gösterilir.
- Ekran kapalıyken ses açma/kapatma tuşlarını sistem genelinde yakalamak standart ve mağaza açısından güvenli bir Android API olmadığı için uygulanmadı; medya veya erişilebilirlik yetkileri amacı dışında kullanılmaz.
- iOS kilit ekranı desteği ayrı bir WidgetKit/App Intents uzantısı gerektirdiğinden bu Android adımının kapsamında değildir.

#### Kilit Ekranı Sayacı Doğrulama

- `flutter analyze --no-pub`: başarılı, sorun bulunmadı.
- `flutter test --no-pub`: 12/12 test başarılı.
- Android debug APK derlemesi: başarılı.
- DNP NX9 (Android 16) üzerine veri korunarak kurulum başarılı; sayaç aktivasyonu, kalıcı durum, bildirim kanalı ve herkese açık devam eden bildirim cihazda doğrulandı.
- Cihazda uygulama bildirimleri sistem genelinde kapalıysa özellik Android bildirim ayarını açar; kullanıcı izin verdikten sonra tekrar etkinleştirebilir.
