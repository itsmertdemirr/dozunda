<div align="center">

# 💊 Dozunda

### İlaç planlarını güvenli, sade ve zamanında yönetmek için geliştirilmiş offline-first mobil uygulama

<p>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.44+-02569B?style=for-the-badge&logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.12+-0175C2?style=for-the-badge&logo=dart&logoColor=white">
  <img alt="Version" src="https://img.shields.io/badge/Sürüm-1.0.10%2B10-D94B73?style=for-the-badge">
  <img alt="Android" src="https://img.shields.io/badge/Android-Destekleniyor-3DDC84?style=for-the-badge&logo=android&logoColor=white">
  <img alt="iOS" src="https://img.shields.io/badge/iOS-14+-000000?style=for-the-badge&logo=apple&logoColor=white">
</p>

<p>
  <img alt="Offline First" src="https://img.shields.io/badge/Offline--First-Evet-2E7D5B?style=flat-square">
  <img alt="Encrypted Storage" src="https://img.shields.io/badge/Şifreli_Veri-SQLCipher-7A4FB7?style=flat-square">
  <img alt="Languages" src="https://img.shields.io/badge/Dil-Türkçe_%7C_English-D94B73?style=flat-square">
  <img alt="License" src="https://img.shields.io/badge/Lisans-MIT-B86B14?style=flat-square">
</p>

**Dozunda**, ilaç planlama, doz takibi, yerel bildirim, tedavi geçmişi ve uyum analizi özelliklerini tek bir mobil deneyimde birleştirir. Sağlık verileri cihazda tutulur; uygulamanın temel işlevleri için harici sunucu gerekmez.

[Ekranlar](#-uygulama-ekranları) · [Özellikler](#-öne-çıkan-özellikler) · [Mimari](#-mimari) · [Kurulum](#-kurulum) · [Geliştirici](#-geliştirici)

</div>

<p align="center">
  <img src="docs/screenshots/dozunda-showcase.png" alt="Dozunda uygulama ekranları" width="100%">
</p>

---

## 📱 Uygulama ekranları

<table>
<tr>
<td align="center" width="33%">
<a href="docs/screenshots/01-home.png"><img src="docs/screenshots/01-home.png" alt="Bugün ekranı" width="250"></a><br>
<strong>Bugün</strong><br>Günlük plan, ilerleme ve ilaç listesi
</td>
<td align="center" width="33%">
<a href="docs/screenshots/02-add-medication.png"><img src="docs/screenshots/02-add-medication.png" alt="İlaç planı oluşturma ekranı" width="250"></a><br>
<strong>İlaç planı oluşturma</strong><br>Doz, tür, saat ve tekrar seçenekleri
</td>
<td align="center" width="33%">
<a href="docs/screenshots/03-calendar.png"><img src="docs/screenshots/03-calendar.png" alt="Takvim ekranı" width="250"></a><br>
<strong>Takvim</strong><br>Geçmiş ve gelecek dozları gün bazında inceleme
</td>
</tr>
<tr>
<td align="center" width="33%">
<a href="docs/screenshots/04-insights.png"><img src="docs/screenshots/04-insights.png" alt="Analiz ekranı" width="250"></a><br>
<strong>Analiz</strong><br>Seri, haftalık uyum ve sağlık ritmi
</td>
<td align="center" width="33%">
<a href="docs/screenshots/05-settings.png"><img src="docs/screenshots/05-settings.png" alt="Ayarlar ekranı" width="250"></a><br>
<strong>Ayarlar ve güvenlik</strong><br>Bildirim, gizlilik ve yerel veri yönetimi
</td>
<td align="center" width="33%">
<a href="docs/screenshots/06-personalization.png"><img src="docs/screenshots/06-personalization.png" alt="Kişiselleştirme ekranı" width="250"></a><br>
<strong>Kişiselleştirme</strong><br>Renk, tema, yoğunluk ve görünüm tercihleri
</td>
</tr>
</table>

> Görseller gerçek Android cihaz üzerinde çalışan uygulamadan alınmıştır. Görsele tıklayarak tam boyutlu sürümü açabilirsiniz.

---

## ✨ Öne çıkan özellikler

<table>
<tr>
<td width="50%" valign="top">

### ⏰ Akıllı hatırlatmalar

- Bir ilaç için birden fazla doz saati
- Günlük veya seçili günlerde tekrar
- Başlangıç ve bitiş tarihleri
- Kritik ilaç vurgusu
- Saat dilimine duyarlı yerel bildirimler

</td>
<td width="50%" valign="top">

### 🔐 Yerel ve güvenli veri

- SQLCipher ile şifreli yerel veritabanı
- Güvenli anahtar saklama
- Veritabanı bütünlük kontrolü
- Biyometrik uygulama kilidi
- Bulut hesabı zorunluluğu yok

</td>
</tr>
<tr>
<td width="50%" valign="top">

### 📊 Tedavi ve uyum analizi

- Günlük doz ilerlemesi
- Haftalık uyum grafiği
- Tamamlanan ve bekleyen dozlar
- İlaç geçmişi ve kayıt durumu
- Kullanım davranışına dayalı zaman önerisi

</td>
<td width="50%" valign="top">

### 🎨 Kişiselleştirilebilir deneyim

- Açık, koyu ve sistem teması
- Birden fazla renk paleti
- Farklı kart yoğunlukları
- Türkçe ve İngilizce arayüz
- Telefon, tablet ve geniş ekran uyumu

</td>
</tr>
</table>

---

## 🧭 Uygulama akışı

```mermaid
flowchart LR
    A[İlaç planı oluştur] --> B[Doz saatlerini ve günleri seç]
    B --> C[Yerel hatırlatmaları planla]
    C --> D[Dozu tamamlandı veya atlandı olarak kaydet]
    D --> E[Geçmiş ve haftalık uyumu analiz et]
    E --> F{Yeni öneri var mı?}
    F -- Evet --> G[Hatırlatma saatini gözden geçir]
    F -- Hayır --> C
    G --> C
```

---

## 🏗️ Mimari

Proje; veri erişimi, iş mantığı, servisler ve sunum katmanlarını birbirinden ayıran sade bir Flutter mimarisi kullanır.

```mermaid
graph TD
    UI[Presentation\nEkranlar ve bileşenler] --> CTRL[MedicationController\nDurum ve iş akışı]
    CTRL --> REPO[MedicationRepository\nVeri erişim katmanı]
    REPO --> DB[(SQLCipher\nŞifreli yerel veritabanı)]
    CTRL --> NOTIF[NotificationService\nYerel bildirimler]
    CTRL --> PRED[PredictionService\nZaman önerileri]
    UI --> AUTH[AuthService\nBiyometrik kilit]
    DB --> SEC[SecurityService\nGüvenli anahtar yönetimi]
```

### Klasör yapısı

```text
lib/
├── main.dart
└── src/
    ├── core/             # Hata yönetimi ve loglama
    ├── data/             # SQLCipher veritabanı ve repository
    ├── l10n/             # Türkçe / İngilizce metinler
    ├── logic/            # Uygulama durumu ve iş kuralları
    ├── models/           # İlaç, doz, kayıt ve öneri modelleri
    ├── presentation/     # Ekranlar ve sorumluluklarına göre ayrılmış responsive bileşenler
    └── services/         # Bildirim, güvenlik, biyometri ve tahmin servisleri
```

---

## 🧰 Teknoloji yığını

| Alan | Kullanılan teknoloji |
|---|---|
| Uygulama | Flutter & Dart |
| Yerel veritabanı | `sqflite_sqlcipher` |
| Güvenli anahtar | `flutter_secure_storage` |
| Bildirim | `flutter_local_notifications` |
| Saat dilimi | `timezone`, `flutter_timezone` |
| Biyometrik doğrulama | `local_auth` |
| Grafikler | `fl_chart` |
| Yerel ayarlar | `shared_preferences` |
| Dosya içe/dışa aktarma | `file_picker` |
| Test | `flutter_test`, `mocktail` |
| CI | GitHub Actions |

---

## 📱 Platform desteği

| Platform | Durum | Not |
|---|:---:|---|
| Android | ✅ | Yerel bildirim ve biyometrik kilit desteği |
| iOS | ✅ | iOS 14+, Face ID ve Time Sensitive Notifications |
| Telefon | ✅ | Küçük ekranlarda responsive yerleşim |
| Tablet | ✅ | Geniş içerik alanı ve uyarlanabilir navigasyon |

---

## 🚀 Kurulum

### Gereksinimler

- Flutter `3.44.0` veya üzeri
- Dart `3.12.0` veya üzeri
- Android Studio veya Xcode
- Android cihaz/emülatör ya da iPhone/iOS Simulator

### Projeyi çalıştırma

```bash
git clone <repository-url>
cd dozunda
flutter pub get
flutter run
```

### Temiz derleme

```bash
flutter clean
flutter pub get
flutter run
```

---

## 🍎 iOS kurulumu

```bash
flutter clean
flutter pub get
flutter run -d ios
```

Fiziksel iPhone için:

1. `ios/Runner.xcworkspace` dosyasını Xcode ile açın.
2. **Signing & Capabilities** bölümünden Apple Developer Team seçin.
3. Runner hedefinde **Time Sensitive Notifications** yetkisini doğrulayın.
4. Gerekirse bundle identifier değerini kendi geliştirici hesabınıza göre değiştirin.

Release paketi:

```bash
flutter build ipa --release
```

Ayrıntılı kurulum notları: [`docs/IOS_SETUP.md`](docs/IOS_SETUP.md)

---

## 🤖 Android derleme

Debug APK:

```bash
flutter build apk --debug
```

Release App Bundle:

```bash
flutter build appbundle --release
```

Release imzalama için `android/key.properties.example` dosyasını örnek olarak kullanın. Gerçek anahtar ve parola dosyalarını GitHub deposuna eklemeyin.

---

## 🧪 Test ve kalite

Tüm testleri coverage raporuyla çalıştırmak için:

```bash
flutter test --coverage
```

Statik analiz ve biçim kontrolü:

```bash
flutter analyze --fatal-infos
dart format --output=none --set-exit-if-changed lib test
```

Widget test paketi şu kritik arayüz senaryolarını kapsar:

- 390 px telefon görünümünde alt navigasyon ve boş plan durumu
- 1024 px tablet görünümünde `NavigationRail` geçişi
- 320 px dar ekranda ilaç ekleme formu
- `%200` metin ölçeğinde taşma ve erişilebilirlik kontrolü
- Ayarlar ekranında geliştirici, GitHub ve dosya içe/dışa aktarma alanları

Bunlara ek olarak model, doğrulama, bildirim planı, biyometri, controller, yerelleştirme, JSON yedek içe/dışa aktarma, CSV dışa aktarma ve sürüm tutarlılığı testleri bulunur. GitHub Actions her çalışmada `coverage/lcov.info` üretir ve artifact olarak saklar.

---

## 🔒 Gizlilik yaklaşımı

> Dozunda'nın temel çalışma modeli **offline-first** yapıdadır.

- İlaçlar ve doz kayıtları cihazdaki şifreli veritabanında saklanır.
- Uygulamanın temel özellikleri için hesap oluşturmak gerekmez.
- Sağlık verileri varsayılan olarak harici bir sunucuya gönderilmez.
- Kullanıcı, verilerini JSON yedek dosyası olarak dışa aktarabilir, bu yedekten geri yükleyebilir ve doz geçmişini CSV dosyası olarak kaydedebilir.
- Kullanıcı, ayarlar üzerinden tüm sağlık verilerini silebilir.
- Ayrıntılı bilgiler [`PRIVACY.md`](PRIVACY.md) dosyasında yer alır.

---

## ⚠️ Tıbbi sorumluluk reddi

Dozunda bir tedavi veya teşhis aracı değildir. Uygulama yalnızca kullanıcının oluşturduğu ilaç planlarını hatırlatmaya ve kayıt altına almaya yardımcı olur. İlaç kullanımı ve tedavi değişiklikleri için doktor veya eczacı yönlendirmesi esas alınmalıdır.

---

## 🗺️ Sürüm durumu ve yol haritası

### ✅ v1.0.10 ile tamamlananlar

- İlaç düzenleyici bottom sheet yapısı gerçek bir `Material` yüzeye taşındı; ListTile/SwitchListTile ink efektleri güvenli hale getirildi.
- 320 px ekranlarda ve yüksek metin ölçeğinde bölüm başlıklarının taşması önlendi.
- Ana ekrandaki uyum halkasının merkez metni `%200` yazı ölçeğinde otomatik küçülecek şekilde düzenlendi.
- Mobil navigasyon widget testi, ekranda gerçekten üretilen büyük harfli başlıkla eşitlendi.
- Sürüm ve build numarası `1.0.10+10` olarak tekilleştirildi; tutarlılık testi korunuyor.
- Ana ekran bileşenleri `home_components.dart`, `home_progress_components.dart` ve `home_plan_components.dart` olarak sorumluluklarına göre ayrıldı.
- Telefon, tablet, dar ekran ve `%200` metin ölçeği için widget testleri eklendi.
- JSON yedeği gerçek dosya olarak dışa aktarma ve doğrulanmış JSON dosyasından içe aktarma akışına dönüştürüldü.
- Doz geçmişi seçilen konuma elektronik tablo uyumlu CSV dosyası olarak kaydediliyor.
- Ana ekrandaki ilerleme yüzdesi `0%–100%` biçiminde, daha okunaklı bir uyum halkasıyla yenilendi.
- İlaç ekleme ekranındaki doz ve saat seçeneklerinin açık/koyu temadaki metin, ikon ve kenarlık renkleri düzeltildi.
- Uygulama ve geliştirici kartındaki iOS entegrasyonu satırı kaldırıldı; ilk satır sabit sürüm ve uygulama açıklaması olarak düzenlendi.
- CI, test coverage raporunu üretip artifact olarak saklayacak şekilde güncellendi.

### 🎯 Sonraki sürüm hedefleri

| Hedef | Kabul ölçütü | Durum |
|---|---|:---:|
| Almanca yerelleştirme | Tüm arayüz anahtarlarının Almanca karşılığı ve localization testleri | Planlandı |
| İsteğe bağlı parolalı yedek | Kullanıcı seçimiyle şifrelenen dosya ve yanlış parola doğrulama testi | Planlandı |
| VoiceOver ve TalkBack saha doğrulaması | Kritik akışlarda odak sırası, anlamlı semantik etiket ve dokunma hedefi kontrolü | Planlandı |
| Otomatik coverage eşiği | Ana iş mantığı ve presentation katmanı için ölçülebilir minimum oran | Coverage tabanı ölçülüyor |

Yol haritasındaki maddeler yalnızca uygulanabilir kabul ölçütleriyle takip edilir; tamamlanmamış özellikler tamamlanmış gibi işaretlenmez.

---

## 👨‍💻 Geliştirici

<div align="center">

**Mert Demir**

[![GitHub](https://img.shields.io/badge/GitHub-itsmertdemirr-181717?style=for-the-badge&logo=github)](https://github.com/itsmertdemirr)

</div>

---

## 📄 Lisans

Bu proje [MIT Lisansı](LICENSE) ile sunulmaktadır.

<div align="center">

**Dozunda — planla, hatırla, takip et.**

</div>

## Tek tıkla GitHub’a yayınlama

Windows üzerinde `GITHUBA_YAYINLA.cmd` dosyasını çalıştırın. Script Git ve GitHub CLI araçlarını kontrol eder, Flutter analiz/testlerini çalıştırır, yalnızca yayınlanması gereken proje dosyalarını commit eder, `itsmertdemirr/dozunda` deposunu oluşturup gönderir ve depoyu tarayıcıda açar.

Farklı bir depo adı kullanmak için Komut İstemi’nde:

```bat
GITHUBA_YAYINLA.cmd dozunda-flutter public
```
