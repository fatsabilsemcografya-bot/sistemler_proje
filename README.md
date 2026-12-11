# İnsan Vücudu Macerası

Godot 4.7.2 ile proje yöneticisinden `project.godot` dosyasını içe aktar ve F5'e bas.

## Nasıl oynanır?

**Hızlı başla** ile 15 besinden birini seç veya **Kendi takımımı kur** ile laboratuvarda bir takım oluştur.
Özel takımla oynarken yalnızca eklediğin besinlerden birini kontrol edebilirsin.
Koşucunun 3B modelini gördükten sonra **Ağız parkuruna başla** düğmesine bas.

![Ağız parkurundaki avokado, ATP küreleri ve engeller](docs/parkur.png)

| Kontrol | İşlev |
|---|---|
| W / ↑ ve S / ↓ | İleri koş ve geri dön |
| A / ← ve D / → | Sola veya sağa yönel, mavi duvarın açık tarafına geç |
| Boşluk | Turuncu engeli aşmak için koşarken zıpla |
| Esc | Koşuya ara ver veya devam et |
| Fare | Besin ve cevap seç, enzimi sürükle veya pH değerini ayarla |

**Ağız → Yutak → Yemek borusu → Mide → İnce bağırsak → Kalın bağırsak**

Her altın küre bir ATP verir. Küre toplamak isteğe bağlıdır. Geçide yaklaşınca koşu durur ve o organın sorusu açılır.
Yanlış yanıtta ipucunu okuyup tekrar dene. Doğru cevaptan sonra **Kapıyı aç** düğmesine bas ve yeşil geçitten koşarak geç.
Altı parkurdan sonra dolaşım, solunum, boşaltım ve koordinasyon için beş soru daha var. On bir doğru yanıtla karnene ulaşırsın.

## Otomatik kontrol

İlk içe aktarma ve otomatik kontrol için proje klasöründe çalıştır:

```sh
godot --headless --import
godot --headless --fixed-fps 60 -s test.gd
```

Test, 15 modeli oluşturur, altı parkuru Godot girdileriyle oynar, her soruda önce yanlış sonra doğru yanıtı dener ve karneye ulaşır. Başarılı koşunun son satırı `PASS` olur.

## Tasarımı yönlendiren beş ilke

Canlı kaynak taraması yapılmadı. Bu özet, sağlanan tasarım belgesindeki yaklaşımı uygular.

1. 5E döngüsünde önce takım kur, sonra keşfet, geri bildirimle öğren ve finalde sistemleri ilişkilendir.
2. Her geçitte tek görev göstererek dikkat yükünü azalt.
3. İkonları kapsülde, konumu silüette göster. Renk kodunu yazıyla destekle.
4. Sürüklemeye alternatif olarak dokunmayı destekle. Yanlış seçimde açıklama ver.
5. Kısa yaylanma, kalp ritmi, kombo ve rozetle ilerlemeyi görünür kıl.

## Besin laboratuvarı

Her gruptan en az bir kartla 15 seçime ulaş. Tekrar seçebilir veya dengeli doldurabilirsin.
Örnek değerler 100 gramda yaklaşık gramdır ve çeşide, pişirmeye göre değişir.
Kart tek bir besin öğesini izler. Örneğin bademin yağ miktarı protein miktarından fazladır.
Oyun puanları gerçek ATP, süre veya porsiyon ölçümü değildir.

|Kart|İzlenen öğe (g)|Organ ve enzim|Katkı|
|---|---|---|---|
|Elma|14 karbonhidrat|İnce bağırsak, sakkaraz (sakkaroz için)|4 ATP|
|Tam buğday ekmeği|43 karbonhidrat|Ağız ve ince bağırsak, amilaz|4 ATP|
|Muz|23 karbonhidrat|Ağız ve ince bağırsak, amilaz (nişasta)|4 ATP|
|Yulaf (kuru)|66 karbonhidrat|Ağız ve ince bağırsak, amilaz|4 ATP|
|Makarna (pişmiş)|31 karbonhidrat|Ağız ve ince bağırsak, amilaz|4 ATP|
|Yumurta|13 protein|Mide, pepsin → ince bağırsak, proteazlar|1 kalkan|
|Yoğurt|4 protein|Mide, pepsin → ince bağırsak, proteazlar|1 kalkan|
|Mercimek (haşlanmış)|9 protein|Mide, pepsin → ince bağırsak, proteazlar|1 kalkan|
|Balık (somon)|20 protein|Mide, pepsin → ince bağırsak, proteazlar|1 kalkan|
|Badem|21 protein|Mide, pepsin → ince bağırsak, proteazlar|1 kalkan|
|Zeytinyağı|100 yağ|İnce bağırsak, pankreas lipazı|5 sn|
|Avokado|15 yağ|İnce bağırsak, pankreas lipazı|5 sn|
|Ceviz|65 yağ|İnce bağırsak, pankreas lipazı|5 sn|
|Tereyağı|81 yağ|İnce bağırsak, pankreas lipazı|5 sn|
|Chia tohumu|31 yağ|İnce bağırsak, pankreas lipazı|5 sn|

Serbest glikoz ve fruktoz doğrudan emilebilir. Glikoz, amino asit ve yağ asidi etiketleri temsilîdir.
Yanlış cevap bir ATP götürür ve varsa bir kalkan tüketir. Kalkan ve süre birlikte tükenmişse
bir ATP daha düşer. Sıfır ATP ilerlemeyi engellemez. Solunum geçidi 8 ATP verir.

## Sahne akışı ve entegrasyon

- Main (Node2D) → üç Parallax2D → Sprite2D. gut.png tam arka plan, iki ayrı hızda kayan yiyecekler orta ve ön katmanlardır.
- Menu → isteğe bağlı Lab → Map (koşucu seçimi ve 3B önizleme) → altı kez Run + HUD + Quiz → sistem haritası ve sorular → Report.
- `run/Run.tscn` içinde CharacterBody3D, kapsül çarpışması, 3B koşucu ve takip kamerası bulunur. `runner.gd` hareket ve geçit durumlarını, `mascot.gd` besin modelleri ile kol ve bacak hareketlerini yönetir.
- `run/course.gd` içinde TRACKS her engelin mesafesini ve açık tarafını belirler. 0 zıplama engeli, −1 solda açıklık, 1 sağda açıklık demektir. `dashboard.gd` sıradaki engele göre yönlendirme gösterir.
- Menü ve soru ekranları CanvasLayer → CenterContainer → PanelContainer → VBoxContainer yapısıyla başlar. game.gd etkileşimli alt düğümleri kurar.
- HUD altındaki ColorRect ekranı bulanıklaştırır. Quiz içindeki NinePatchRect, ui.png üstündeki cam çerçeveyi kullanır. Alt üç düğme alternatif görsel olarak atlasta bulunur. Etkin düğmeler bio.tres içindeki Button, Gold, Coral ve Purple stillerini kullanır.
- cover.png stil referansıdır. foods.png içinden icon(i) ile AtlasTexture alıp Sprite2D.texture veya Button.icon alanına ata.
- Yeni görevler için game.gd içindeki Q dizisini, durak konumlarını ve sistem eşlemesini birlikte güncelle.
