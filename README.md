# Kurtarma Oyunu (v2.0)

8 bölümlük, gelişmiş çizgi film grafikli **2D Android mobil aksiyon ve kurtarma oyunu** (Flutter + Android APK).

Her bölüm ~4250–4650 piksel uzunluğunda, gizli hazine sandıkları, süper güç iksirleri, kontrol bayrakları ve kendine özgü zorluklarla tasarlanmıştır. İlk 7 diyarı aşan oyuncu, 8. Final Bölümünde çok aşamalı boss savaşını kazanarak kurtarma görevini tamamlar.

## Doğrudan Android APK İndir

- **Android APK v2.0 (Android 7.0+ evrensel release):** [`downloads/kurtarma-oyunu.apk`](https://github.com/Yagiz2313/kurtarma-oyunu/raw/main/downloads/kurtarma-oyunu.apk)

### Telefona Kurulum
1. Yukarıdaki APK bağlantısına dokunarak `kurtarma-oyunu.apk` dosyasını indirin.
2. İnen dosyaya dokunun, Android güvenlik uyarısı gelirse **Bu kaynaktan izin ver** seçeneğini açıp **Yükle / Güncelle** deyin.

## Oyundan Ekran Görüntüleri

### 1. Ana Menü
![Ana Menü](docs/screenshots/01-ana-menu.png)

### 2. 8 Bölümlük Macera Haritası
![Bölüm Haritası](docs/screenshots/02-bolum-haritasi.png)

### 3. Bölüm 5 — Büyülü Mantar Ormanı (Portallar & Dev Mantarlar)
![Mantar Ormanı](docs/screenshots/03-bolum-5-mantar-ormani.png)

### 4. Bölüm 6 — Kum Fırtınası Piramidi (Batan Kum & Kayalar)
![Kum Piramidi](docs/screenshots/04-bolum-6-piramit.png)

### 5. Bölüm 7 — Karanlık Kale Zindanı (Dinamik Meşale Işığı & Gülleler)
![Karanlık Zindan](docs/screenshots/05-bolum-7-zindan.png)

### 6. Bölüm 8 — Final Boss Arenası
![Final Boss Arenası](docs/screenshots/06-final-boss-arenasi.png)

## 8 Bölüm ve Farklı Zorluklar

| Bölüm | Tema | Özgün Mekanik / Zorluk |
| --- | --- | --- |
| **Bölüm 1** | Yeşil Kale Köprüsü | Hareketli köprüler, dikey asansör, zıplatan yaylar, hazine sandıkları ve goblinler |
| **Bölüm 2** | Kaygan Buzul Vadisi | Kaygan buz fiziği, kırılıp yenilenen buz blokları, düşen sarkıtlar ve kar slime'ları |
| **Bölüm 3** | Alevli Lav Mağarası | Periyodik lav gayzerleri, dönen ateş çemberleri ve kalkanla alev yansıtma |
| **Bölüm 4** | Fırtına Kulesi | Rüzgar akımları (kalkanla sabitlenme), elektrik kapıları, uçan yarasalar ve Altın Anahtar |
| **Bölüm 5** | Büyülü Mantar Ormanı | Esnek dev mantarlar, zehirli mor sis, sihirli ışınlanma portalları ve zıplayan mantar şövalyeler |
| **Bölüm 6** | Kum Fırtınası Piramidi | Batan kum tuzakları, yuvarlanan taş kayalar ve kalkanla yansıtılabilen mumya okları |
| **Bölüm 7** | Karanlık Kale Zindanı | Dinamik meşale ışığı karanlığı, sallanan dikenli gülleler, iskelet şövalyeler ve 2 Altın Anahtar |
| **Bölüm 8 (Final)** | Büyük Taht Salonu | 3 fazlı final boss savaşı, arena güçlendirmeleri, minimal çizgi film yenilgisi ve kurtarma finali |

## Yeni Eşyalar ve Süper Güçler (v2.0)
- **Hız İksiri (Mavi Şişe):** 7 saniye %42 daha hızlı koşu + mavi hayalet iz efekti
- **Çift Zıplama Tüyü (Altın Tüy):** 12 saniye havada 2. zıplama yeteneği
- **Ateş Kılıcı Küresi (Kırmızı Küre):** 9 saniye 2x hasar + ileriye enerji kılıç dalgası fırlatma
- **Hazine Sandıkları:** Kılıçla açıldığında altın, yıldız ve sürpriz güç iksiri verir
- **Kontrol Bayrakları:** Uzun haritaların ortasında güvenli doğma noktası kaydeder ve +1 can yeniler
- **Altın Sikkeler, Kraliyet Yakutları (+5), Yıldızlar, Şifa Kalpleri ve Şato Anahtarları**

## Derleme ve Test

```bash
flutter pub get
dart analyze
flutter test
flutter build apk --release
```
