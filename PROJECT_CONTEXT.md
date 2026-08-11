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
- Veritabanı sürümü: `1`.
- Sayaç her artırmada doğrudan SQLite'a yazılır; uygulama yeniden açıldığında kaldığı yerden devam eder.
- Premium, tema ve gece modu `settings` tablosundaki tek kalıcı ayar kaydında saklanır.

## Veri Modeli

- `categories`: `id`, `name`
- `dhikrs`: `id`, `name`, `target_count`, `current_count`, `category_id`, `arabic_text`, `transliteration`, `meaning`
- `settings`: `id=1`, `is_premium=false`, `theme_id=0`, `night_mode=false`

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

## Doğrulama Durumu

- `flutter analyze`: başarılı, sorun bulunmadı.
- `flutter test`: 4/4 test başarılı.
- Test kapsamı: ilk açılış seed verisi, varsayılan ayarlar, görünüm ayarları, gerçek kapat-aç sayaç/premium kalıcılığı ve seed tekrar güvenliği.

## Bilinen Sınırlar ve Sonraki İşler

- Başlangıç kütüphanesi örnek bir çekirdektir; içerik doğrulaması ve tam kütüphane ayrı içerik çalışması gerektirir.
- Premium satın alma doğrulaması henüz yoktur; bu adım yalnızca premium durumunun yerel kalıcılığını sağlar.
- Ayrıntılı ürün arayüzü sonraki promptlarla geliştirilecektir.
