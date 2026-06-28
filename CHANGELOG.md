# Changelog

## 1.0.10

- `AppMetadata.buildNumber`, `pubspec.yaml` ile eşleştirilerek `10` yapıldı; sürüm tutarlılığı testi artık geçer.

- İlaç ekleme bottom sheet'i Material yüzeye taşındı; ListTile ink assertion hatası giderildi.
- 320 px ekran ve %200 metin ölçeğinde bölüm başlığı taşmaları düzeltildi.
- Ana ekrandaki uyum halkası yüksek metin ölçeğinde taşmayacak hale getirildi.
- Analiz sekmesi widget testi gerçek büyük harfli başlıkla eşitlendi.
- Sürüm `1.0.10+10` olarak eşitlendi.

## 1.0.9

- Widget testleri platform eklentilerinden ayrıştırıldı.
- `SharedPreferencesAsync` için test edilebilir preference adaptörü eklendi.
- Bellek içi preference fake'i ile telefon, tablet ve ilaç ekleme testleri kararlı hale getirildi.
- Test çıktısındaki yüzlerce logger satırı susturuldu; bellek tamponu doğrulaması korundu.
- Sürüm `1.0.9+9` olarak eşitlendi.

## 1.0.8

- `Medication` kurucusunda nullable `startDate` parametresinin alanı gölgelemesi giderildi.
- Bitiş tarihi doğrulaması kesin olarak `this.startDate` alanı üzerinden çalışacak şekilde düzeltildi.
- Tüm Dart kaynaklarının dosya sonları normalize edilerek `eol_at_end_of_file` bulguları temizlendi.
- Sürüm `1.0.8+8` olarak eşitlendi.

## 1.0.7

- `flutter analyze` tarafından bildirilen 37 kalite sorunu temizlendi.
- Repository ve bildirim servisindeki arayüz uygulamalarına `@override` eklendi.
- Controller kurucusu lint uyumlu factory/private constructor yapısına geçirildi.
- Nullable callback dönüşleri açıkça tamamlandı.
- Gereksiz importlar, eksik dosya sonları ve küçük stil sorunları düzeltildi.
- GitHub yayınlama aracı bilgi seviyesindeki lintleri engelleyici olmaktan çıkarırken uyarı ve hatalarda durmaya devam eder.
- Sürüm `1.0.7+7` olarak eşitlendi.

## 1.0.6

- `file_picker 11.0.2` ile uyum için kaldırılan `FilePicker.platform` API kullanımı yeni statik `FilePicker.saveFile()` ve `FilePicker.pickFiles()` çağrılarına taşındı.
- Android derlemesini durduran `Member not found: 'platform'` hatası giderildi.
- Sürüm ve build numarası `1.0.6+6` olarak eşitlendi.

## 1.0.5

- Ayarlardaki veri aktarımı panoya kopyalama yerine gerçek JSON/CSV dosya dışa aktarımına çevrildi.
- Dozunda JSON yedekleri için şema ve ilişki doğrulamalı içe aktarma eklendi.
- Uygulama ve geliştirici kartındaki iOS entegrasyonu satırı kaldırıldı; sürüm ve açıklama ilk satıra sabitlendi.
- Ana ekran uyum yüzdesi `0%` biçimine düzeltildi ve ilerleme halkası görsel olarak yenilendi.
- İlaç ekleme ekranındaki ChoiceChip, InputChip ve ActionChip renkleri açık/koyu temada okunaklı hale getirildi.
- Sürüm `1.0.5+5` olarak güncellendi; içe aktarma ve görünürlük testleri eklendi.

## 1.0.4

- Sürüm ve build numarası proje genelinde `1.0.4+4` olarak eşitlendi.
- Ana ekran bileşenleri sorumluluklarına göre üç küçük part dosyasına ayrıldı.
- Mobil, tablet, yüksek metin ölçeği ve ilaç ekleme akışları için widget testleri eklendi.
- JSON tam yedek ve CSV doz geçmişi dışa aktarma seçenekleri eklendi.
- CI test adımı coverage raporu üretecek ve artifact olarak saklayacak şekilde güncellendi.
- README yol haritası ölçülebilir sürüm hedefleriyle yenilendi.

## 1.0.2

- Rebuilt the app/developer section with Mert Demir contact and GitHub details
- Added copy actions for developer contact information
- Corrected the displayed app version and developer identity
- Migrated the iOS runner to the modern UIScene lifecycle
- Moved iOS plugin registration to FlutterImplicitEngineDelegate
- Enabled Face ID, local notification foreground handling, and Time Sensitive Notifications configuration
- Added iOS setup and signing documentation

## 1.0.1

- Fixed mobile pages being rendered underneath the bottom navigation bar
- Fixed settings actions being hidden behind navigation
- Fixed narrow insight cards not stretching to the available width
- Fixed unreadable medication filter labels in light mode
- Changed medication filters to wrap cleanly on narrow phones
- Removed the duplicate add-medication floating button from the empty state
- Centralized responsive scroll bottom padding

## 1.0.0

- Prepared a clean GitHub portfolio edition
- Removed cloud, health-platform, and wearable setup requirements
- Kept offline medication planning, notifications, biometric lock, calendar, and insights
- Kept encrypted SQLCipher storage and secure key management
- Added Turkish and English interfaces
- Added responsive and accessibility-focused layouts
- Added unit/widget tests and a simple GitHub Actions workflow
- Added MIT license and concise project documentation
### GitHub yayınlama aracı düzeltmesi

- Windows PowerShell üzerinde GitHub CLI stderr çıktısının hatalı biçimde `[HATA] github.com` olarak yakalanması giderildi.
- Eksik veya geçersiz GitHub oturumunda tarayıcı tabanlı giriş akışı güvenli biçimde başlatılıyor.
- Depo, remote, push ve release kontrolleri güvenli çıkış kodu işleme altyapısına taşındı.

