# FANSTAR — Faz 1–12 Teknik Mimari ve Varlık Rehberi

## 1. Mimari Özeti
Tüm sistemler tek bir devasa script yerine modüler sınıflara ayrılmıştır:
- `scripts/core/`: `game_manager.gd`, `settings_manager.gd`, `localization_manager.gd`
- `scripts/save/`: `save_manager.gd` (JSON v1 + `.bak` bozulma koruması)
- `scripts/player/` & `camera/`: `player_controller.gd`, `modular_character.gd`, `third_person_camera.gd`
- `scripts/content/` & `economy/` & `agency/` & `missions/`: `content_manager.gd`, `economy_manager.gd`, `agency_manager.gd`, `mission_manager.gd`
- `scenes/studio/` & `scenes/city/`: `starter_apartment.tscn`, `city_plaza.tscn`
- `scenes/ui/`: `mobile_controls.tscn`, `star_os_tablet.tscn`

## 2. Ticari Kalite 3D Varlıklar İçin Android Rehberi
Projedeki mevcut 3D mesh'ler gerçekçi oranlara sahip modüler başlangıç modelleridir. Ticari yayın öncesi görsel kaliteyi en üst seviyeye taşımak için bilgisayar olmadan telefon tarayıcısından şu ücretsiz CC0 kaynaklardan `.glb` modelleri indirip `res://assets/` klasörüne ekleyebilirsiniz:
- **Karakter & Animasyonlar:** Quaternius Universal Base Characters (CC0) veya Mixamo uyumlu `.glb` animasyon paketleri.
- **İç Mekân Mobilya & Stüdyo Ekipmanları:** Kenney Furniture Kit (CC0), Poly Pizza (CC0).
- **PBR Dokular:** AmbientCG 1K JPEG/PNG setleri (Godot Android içe aktarıcıda ETC2/ASTC sıkıştırma otomatik uygulanır).
