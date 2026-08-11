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
- Ana sayaçtan başka bir sekmeye geçildiğinde zikir ve geçmiş verileri yeniden yüklenerek güncel değerler gösterilir.
- Geçmiş ilerleme baremleri dönem hedefine göre hesaplanır: günlük `hedef`, haftalık `hedef × 7`, aylık `hedef × ilgili ayın gün sayısı`.
- Aylık hedef hesabı 28, 29, 30 ve 31 günlük ayları takvimden otomatik belirler.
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
