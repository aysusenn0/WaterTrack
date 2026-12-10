# WaterTrack

İnternet bağlantısı olmadan çalışan, Flutter ile geliştirilmiş günlük su takip uygulaması.

İstanbul Medeniyet Üniversitesi, Bilgisayar Mühendisliği Bölümü, Mobil Programlama dersi final projesidir.

## Özellikler

- +200, +250 ve +500 ml butonlarıyla hızlı su ekleme
- Özel miktar girişi ve hatalı giriş kontrolü
- Günlük hedef, kalan miktar ve dairesel ilerleme göstergesi
- Bugünün son kaydını silme
- Geçmiş günlerin listesi
- Son 7 günün sütun grafiği ve istatistikleri
- Günlük hedefi değiştirme (1500, 2000, 2500, 3000 ml veya özel değer)

## Kullanılan Teknolojiler

- Flutter 3.41.6 ve Dart 3.11.4
- SQLite (sqflite): yerel veritabanı
- provider: MVVM mimarisi ve ekranların güncellenmesi
- fl_chart: grafik
- intl: tarih ve saat biçimlendirme

## Ekran Görüntüleri

| Ana Sayfa | Geçmiş | İstatistik | Ayarlar |
|---|---|---|---|
| ![](screenshots/home.png) | ![](screenshots/history.png) | ![](screenshots/stats.png) | ![](screenshots/settings.png) |

## Kurulum

```
git clone https://github.com/aysusenn0/WaterTrack.git
cd WaterTrack
flutter pub get
flutter run
```

Uygulama Android emülatöründe veya telefonda çalıştırılmalıdır. sqflite web, macOS ve Windows'ta çalışmaz.

Testleri çalıştırmak için:

```
flutter test
```

## Geliştiriciler

- Aysu [Soyad]
- Aleyna Kılıç

Ders sorumlusu: Dr. Öğr. Üyesi Muhammet Sinan Başarslan

## Not

Projenin geliştirilmesinde ve raporun hazırlanmasında yapay zekâ araçlarından destek alınmıştır.
