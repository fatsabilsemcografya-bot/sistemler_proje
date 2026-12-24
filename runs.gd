extends RefCounted
# Koşu bölümlerinin içeriği. Motor run.gd dosyasındadır.
# stops: [organ, dünya, renk, [doğru, yanlış, yanlış], soru, açıklama, engeller, süre, özel toplanan]
# load: Dolaşımda durak başına alyuvarın sırtındaki gaz; hava (O₂) veya karbon (CO₂)
# Organ adları ve sorular 7. sınıf "Vücudumuzdaki Sistemler" ünitesine göre yazıldı.

const HIT = {
 "kil":"Burun kılları seni yavaşlattı.","toz":"Toz Canavarı yolunu kesti!","mukus":"Mukusa yapıştın!","mikrop":"Mikroba çarptın!","duman":"Duman nefesi zorlaştırır!",
 "dis":"Dişe çarptın!","tukuruk":"Tükürükte kaydın!","asit":"Mide öz suyuna bastın!","balon":"Mide öz suyu balonuna çarptın!","villus":"Bağırsak kıvrımına takıldın!","artik":"Besin artığına çarptın!",
 "kas":"Kalp kası kasıldı, ona çarptın!","yag":"Yağ birikintisi yolu daralttı!","pulcuk":"Kan pulcuğuna çarptın!"
}

const ALL = {
 "sindirim": {
  "title":"Sindirim Koşusu", "loot":"parca", "loot_name":"Besin parçacığı", "shrink":true, "wave":"Kasılma dalgası seni ileri itti!",
  "end":"Yolculuk tamam! Besinler kana geçti, artıklar anüsten atılacak.",
  "stops":[
   ["Ağız","agiz",Color.WHITE,["Fiziksel sindirim","Kimyasal sindirim","Boşaltım"],"Dişlerin besini parçalaması hangi olaydır?","Çiğnemek besinin yalnızca boyutunu küçültür. Bu, fiziksel sindirimdir.",["dis","tukuruk"],7.5,"Tükürük enzimi"],
   ["Yutak","yemek",Color("ffd0c0"),["Yemek borusu","Soluk borusu","Kalın bağırsak"],"Yutak, besini hangi organa iletir?","Yutaktan geçen besin yemek borusuna, hava ise gırtlağa gider.",["tukuruk","mikrop"],5.0,""],
   ["Yemek borusu","yemek",Color.WHITE,["Mideye iletilir","Kana geçer","Süzülür"],"Besine yemek borusunda ne olur?","Yemek borusunun kasları kasılıp gevşeyerek besini mideye iter.",["mukus","mikrop"],7.5,"dalga"],
   ["Mide","mide",Color.WHITE,["Kimyasal sindirim","Emilim","Boşaltım"],"Mide öz suyundaki enzimler hangi olayı gerçekleştirir?","Enzimler besini daha küçük yapılı maddelere ayırır. Bu, kimyasal sindirimdir.",["asit","balon"],7.5,"Mide enzimi"],
   ["İnce bağırsak","ince",Color.WHITE,["Kana","Mideye","Akciğerlere"],"Sindirilen besinler ince bağırsaktan nereye geçer?","Sindirim ince bağırsakta tamamlanır ve besinler kana geçer.",["villus","mikrop"],7.5,"Pankreas enzimi"],
   ["Kalın bağırsak","kalin",Color.WHITE,["Lifli besinler","Az su içmek","Hızlı yemek"],"Sindirim sistemimizin sağlığını hangisi destekler?","Lifli beslenmek, bol su içmek ve yavaş çiğnemek sindirimi kolaylaştırır.",["artik","mikrop"],7.5,"Su damlası"]
  ]
 },
 "dolasim": {
  "title":"Dolaşım Koşusu", "loot":"hava", "loot_name":"Taşınan gaz", "shrink":false, "wave":"Kalp atışı seni ileri itti!",
  "load":["hava","hava","hucre","karbon","karbon","hava"],
  "end":"Tur tamam! Alyuvar yeni oksijenle kalbe geri döndü.",
  "stops":[
   ["Kalp","kalp",Color.WHITE,["Kanı pompalar","Kanı süzer","Besini sindirir"],"Kalbin dolaşım sistemindeki görevi nedir?","Kalp kasılıp gevşeyerek kanı damarlara pompalar.",["kas","mikrop"],7.5,"dalga"],
   ["Atardamar","atar",Color.WHITE,["Kalpten organlara","Organlardan kalbe","Mideden bağırsağa"],"Atardamarlar kanı hangi yönde taşır?","Atardamarlar kanı kalpten uzaklaştırır, toplardamarlar kalbe geri getirir.",["yag","pulcuk","mikrop"],7.5,"Glikoz"],
   ["Kılcal damar","kilcal",Color.WHITE,["Hücrelere","Mideye","Böbreğe"],"Vücuttaki kılcal damarlarda oksijen kandan nereye geçer?","Kılcal damarlarda oksijen ve besinler hücrelere, karbondioksit ve atıklar kana geçer.",["pulcuk","mikrop"],7.5,""],
   ["Toplardamar","toplar",Color.WHITE,["Azalır","Artar","Değişmez"],"Büyük kan dolaşımında kandaki oksijen oranı nasıl değişir?","Büyük kan dolaşımında kan, oksijenini vücut hücrelerine bırakır ve kalbe döner.",["yag","pulcuk","mikrop"],7.5,"Akyuvar"],
   ["Kalp","kalp",Color("ffc4d2"),["Akciğerlere","Böbreklere","Mideye"],"Küçük kan dolaşımında kan kalpten nereye gider?","Küçük kan dolaşımı kalp ile akciğerler arasındadır.",["kas","mikrop"],7.5,"dalga"],
   ["Akciğerler","akciger",Color.WHITE,["İbnü'n Nefîs","Piri Reis","Mimar Sinan"],"Küçük kan dolaşımını ilk kez kim keşfetti?","İbnü'n Nefîs, kanın akciğerlere gidip kalbe döndüğünü keşfetti. Bu turda kanın oksijeni artar.",["pulcuk","toz"],7.5,"Glikoz"]
  ]
 },
 "solunum": {
  "title":"Oksi'nin Nefes Koşusu", "loot":"hava", "loot_name":"O₂ baloncuğu", "shrink":false,
  "end":"Oksi alyuvara bindi! Oksijen akciğerlerden kana geçti.",
  "stops":[
   ["Burun","burun",Color.WHITE,["Temizler","Sindirir","Soğutur"],"Burundaki kıllar ve mukus havaya ne yapar?","Burun kılları ve mukus tozları tutar. Hava burunda ısınır ve nemlenir.",["kil","toz","mukus"],7.5,"Glikoz"],
   ["Yutak","burun",Color("ffd9b8"),["Gırtlak","Yemek borusu","Mide"],"Hava yutaktan sonra hangi organa geçer?","Yutak ortak bir geçittir. Hava gırtlağa, besin yemek borusuna gider.",["toz","mikrop","mukus"],7.5,"Glikoz"],
   ["Gırtlak","soluk",Color("ffc9d8"),["Ses oluşturur","Havayı süzer","Besini öğütür"],"Gırtlaktaki ses telleri ne işe yarar?","Hava ses tellerini titreştirir ve sesimiz oluşur.",["mukus","mikrop","toz"],7.5,"Glikoz"],
   ["Soluk borusu","soluk",Color.WHITE,["Temiz hava","Sigara dumanı","Tozlu ortam"],"Solunum sistemimizin sağlığını hangisi korur?","Temiz hava solumak ve sigara dumanından uzak durmak akciğerleri korur.",["duman","mukus","toz"],7.5,"Glikoz"],
   ["Akciğerler","akciger",Color.WHITE,["Karbondioksit","Oksijen","Su"],"Kandan akciğere geçip dışarı verilen gaz hangisidir?","Akciğerlerde oksijen kana geçer, karbondioksit nefesle dışarı verilir.",["mikrop","toz","duman"],7.5,"Glikoz"]
  ]
 }
}
