# FANSTAR — Godot 4.3 Android Projesi (Faz 1 → Faz 12 Tam Çekirdek)

**FANSTAR**, 3D yaşam simülasyonu, içerik üreticisi kariyeri, sosyal medya yönetimi ve medya ajansı kurma mekaniklerini birleştiren mobil odaklı bir 3D oyundur.

Bu paket **Faz 1'den Faz 12'ye** kadar tüm temel sahneleri, modüler GDScript yöneticilerini, mobil dokunmatik kontrolleri, StarOS tablet arayüzünü ve Şehir Meydanı NPC sahnesini içerir.

---

## 1. Android Üzerinden Kurulum ve Çalıştırma

1. Google Play / `godotengine.org` üzerinden **Godot Engine 4.3+ Android Editor** kurun ve depolama izni verin.
2. `FANSTAR_Godot4_Complete.zip` arşivini **ZArchiver** veya Android Dosya Yöneticisi ile `Download/FANSTAR/` klasörüne çıkarın.
3. Godot 4 Android Editor içinde **Import** → `Download/FANSTAR/project.godot` → **Import & Edit** adımlarını izleyin.
4. Sağ üstteki **Play (▶)** butonuna dokunun:
   - **Yeni Oyun** → 3D canlı önizlemeli **Karakter Oluşturucu** → **Stüdyoya Gir**.
   - **Bilgisayar / Kamera**: `StarOS` tabletini açar (İçerik Üretimi, Viral Algoritma, StarFeed, Mağaza, Ekonomi Defteri, Ajans & Çalışanlar, 12 Görev).
   - **Yatak**: Günü tamamlar, enerjiyi %100 doldurur, günlük kira ve ajans komisyonlarını işler.
   - **Dolap**: Karakter görünümünü yeniden düzenler.
   - **Dış Kapı**: `city_plaza.tscn` Şehir Meydanı sahnesine geçer; Defne, Kerem ve Selin ile sohbet edip itibar kazanabilirsiniz.

---

## 2. Tamamlanan Faz Kontrol Listesi (1–12)

- [x] **Faz 1:** `project.godot`, `GameManager`, `SettingsManager`, `LocalizationManager`, `SaveManager`, `MainMenu`, `SettingsMenu`
- [x] **Faz 2:** `PlayerController` (`CharacterBody3D`), `ThirdPersonCamera` (`SpringArm3D`), `VirtualJoystick`, `MobileControls`
- [x] **Faz 3:** `ModularCharacter` + `CharacterCreator` 3D önizleme sahnesi
- [x] **Faz 4–5:** `StarterApartment` + `InteractableStation` mobilya etkileşimleri
- [x] **Faz 6–7:** `ContentManager` (viral algoritma + sonuç ekranı) + `StarFeed` sosyal medya profili
- [x] **Faz 8:** `EconomyManager` (Mağaza yükseltmeleri + Gelir/Gider defteri + Günlük kira)
- [x] **Faz 9:** `AgencyManager` (Ajans kurma, çalışan işe alma, marka anlaşmaları)
- [x] **Faz 10:** `CityPlaza` + 3 NPC sohbet istasyonu
- [x] **Faz 11:** `MissionManager` (12 aşamalı başlangıç görevi + XP/Seviye)
- [x] **Faz 12:** Sürüm kontrollü JSON kayıt + `.bak` kurtarma + TR/EN dil dosyaları + GL Compatibility Android optimizasyonu
