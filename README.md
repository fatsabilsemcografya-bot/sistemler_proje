# İnsan Vücudu Macerası

Godot 4.7.2 ile proje yöneticisinden `project.godot` dosyasını içe aktar ve F5'e bas.

## Nasıl oynanır?

**Hızlı başla** ile hemen başla veya **Kendi takımımı kur** ile laboratuvarda 5 kişilik bir takım oluştur.
Koşucunu iki durumda da 15 besin arasından ayrıca seçersin.
**Kendi takımımı kur** ile oynarsan seçtiğin **5 arkadaş** bütün parkurlarda arkandan gelir ve yaptıklarını taklit eder: seninle koşar, döner, zıplar, durur ve kısa menzilli antikor atar. Koşu başlamadan önce seni hangi sırayla koruyacaklarını da sen belirlersin. Engellere takılmaz ve seni yavaşlatmazlar. Hızlı başlada tek koşarsın.
Koşucunun 3B modelini gördükten sonra **Ağız parkuruna başla** düğmesine bas.

![Ağız parkurundaki avokado, ATP küreleri ve engeller](docs/parkur.png)

| Kontrol | İşlev |
|---|---|
| W / ↑ ve S / ↓ | İleri koş ve geri dön |
| A / ← ve D / → | Sola veya sağa yönel, mavi duvarın açık tarafına geç |
| Boşluk | Düşmana ateş et |
| E | Zıpla |
| Fare sağ tuşu | Zıpla |
| 1 / 2 / 3 | Fen nöbetçisinin sorusuna cevap ver |
| Fare tıklaması | İlk tıkla koşu başlar, sonraki her tıkta zıpla |
| Fare imleci | Yön ver. İmleci en alta indirince dur |
| Esc / Duraklat düğmesi | Koşuya ara ver veya devam et |
| Fare | Besin ve cevap seç, enzimi sürükle veya pH değerini ayarla |

**Ağız → Yutak → Yemek borusu → Mide → İnce bağırsak → Kalın bağırsak**

| Parkur | Uzunluk | Engel | Fen nöbetçisi |
|---|---:|---:|---:|
| Ağız | 98 m | 6 | 1 |
| Yutak | 112 m | 7 | 1 |
| Yemek borusu | 126 m | 8 | 1 |
| Mide | 140 m | 9 | 2 |
| İnce bağırsak | 154 m | 10 | 2 |
| Kalın bağırsak | 168 m | 11 | 2 |

Parkur mesafeleri oyun ölçeğindedir. Engeller arasında 13–15 metre var.
Turuncu engeller giderek yükselir ve mavi duvarların açık tarafı daralır.
Yutaktan itibaren **mor duvarlar** sağa sola kayar. Duvarın hareketini izle ve boşluk genişlediğinde geç.

Her sindirim parkurunda karşıdan **mikroplar** yürür: ağızda çürük bakterisi, yutakta boğaz virüsü, midede mide bakterisi. **Boşluk** ile ateş et veya yana kaç. Değerlerse önce takım arkadaşların, sonra canların gider. Mavi ve mor duvarlar atışı durdurur.

![Çürük bakterisi ağızda karşıdan geliyor](docs/sindirim-mikrop.png)

Her altın küre bir ATP verir. Küre toplamak isteğe bağlıdır.

### Dolaşım parkurları

![Alyuvar, sağ kalpte bir mikroptan kaçıyor](docs/dolasim-mikrop.png)

Sindirim bitince bir **alyuvar** olarak kan dolaşımında koşarsın. Kontroller aynıdır.
Her mikrop tek atışta yok olur. Kolesterol plağı ve kapalı kapakçık atışı durdurur.
Gerçekte antikorları akyuvarlar üretir, alyuvarın atması oyuna özgüdür.

**Sağ kalp → Akciğer kılcalları → Sol kalp ve aort → Vücut kılcalları**

| Engel | Ne yapmalı? |
|---|---|
| Pıhtı | Yaklaşınca damar tabanından yükselir. Koşarken zıpla. |
| Kolesterol plağı | Damarın bir yanını daraltır. Okların gösterdiği açık taraftan geç. |
| Mikrop | Sağa sola kayar. Değersen bir can gider. Ateş et veya uzaklaşınca boş taraftan geç. |
| Yürüyen mikroplar | Yolun uzak ucundan üzerine gelir. Değersen bir can gider. Ateş et veya yana kaç. |
| Kapakçık | Kalp atışıyla açılıp kapanır. Açılınca geç. Arkandan kapanır ve geri dönemezsin. |

![Kalp kapakçığı açılıyor](docs/dolasim-kapakcik.png)

Takım kurduysan, mikrop sana çarpmak üzereyken takımından biri önüne atlar. Mikrop da o da yok olur, can gitmez.
Kaybettiğin arkadaşlar sonraki parkurlarda geri gelmez. **Takım bitince veya hızlı başlada** her çarpma bir can götürür.
Sindirime ve dolaşıma **5 canla** başlarsın. Can kaybedince son geçtiğin engelin arkasından devam eder, iki saniye korunursun.
Engellerin sırası, mikropların hareketi ve karşıdan gelenlerin çıkış yeri her denemede değişir.
Canların bitince aynı parkuru 5 canla ve parkura başladığın takımla yeniden deneyebilirsin. Bu kurallar sindirim için de geçerlidir.

Akciğer kılcallarında mavi **O₂ moleküllerini** topla. Alyuvar koyu kırmızıdan parlak kırmızıya döner.
Vücut kılcallarında O₂ taşırken mor çekirdekli **hücrelere** dokun. Her teslimat bir O₂ harcar ve iki ATP kazandırır.
Hiç toplamasan bile akciğerden en az üç O₂ ile çıkarsın. Dolaşımda fen nöbetçisi yoktur.
O₂ sayısı ve ATP kazancı oyun puanıdır, gerçek ölçü değildir.

### Boşaltım parkurları

![Su damlası Bowman kapsülünde koşuyor](docs/bosaltim-kapsul.png)

Solunum sorusundan sonra bir **su damlası** olursun, çünkü alyuvarlar sağlıklı böbrekte süzülmez. Kontroller aynıdır.

**Bowman kapsülü → Nefron kanalcığı → Üreter → Mesane ve üretra**

| Parkur | Görev |
|---|---|
| Bowman kapsülü | Kandan süzülen su damlalarını topla. |
| Nefron kanalcığı | Glikoz, su ve amino asidi kana döndür. Mor üreye dokunursan bir ATP kaybedersin. |
| Üreter, mesane ve üretra | Artık üreyi topla ve vücuttan uzaklaştır. Toplam, karnede görünür. |

| Engel | Ne yapmalı? |
|---|---|
| Böbrek taşı | Koşarken zıpla. |
| Tuz kristalleri | Okların gösterdiği açık taraftan geç. |
| Mikrop | Değersen bir can gider. Ateş et veya uzaklaşınca boş taraftan geç. |
| Süzme aralığı, kasılan duvar, büzgen kas | Açılınca geç. Arkandan kapanır. |

![Nefron kanalcığında geri emilim](docs/bosaltim-kanalcik.png)

Gerçekte ürenin bir kısmı da geri emilir, süzme aralıkları açılıp kapanmaz. Oyun bunları sadeleştirir.
Boşaltıma 5 canla başlarsın. Karşıdan gelen engel ve fen nöbetçisi yoktur.

### Son bölüm: koordinasyon parkurları

![Sinyal ve takımı sinir sisteminde](docs/sinir-sistemi.png)

| Parkur | Koşucu | Görev | Engeller |
|---|---|---|---|
| Bağışıklık | Akyuvar | Küçük mikropları yakala | Hücre atığı, şişmiş doku, lenf kapakçığı, büyük mikrop, karşıdan gelen virüs |
| Sinir sistemi | Sinyal | Na+ iyonlarını topla ve beyne ulaş | Miyelin kılıf, hasarlı lif, sinaps, toksin |

Bölüme 5 canla başlarsın. Büyük mikrop, virüs ve toksin can götürür. Son kapıdan geçince karnen açılır.
Uyarı miyelinli sinirde boğumdan boğuma atlar, bu yüzden sinyal miyelin kılıfın üstünden zıplar.

### Takım arkadaşları

![Takım avokadonun arkasında koşuyor](docs/takim.png)

Takım yalnızca **Kendi takımımı kur** seçilince gelir. Seçtiğin 5 arkadaş bütün parkurlarda arkandan zıplar.
Düşman sana değerse önce bir arkadaşın kendini feda eder. Zaman yavaşlar, arkadaşın ağır çekimde üstünden aşıp önüne atlar ve düşmanla birlikte yok olur.

![Elma ağır çekimde alyuvarın önüne atlıyor](docs/takim-feda.png)

Boşluk ateş eder, E veya fare tıklaması zıplatır. Her düşman tek atışta yok olur.

### Fen nöbetçileri

![Volt parkurda koşucunun yolunu kesiyor](docs/karsilasma.png)

**Volt** fizik ve elektrik, **Pof** canlılar ve çevre, **Kozmo** Dünya ve uzay konularında sorular sorar.
Karşılaşma yerleri her turda yeniden seçilir. Her karakter üç kez karşına çıkar. 24 soruluk havuzdan bir turda dokuz farklı soru gelir.

![Pof bir fen sorusu soruyor](docs/fen-nobetcisi.png)

Nöbetçi önüne çıktığında koşu ve zıplama durur. Fare veya 1, 2, 3 tuşlarıyla cevap ver.
Yanlış yanıtta ipucunu okuyarak tekrar dene. Doğru yanıtın açıklamasını okuduktan sonra **Koşuya dön** düğmesiyle aynı noktadan devam et.

Her parkurun sonundaki organ sorusunu da çözmen gerekir. Doğru cevaptan sonra **Kapıyı aç** düğmesine bas ve yeşil geçitten koşarak geç.
Dolaşımdan sonra bir solunum sorusu, ardından dört boşaltım ve iki koordinasyon parkuru gelir. Toplam 26 doğru yanıtla karnene ulaşırsın.

## Otomatik kontrol

İlk içe aktarma ve otomatik kontrol için proje klasöründe çalıştır:

```sh
godot --headless --import
godot --headless --fixed-fps 60 -s test.gd
```

Test 24 soru kartını kontrol eder, 15 modeli oluşturur ve 16 parkuru Godot girdileriyle oynar. Dokuz karşılaşmada ve 17 biyo-geçitte yanlış cevap, hareket kilidi ve doğru cevap akışını sınar. Başarılı koşunun son satırı `PASS` olur.

## Tasarımı yönlendiren beş ilke

Canlı kaynak taraması yapılmadı. Bu özet, sağlanan tasarım belgesindeki yaklaşımı uygular.

1. 5E döngüsünde önce takım kur, sonra keşfet, geri bildirimle öğren ve finalde sistemleri ilişkilendir.
2. Her geçitte tek görev göstererek dikkat yükünü azalt.
3. İkonları kapsülde, konumu silüette göster. Renk kodunu yazıyla destekle.
4. Sürüklemeye alternatif olarak dokunmayı destekle. Yanlış geçit cevabında yalnızca tekrar dene uyarısı ver, açıklamayı doğru cevaptan sonra göster.
5. Kısa yaylanma, kalp ritmi, kombo ve rozetle ilerlemeyi görünür kıl.

## Besin laboratuvarı

5 kart seç. Takımın dengeli olması gerekmez, hepsi aynı gruptan da olabilir. Denge rozeti her gruptan en az bir besin seçene verilir.
Hızlı başlada 20 ATP, 5 kalkan ve 25 saniye rezervle başlarsın.
Örnek değerler 100 gramda yaklaşık gramdır ve çeşide, pişirmeye göre değişir.
Kart tek bir besin öğesini izler. Örneğin bademin yağ miktarı protein miktarından fazladır.
Oyun puanları gerçek ATP, süre veya porsiyon ölçümü değildir.

|Kart|İzlenen öğe (g)|Organ ve enzim|Katkı|
|---|---|---|---|
|Elma|14 karbonhidrat|İnce bağırsak, sakkaraz (sakkaroz için)|12 ATP|
|Tam buğday ekmeği|43 karbonhidrat|Ağız ve ince bağırsak, amilaz|12 ATP|
|Muz|23 karbonhidrat|Ağız ve ince bağırsak, amilaz (nişasta)|12 ATP|
|Yulaf (kuru)|66 karbonhidrat|Ağız ve ince bağırsak, amilaz|12 ATP|
|Makarna (pişmiş)|31 karbonhidrat|Ağız ve ince bağırsak, amilaz|12 ATP|
|Yumurta|13 protein|Mide, pepsin → ince bağırsak, proteazlar|3 kalkan|
|Yoğurt|4 protein|Mide, pepsin → ince bağırsak, proteazlar|3 kalkan|
|Mercimek (haşlanmış)|9 protein|Mide, pepsin → ince bağırsak, proteazlar|3 kalkan|
|Balık (somon)|20 protein|Mide, pepsin → ince bağırsak, proteazlar|3 kalkan|
|Badem|21 protein|Mide, pepsin → ince bağırsak, proteazlar|3 kalkan|
|Zeytinyağı|100 yağ|İnce bağırsak, pankreas lipazı|15 sn|
|Avokado|15 yağ|İnce bağırsak, pankreas lipazı|15 sn|
|Ceviz|65 yağ|İnce bağırsak, pankreas lipazı|15 sn|
|Tereyağı|81 yağ|İnce bağırsak, pankreas lipazı|15 sn|
|Chia tohumu|31 yağ|İnce bağırsak, pankreas lipazı|15 sn|

Serbest glikoz ve fruktoz doğrudan emilebilir. Glikoz, amino asit ve yağ asidi etiketleri temsilîdir.
Yanlış cevap bir ATP götürür ve varsa bir kalkan tüketir. Kalkan ve süre birlikte tükenmişse
bir ATP daha düşer. Sıfır ATP ilerlemeyi engellemez. Solunum geçidi 8 ATP verir.

## Sahne akışı ve entegrasyon

- Main (Node2D) → üç Parallax2D → Sprite2D. gut.png tam arka plan, iki ayrı hızda kayan yiyecekler orta ve ön katmanlardır.
- Menu → isteğe bağlı Lab → Map (koşucu seçimi ve 3B önizleme) → altı kez Run + HUD + Quiz → sistem haritası → dört dolaşım parkuru → solunum sorusu → dört boşaltım parkuru → iki koordinasyon parkuru → Report.
- `run/Run.tscn` içinde CharacterBody3D, kapsül çarpışması, 3B koşucu ve takip kamerası bulunur. `runner.gd` hareket ve geçit durumlarını, `mascot.gd` besin modelleri ile kol ve bacak hareketlerini, `team.gd` arkadan gelen takımı, `shot.gd` atılan antikoru yönetir.
- `run/course.gd` içinde TRACKS her engelin mesafesini ve açık tarafını belirler. 0 zıplama engeli, −1 solda açıklık, 1 sağda açıklık, MOVING hareketli duvar, VALVE kapakçık demektir. `shuffled` damardan sonraki bütün engelleri her girişte karıştırır. SWARM aynı anda kaç mikrop yürüyeceğini belirler, hareketleri `run/hazard.gd` içindedir. FIRST_VESSEL ile başlayan parkurlar damar, FIRST_KIDNEY ile başlayanlar böbrek, FIRST_COORDINATION ile başlayanlar koordinasyon engellerini kullanır. Solunum sorusu parkur olmadığı için ondan sonraki duraklarda parkur numarası durak numarasından bir küçüktür (`course_index()`). `dashboard.gd` sıradaki engele göre yönlendirme gösterir.
- `run/science.gd` konu başına sekiz soru içerir. `run/guardian.gd` karakterleri oluşturur. `run/challenge.gd` cevapları işler. Koşu, BLOCKED durumundan ancak doğru cevap ve devam onayıyla çıkar.
- Menü ve soru ekranları CanvasLayer → CenterContainer → PanelContainer → VBoxContainer yapısıyla başlar. game.gd etkileşimli alt düğümleri kurar.
- HUD altındaki ColorRect ekranı bulanıklaştırır. Quiz içindeki NinePatchRect, ui.png üstündeki cam çerçeveyi kullanır. Alt üç düğme alternatif görsel olarak atlasta bulunur. Etkin düğmeler bio.tres içindeki Button, Gold, Coral ve Purple stillerini kullanır.
- cover.png stil referansıdır. foods.png içinden icon(i) ile AtlasTexture alıp Sprite2D.texture veya Button.icon alanına ata.
- Yeni görevler için game.gd içindeki Q dizisini, durak konumlarını ve sistem eşlemesini birlikte güncelle.

## Tarayıcıda test sürümü

`sh web/build.sh <çıktı klasörü>` oyunu tarayıcı için derler ve istenen parkuru doğrudan açan test sayfasını hazırlar.
Godot 4.7.2 ve web dışa aktarma şablonları gerekir. Çıktı klasörünü bir web sunucusuyla aç.
`web/bridge.gd` yalnızca bu derlemeye eklenir, asıl oyunu değiştirmez.

`symbols.ttf`, tarayıcıda bulunmayan ok gibi işaretler için DejaVu Sans yazı tipinden alınmış küçük bir parçadır.
