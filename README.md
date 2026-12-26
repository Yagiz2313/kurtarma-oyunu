# Kurtarma Oyunu

5 bölümlük, renkli çizgi film grafikli **2D Android mobil aksiyon ve kurtarma oyunu** (Flutter + Android APK).

Her bölüm farklı bir oyun mekaniği ve engel yapısı sunar; ilk 4 bölümdeki zorlukları aşan oyuncu, 5. Final Bölümünde çok aşamalı boss savaşını kazanarak kurtarma görevini tamamlar.

## Doğrudan Android APK İndir

- **Android APK (46 MB, Android 7.0+ evrensel release):** [`downloads/kurtarma-oyunu.apk`](https://github.com/Yagiz2313/kurtarma-oyunu/raw/main/downloads/kurtarma-oyunu.apk)

### Telefona Kurulum
1. Yukarıdaki APK bağlantısına dokunarak `kurtarma-oyunu.apk` dosyasını indirin.
2. İnen dosyaya dokunun, Android güvenlik uyarısı gelirse **Bu kaynaktan izin ver** seçeneğini açıp **Yükle** deyin.

## Oyundan Ekran Görüntüleri

### 1. Ana Menü
![Ana Menü](docs/screenshots/01-ana-menu.png)

### 2. Kraliyet Macera Haritası (5 Bölüm)
![Bölüm Haritası](docs/screenshots/02-bolum-haritasi.png)

### 3. Bölüm 1 — Yeşil Kale Köprüsü
![Yeşil Kale Köprüsü](docs/screenshots/03-bolum-1-kopru.png)

### 4. Bölüm 5 — Final Boss Arenası
![Final Boss Arenası](docs/screenshots/04-final-boss-arenasi.png)

### 5. Zafer Ekranı
![Zafer Ekranı](docs/screenshots/05-zafer-ekrani.png)

## 5 Bölüm ve Farklı Zorluklar

| Bölüm | Tema | Özgün Mekanik / Zorluk |
| --- | --- | --- |
| **Bölüm 1** | Yeşil Kale Köprüsü | Hareketli köprüler, dikey asansör, zıplatan mantar yayları, dikenler ve goblin muhafızlar |
| **Bölüm 2** | Kaygan Buzul Vadisi | Kaygan buz fiziği, basınca kırılıp yeniden oluşan buz blokları, düşen sarkıtlar ve kar slime'ları |
| **Bölüm 3** | Alevli Lav Mağarası | Periyodik lav gayzerleri, dönen ateş çemberleri ve kalkanla geri yansıtılabilen ateş topları |
| **Bölüm 4** | Fırtına Kulesi | Rüzgar akımları (kalkan ile sabitlenme), elektrik kapıları, uçan yarasalar ve kilitli kapı için Altın Anahtar |
| **Bölüm 5 (Final)** | Kraliyet Taht Salonu | 3 fazlı final boss savaşı, kalkan yansıtma, çizgi film tarzı minimal yenilgi ve kurtarma finali |

## Kontroller
- **Sol Alt (`SOL` / `SAĞ`):** Kaydırılabilir çoklu dokunmatik yön kontrolü
- **Sağ Alt (`ZIPLA` / `KILIÇ` / `KALKAN`):** Zıplama, kılıç saldırısı ve mermileri yansıtan / rüzgara karşı sabitleyen kalkan
- **Klavye (Web / Test):** `A/D` veya `←/→` hareket, `W/↑/Space` zıplama, `J/Z/Enter` kılıç, `K/X/Shift` kalkan

## Teknoloji ve Proje Yapısı

- **Motor ve Arayüz:** Flutter (`CustomPainter` + `Ticker` 60fps oyun döngüsü, MVVM mimarisi)
- **Android Ses Sistemi:** `MainActivity.kt` üzerinde `SoundPool` (12 ses efekti) ve `MediaPlayer` (arka plan müziği)
- **Testler:** `dart analyze` ve `flutter test` ([`test/widget_test.dart`](test/widget_test.dart))

```bash
flutter pub get
flutter test
flutter build apk --release
```
