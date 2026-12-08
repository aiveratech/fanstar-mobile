# FANSTAR — 3D Sanal Yaşam Evreni
## Ürün Vizyonu ve Ana Tasarım Belgesi

**Ürün:** FANSTAR  
**Tür:** 3D yaşam simülasyonu, açık dünya, içerik üreticisi kariyeri ve sosyal çevre  
**İlk platform:** Android  
**Motor:** Godot 4.3  
**Tek oyunculu başlangıç:** Evet  
**Çevrim içi çok oyunculu hedef:** Sonraki geliştirme fazı

---

## 1. Ürün vizyonu

FANSTAR, oyuncunun kendi avatarını oluşturduğu, yaşayan bir şehirde ev tuttuğu, sosyal ilişkiler kurduğu, içerik ürettiği, kariyer geliştirdiği ve kendi medya markasını/ajansını kurabildiği 3D sanal yaşam dünyasıdır.

Hedef, mobilde erişilebilir ve performanslı bir 3D açık dünya deneyimi sunmaktır. İlk sürümde küçük ama oynanabilir bir şehir bölgesi yapılır; dünya, yeni mahalleler ve sistemlerle kademeli olarak büyütülür.

Bu belge hedeflenen ürün tasarımını tanımlar. Burada yazan özellikler, mevcut depoda tamamlanmış oldukları anlamına gelmez.

## 2. Oyuncu deneyimi

Oyuncu oyuna kendi avatarını oluşturarak başlar. Başlangıç dairesinde temel ihtiyaçlarını yönetir, şehir merkezine çıkar, NPC'lerle tanışır, küçük görevler yapar ve içerik üretmeye başlar. İzleyici kitlesi, itibarı ve geliri arttıkça ekipmanını, evini ve stüdyosunu geliştirir; daha sonra bir ajans kurup çalışanlar ve markalarla iş birliği yapabilir.

### Temel oyun döngüsü
1. Keşfet: Şehirde dolaş, mekânları ve karakterleri tanı.
2. Etkileşim kur: NPC'lerle konuş, görev ve fırsatlar al.
3. Üret: Video/fotoğraf/içerik projeleri hazırla.
4. Yayınla: İçerik performansını, takipçiyi ve itibarı geliştir.
5. Kazan: Oyun içi gelir elde et ve kaynaklarını yönet.
6. Genişlet: Ev, ekipman, stüdyo ve ajansını geliştir.
7. Sosyalleş: İlerleyen sürümlerde diğer oyuncularla buluş ve ortak etkinliklere katıl.

## 3. Dünya tasarımı

### İlk oynanabilir bölge: Creator District
İlk bölge kompakt ve mobil cihazlar için optimize edilmiş bir şehir merkezi olacaktır.

Öncelikli mekânlar:
- Oyuncunun başlangıç dairesi
- Şehir meydanı ve yaya caddesi
- Kafe ve sosyal buluşma noktası
- Giyim/aksesuar mağazası
- Elektronik ve içerik ekipmanı mağazası
- İçerik üretim stüdyosu
- Medya ajansı ofisi
- Park ve açık etkinlik alanı

Her mekân yalnızca dekor olmayacak; en az bir oynanabilir etkileşim, görev, alışveriş veya kariyer işlevi sunacaktır.

### Dünya genişleme ilkesi
İlk sürümde tek, küçük ve yoğun bir bölge hedeflenir. Performans ve oynanış doğrulandıktan sonra yeni mahalleler eklenir. Büyük harita, ilk mobil sürümün şartı değildir.

## 4. Karakter ve hareket

- Özelleştirilebilir avatar: yüz/saç/ten tonu/kıyafet/aksesuar.
- Üçüncü şahıs kamera.
- Yürüme, koşma, zıplama ve temel etkileşim.
- Mobil sol joystick; sağ tarafta kamera kontrol alanı; bağlama duyarlı etkileşim düğmesi.
- Animasyonlu karakter iskeleti ve tutarlı animasyon geçişleri.
- Kıyafet ve görünüş değişikliklerinin kayıt dosyasında saklanması.

Mevcut prototipteki prosedürel karakter yapısı, oynanış doğrulaması için kullanılabilir. Görsel kalite yükseltme aşamasında rig'li 3D karakterler, animasyon setleri ve optimize edilmiş GLB varlıkları değerlendirilir.

## 5. Kariyer, içerik ve ekonomi

### İçerik üretimi
- İçerik türleri ve üretim görevleri
- Kamera/ışık/mikrofon gibi ekipman seviyeleri
- İçerik kalitesi, konu seçimi ve zamanlama
- İzlenme, takipçi, etkileşim ve itibar simülasyonu
- Başarı ve başarısızlık sonuçları

### Kariyer ilerlemesi
- Başlangıç içerik üreticisi
- Büyüyen kanal
- Profesyonel içerik üreticisi
- Marka iş birlikleri
- Kendi stüdyosu
- Medya ajansı sahibi

### Oyun ekonomisi
- Oyun içi para birimi
- Gelir-gider ve bakım maliyetleri
- Ev/stüdyo/ekipman yükseltmeleri
- Marka anlaşmaları ve görev ödülleri

İlk sürümde gerçek para, kripto veya oyuncular arası nakit transferi olmayacaktır. Ekonomi oyun içi ve dengelenebilir olacaktır.

## 6. Sosyal dünya ve çevrim içi planı

Çok oyunculu deneyim uzun vadeli hedeftir; ilk APK'nın kapsamı değildir.

Çevrim içi fazda:
- Oyuncu profilleri ve avatar görünürlüğü
- Arkadaş ekleme ve davet
- Ortak sosyal alanlar
- Grup etkinlikleri ve içerik yarışmaları
- Oyuncu güvenliği, raporlama ve moderasyon

Çevrim içi sistem başlamadan önce sunucu otoritesi, kimlik doğrulama, veri gizliliği, kötüye kullanım önleme ve sunucu maliyetleri tasarlanmalıdır. İstemci tarafında güvenilir kabul edilmeyen ekonomi veya envanter işlemleri sunucu tarafından doğrulanmalıdır.

## 7. Android teknik hedefleri

- Godot 4.3, GL Compatibility renderer
- Android telefonlarda dokunmatik kontrol
- Ölçeklenebilir grafik ayarları
- Düşük/orta/yüksek cihaz profilleri
- Bölge bazlı yükleme ve sahne geçişleri
- Nesne havuzlama ve görünürlük mesafesi
- Dokuların ve 3D modellerin mobil boyutlara göre optimize edilmesi
- Düzenli cihaz testi: FPS, bellek, pil/ısınma ve yükleme süresi

Hedef performans cihaz sınıfına göre belirlenecek; test edilmemiş FPS veya cihaz uyumluluğu vaat edilmeyecektir.

## 8. Geliştirme fazları ve kabul ölçütleri

### Faz A — Derlenebilir temel
- GDScript parse/compile hatalarını temizle.
- Godot headless import ve proje doğrulamasını geçir.
- Android debug APK üret.
- APK'yı gerçek Android telefonda aç ve temel sahne geçişini doğrula.

**Kabul:** Kurulabilir APK açılır, ana menüden oyuna girilir ve hata vermeden temel oynanış başlar.

### Faz B — Oynanabilir 3D yaşam dilimi
- Başlangıç dairesi ve Creator District arasında geçiş
- Oyuncu hareketi, kamera ve dokunmatik kontroller
- En az üç işlevsel mekân
- NPC etkileşimi ve başlangıç görev zinciri
- Kayıt/yükleme

**Kabul:** Oyuncu kısa bir kariyer döngüsünü baştan sona tamamlayabilir.

### Faz C — Görsel ve dünya kalitesi
- Rig'li avatar ve animasyonlar
- Şehir mimarisi, çevre varlıkları, ışık ve ses
- Trafik/yaya hissi için kontrollü NPC davranışları
- Mobil performans profilleri

**Kabul:** Hedeflenen Android cihazlarda kararlı ve akıcı deneyim.

### Faz D — Derin simülasyon
- İçerik üretim mini oyunları
- Kariyer ve ekonomi dengesi
- Ev/stüdyo kişiselleştirme
- Ajans, çalışan ve marka anlaşmaları

**Kabul:** Tekrarlanabilir ve anlamlı uzun vadeli ilerleme.

### Faz E — Çevrim içi sosyal katman
- Kimlik ve bulut kayıt altyapısı
- Oyuncu profilleri ve arkadaş sistemi
- Küçük ölçekli eş zamanlı sosyal alan
- Moderasyon ve güvenlik araçları

**Kabul:** Kontrollü test ortamında güvenli çok oyunculu oturum.

### Faz F — Dünya genişletme
- Yeni mahalleler ve mekânlar
- Etkinlikler, sezonlar ve topluluk içerikleri
- İçerik üreticileri için yeni kariyer yolları

**Kabul:** Yeni içerik eklemek mevcut kayıtları ve performansı bozmadan mümkün.

## 9. Üretim ilkeleri

1. Önce çalışan ve test edilebilir oyun; sonra kapsam büyütme.
2. Önce küçük ama yaşayan bir bölge; sonra büyük harita.
3. Önce sağlam tek oyunculu temel; sonra çok oyunculu altyapı.
4. Her yeni özellik gerçek cihazda test edilir.
5. Kullanıcı verisi ve oyun içi ekonomi güvenli tasarlanır.
6. Üçüncü taraf varlıkların lisansları kontrol edilir.
7. Ücretsiz araçlarla prototip başlanabilir; çevrim içi ölçek ve yayın aşamasında sunucu, varlık ve mağaza maliyetleri doğabilir.

---

**Ürün hedefi:** FANSTAR, mobilde oynanabilir, genişletilebilir bir 3D sanal yaşam evreni olarak gelişecektir. İlk kilometre taşı, gerçek Android cihazda çalışan kararlı ve oynanabilir bir 3D şehir/yaşam dilimidir.
