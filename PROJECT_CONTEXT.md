# Zikirmatik — Proje Bağlamı

## Projenin Amacı

Tamamen çevrimdışı çalışan, kullanıcının zikir sayaçlarını cihazında güvenle saklayan bir Flutter mobil uygulaması geliştirmek.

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

## Doğrulama Durumu

- `flutter analyze`: başarılı, sorun bulunmadı.
- `flutter test`: 2/2 test başarılı.
- Test kapsamı: ilk açılış seed verisi, varsayılan ayarlar, sayaç kalıcılığı ve premium kalıcılığı.

## Bilinen Sınırlar ve Sonraki İşler

- Başlangıç kütüphanesi örnek bir çekirdektir; içerik doğrulaması ve tam kütüphane ayrı içerik çalışması gerektirir.
- Premium satın alma doğrulaması henüz yoktur; bu adım yalnızca premium durumunun yerel kalıcılığını sağlar.
- Ayrıntılı ürün arayüzü sonraki promptlarla geliştirilecektir.
