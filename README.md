# İnsan Vücudu Macerası

Godot 4.7.2 ile proje yöneticisinden `project.godot` dosyasını içe aktar ve F5'e bas.
İlk içe aktarma ve otomatik kontrol için proje klasöründe çalıştır:

```sh
godot --headless --import
godot --headless -s test.gd
```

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
- Menu → Lab (GridContainer, kapsül) → Map (silüet ve rota) → HUD + Quiz → Report.
- Her ekran CanvasLayer → CenterContainer → PanelContainer → VBoxContainer yapısıyla başlar. game.gd etkileşimli alt düğümleri kurar.
- HUD altındaki ColorRect ekranı bulanıklaştırır. Quiz içindeki NinePatchRect, ui.png üstündeki cam çerçeveyi kullanır. Alt üç düğme alternatif görsel olarak atlasta bulunur. Etkin düğmeler bio.tres içindeki Button, Gold, Coral ve Purple stillerini kullanır.
- cover.png ilk stil referansıdır, oyunda kullanılmaz. icon(0-14) foods.png içinden besinleri, icon(15-29) heroes.png içinden vücut karakterlerini AtlasTexture olarak verir. Menü team.png dosyasını gösterir.
- game.gd içindeki CAST dizisi her geçitte yardım isteyen karakteri ve doğru yanıttan sonra katılan dostu belirler.
- Yeni görevler için game.gd içindeki Q dizisini, durak konumlarını ve sistem eşlemesini birlikte güncelle.

## Karakterleri değiştirmek

30 karakterin üç boyutlu modelleri `tools/characters/main.js` ve `foods.js` dosyalarında kodla çizilir.
Renk, biçim veya yüz değiştirdikten sonra atlasları yeniden üret (Node.js, Python ve Pillow gerekir):

```sh
cd tools/characters
npm install
npx playwright install chromium
npm run build
```
