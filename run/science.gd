extends RefCounted
## Each row contains a prompt, the answer, two distractors, a hint and an explanation.
const NAMES = ["Volt", "Pof", "Kozmo"]
const SUBJECTS = ["Fizik ve elektrik", "Canlılar ve çevre", "Dünya ve uzay"]
const COLORS = ["63f5ed", "ffabdc", "ffdb75"]
const BANK = [
	[
		["Basit bir devrede anahtarı açınca ampul neden söner?", "Akımın yolu kesilir", "Pil bir anda tükenir", "Kablo ısınır", "Akımın dolaşabilmesi için yolun kesintisiz olması gerekir.", "Anahtar açıkken devre tamamlanmaz ve akım geçmez."],
		["Hangi maddeyi elektrik kablosunun iletken kısmında kullanabilirim?", "Bakır", "Plastik", "Kauçuk", "İletkenler arasında birçok metal bulunur.", "Bakır iyi bir iletkendir. Kablonun dışı ise yalıtkanla kaplanır."],
		["Bisiklet frenine bastığımda yavaşlamamı hangi kuvvet sağlar?", "Sürtünme kuvveti", "Kaldırma kuvveti", "Manyetik kuvvet", "Fren pabuçları dönen bir yüzeye temas eder.", "Sürtünme dönmeyi yavaşlatır ve hareket enerjisinin bir kısmı ısıya dönüşür."],
		["Bir topu yukarı fırlattım. Yükselirken hangi enerjisi artar?", "Çekim potansiyel enerjisi", "Hareket enerjisi", "Elektrik enerjisi", "Topun yerden yüksekliğinin nasıl değiştiğini düşün.", "Top yükseldikçe çekim potansiyel enerjisi artar."],
		["Kuvveti ölçmek için hangi aracı kullanmalıyım?", "Dinamometre", "Termometre", "Dereceli silindir", "Yayların kuvvet uygulandığında uzamasından yararlanabilirsin.", "Dinamometre kuvveti ölçer. Kuvvetin birimi newtondur."],
		["Ses hangi ortamda yayılamaz?", "Tam boşlukta", "Deniz suyunda", "Çelik çubukta", "Sesin iletilmesi için titreşen tanecikler gerekir.", "Boşlukta sesi taşıyacak madde tanecikleri bulunmaz."],
		["İki mıknatısın kuzey kutuplarını birbirine yaklaştırırsam ne olur?", "Birbirini iterler", "Birbirini çekerler", "Etkileşim olmaz", "Karşı karşıya gelen iki kutbun adı da aynı.", "Aynı kutuplar birbirini iter, zıt kutuplar birbirini çeker."],
		["Buz erirken çevresiyle nasıl ısı alışverişi yapar?", "Çevresinden ısı alır", "Çevresine ısı verir", "Isı alışverişi yapmaz", "Katıdan sıvıya geçiş için enerji gerekir.", "Buz erirken aldığı ısıyı hâl değişimi için kullanır."]
	],[
		["Yaprağın hangi organelinde fotosentez gerçekleşir?", "Kloroplast", "Ribozom", "Çekirdek", "Yeşil renk veren klorofilin nerede olduğunu düşün.", "Kloroplast, ışık enerjisiyle besin üretiminde görev alır."],
		["Besin zincirinde hangi canlı üreticidir?", "Çimen", "Tavşan", "Tilki", "Güneş ışığıyla kendi besinini yapabileni bul.", "Çimen fotosentez yapar ve besin zincirine enerji sağlar."],
		["Bitkinin topraktan su ve mineral almasını hangi yapı sağlar?", "Kök", "Çiçek", "Meyve", "Toprakla doğrudan temas eden kısmı düşün.", "Kökteki emici tüyler su ve mineral alım yüzeyini artırır."],
		["Vücudumuzda kemiklerin birleştiği yapılara ne denir?", "Eklem", "Kas", "Sinir", "Dizini büktüğün yeri düşün.", "Kemikler eklemlerde birleşir. Diz, hareketli eklemlere örnektir."],
		["Balıklar sudaki çözünmüş oksijeni hangi yapıyla alır?", "Solungaç", "Yüzgeç", "Pul", "Suyun geçtiği, çok sayıda kılcal damar içeren yapıyı ara.", "Solungaçlar su ile kan arasında gaz alışverişini sağlar."],
		["Canlı kalıntılarını parçalayarak maddeleri doğaya geri kazandıran grup hangisi?", "Ayrıştırıcılar", "Üreticiler", "Otçullar", "Bazı mantar ve bakteriler bu görevi yapar.", "Ayrıştırıcılar organik kalıntıları parçalayarak madde döngüsüne katkıda bulunur."],
		["Hücreye giren ve hücreden çıkan maddeleri hangi yapı denetler?", "Hücre zarı", "Çekirdek", "Ribozom", "Hücreyi çevreleyen seçici geçirgen yapıyı düşün.", "Hücre zarı bazı maddelerin geçişine izin verirken bazılarını sınırlar."],
		["Bir arı çiçekten çiçeğe polen taşıyor. Hangi olaya yardım ediyor?", "Tozlaşma", "Çimlenme", "Terleme", "Henüz tohum oluşmadı. Çiçekler arasında polen taşınıyor.", "Polenin dişi organın tepeciğine taşınmasına tozlaşma denir."]
	],[
		["Dünya’da gece ve gündüz neden birbirini izler?", "Dünya kendi ekseninde döner", "Ay Dünya’nın çevresinde dolanır", "Dünya Güneş’ten uzaklaşır", "Yaklaşık 24 saatte tamamlanan hareketi düşün.", "Dünya döndükçe yaşadığımız yer sırayla Güneş’e döner ve gölgede kalır."],
		["Ay’ı gece görebilmemizi ne sağlar?", "Güneş ışığını yansıtması", "Kendi ışığını üretmesi", "Yüzeyinde ateş yanması", "Ay bir yıldız değildir.", "Ay’ın aydınlık yüzeyinden yansıyan güneş ışığı gözümüze ulaşır."],
		["Dünya ile Güneş arasına Ay girdiğinde hangi olay gerçekleşebilir?", "Güneş tutulması", "Ay tutulması", "Mevsim değişimi", "Ay’ın gölgesi Dünya’nın üzerine düşebilir.", "Doğru hizalanmada Ay, Güneş’in bir bölümünü veya tamamını örter."],
		["Güneş sistemindeki en büyük gezegen hangisidir?", "Jüpiter", "Mars", "Dünya", "Büyük Kırmızı Leke adlı fırtınasıyla ünlü bir gaz devidir.", "Jüpiter hem çapı hem de kütlesi en büyük gezegenimizdir."],
		["Bir yıl, Dünya’nın hangi hareketi için geçen süredir?", "Güneş etrafında bir tur", "Kendi ekseninde bir tur", "Ay etrafında bir tur", "Bu hareket yaklaşık 365 gün 6 saat sürer.", "Dünya Güneş’in çevresindeki bir dolanımını yaklaşık bir yılda tamamlar."],
		["Mevsimlerin oluşumunda Dünya’nın Güneş çevresinde dolanmasıyla birlikte ne etkilidir?", "Dünya’nın eksen eğikliği", "Ay’ın evreleri", "Dünya’nın rengi", "İki yarım küre aynı anda farklı mevsimler yaşar.", "Eksen eğikliği nedeniyle yıl boyunca güneş ışınlarının geliş açısı ve gündüz süresi değişir."],
		["Güneş’e en yakın gezegen hangisidir?", "Merkür", "Venüs", "Mars", "Güneş çevresindeki turunu yaklaşık 88 günde tamamlar.", "Merkür en içteki yörüngede dolanır."],
		["Yeryüzündeki su buharının soğuyup sıvı damlacıklara dönüşmesine ne denir?", "Yoğuşma", "Buharlaşma", "Erime", "Gaz hâlinden sıvı hâline geçişi düşün.", "Su buharı yoğuştuğunda oluşan küçük damlacıklar bulutları oluşturabilir."]
	]
]

var schedule: Array[int] = []
var last_host := -1
var questions := []

func _init():
	# Rotate through all three hosts before reshuffling. No repeated cards in a run.
	for topic in BANK:
		var pile = topic.duplicate()
		pile.shuffle()
		questions.append(pile)

func draw() -> Dictionary:
	if schedule.is_empty():
		schedule.assign(range(BANK.size()))
		schedule.shuffle()
		if schedule.back() == last_host:
			schedule.reverse()
	var host: int = schedule.pop_back()
	last_host = host
	if questions[host].is_empty():
		# Many retries can use up a topic.
		questions[host] = BANK[host].duplicate()
		questions[host].shuffle()
	var row = questions[host].pop_back()
	var options = row.slice(1,4)
	options.shuffle()
	return {"host":host, "prompt":row[0], "options":options, "answer":row[1], "hint":row[4], "fact":row[5]}
