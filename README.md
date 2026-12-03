# Banka Müşteri Kaybı (Churn) Analizi ve Tahmin Modeli

**Python, SQL ve Power BI ile** 10.000 bankacılık müşterisi üzerinde müşteri kaybının nedenlerini analiz eden ve ayrılma riskini tahmin eden uçtan uca bir veri analizi projesi.

> **Summary (EN):** Analysed 10,000 bank customers (overall churn 20.4%). Built a leakage-aware churn model (Gradient Boosting, test ROC-AUC 0.875). Contacting the riskiest 20% of customers captures 63% of all churners (3.1x better than random). Tools: Python (pandas, scikit-learn), SQL (SQLite), Power BI.

**Kısaca:** 10.000 müşterinin %20,4'ü bankadan ayrılmış. Ayrılma en çok Almanya'da (%32,4) ve 51-60 yaş grubunda (%56,2) görülüyor. Veri sızıntısına karşı kontrol edilen model (test ROC-AUC 0,875), müşteri listesinin en riskli %20'lik dilimiyle ayrılanların yaklaşık %63'üne ulaşıyor.

## İş sorusu
Bankayı hangi müşteriler terk ediyor, ortak özellikleri neler ve ayrılmadan önce hangilerine proaktif olarak ulaşmalıyız?

## Dashboard (Power BI)
İki sayfalı interaktif pano. Her iki sayfada ülke, yaş grubu ve aktiflik dilimleyicileri bulunur.

### Sayfa 1: Genel Bakış
Kayıp nerede yoğunlaşıyor? Dört özet kart, ayrılan müşterilerin ülke payı, yaş grubu / ürün sayısı / aktiflik / bakiye grubuna göre kayıp oranı ve ülke × yaş grubu ısı matrisi.

![Dashboard: Genel Bakış](images/dashboard_genel_bakis.png)

> Kartlarda **B** "bin" demektir: 10 B = 10.000 müşteri, 2 B = 2.038 ayrılan müşteri.

### Sayfa 2: Risk Profili ve Öncelikli Müşteriler
Kime, hangi bakiye için öncelikle ulaşmalıyız?

![Dashboard: Risk Profili](images/dashboard_risk_profili.png)

- Bankada kalan yüksek riskli müşteri: **734**; bu müşterilerin toplam bakiyesi **67,95 milyon**.
- Yüksek risk grubunda gerçekleşen kayıp oranı **%63,30**; bu grup, tüm ayrılanların **%62,12**'sini yakalıyor. (Burada tüm 10.000 müşteri çapraz doğrulamalı skorlarla değerlendirilir; model bölümündeki %63,0 ise ayrılmış test verisi üzerindeki sonuçtur.)
- Kampanya senaryosu: kaydırıcıyla "aranan riskli müşterilerin yüzde kaçı bankada kalır?" varsayımı değiştirilir. %20 için korunan bakiye **13,59 milyon**, korunan müşteri **147**.
- Öncelikli arama listesi: bankada kalan, ayrılma olasılığı en yüksek 10 müşteri.

### Örnek DAX ölçüleri
```dax
Toplam Müşteri  = COUNTROWS(churn_skorlu)
Ayrılan Müşteri = SUM(churn_skorlu[Ayrildi])
Kayıp Oranı     = DIVIDE([Ayrılan Müşteri], [Toplam Müşteri])

Bankada Kalan Yüksek Riskli =
    CALCULATE(COUNTROWS(churn_skorlu), churn_skorlu[RiskGrubu] = "Yüksek Risk", churn_skorlu[Ayrildi] = 0)

Riskteki Bakiye =
    CALCULATE(SUM(churn_skorlu[Bakiye]), churn_skorlu[RiskGrubu] = "Yüksek Risk", churn_skorlu[Ayrildi] = 0)

Yakalama Oranı =
    DIVIDE(CALCULATE([Ayrılan Müşteri], churn_skorlu[RiskGrubu] = "Yüksek Risk"), [Ayrılan Müşteri])

Korunan Bakiye = [Riskteki Bakiye] * SELECTEDVALUE('Başarı oranı'[Başarı oranı], 20) / 100
```

### Power BI dosyasını açarken
- `powerbi/Banka_Musteri_Kaybi.pbix`, `data/churn_skorlu.csv` ve `data/ozellik_onemi.csv` dosyalarını kullanır. Tema: `powerbi/Tema_MaviMercan.json`. PDF çıktısı: `powerbi/Banka_Musteri_Kaybi.pdf`.
- CSV dosyalarında ondalık ayırıcı **noktadır**. Türkçe yerel ayarlı Power BI'da veriyi yeniden içe aktarırken sayı sütunlarının (Bakiye, TahminiMaas, AyrilmaOlasiligi, Onem) yerel ayarını **İngilizce (ABD)** seçin; aksi halde ondalık nokta binlik ayracı sanılır ve değerler yanlış okunur.

## Veri
- Kaynak: Kaggle, *Bank Customer Churn* (`Customer-Churn-Records.csv`, halka açık veri seti). 10.000 müşteri, 18 değişken. Ham dosya depoda yoktur; kullanım koşulları için Kaggle sayfasına bakınız.
- `data/churn_skorlu.csv`, veri setinin işlenmiş hâlidir (gruplar ve model skorları eklenmiş, soyad ve satır numarası çıkarılmış). Sütun açıklamaları `data/README.md` içindedir.
- Genel kayıp oranı: **%20,4** (2.038 müşteri).
- Veri kalitesi: eksik değer 0, tekrar eden satır 0.

## Yöntem
1. Veri kalite kontrolü ve özellik türetme (yaş, bakiye, kredi skoru grupları)
2. Keşifsel analiz ve riskli segmentlerin belirlenmesi
3. SQL ile aynı soruların cevaplanması (GROUP BY, CASE WHEN, HAVING, CTE, pencere fonksiyonları)
4. Veri sızıntısı kontrolü (`Complain` sütunu)
5. Üç modelin karşılaştırılması (Lojistik Regresyon, Random Forest, Gradient Boosting), 5 katlı çapraz doğrulama
6. Özellik önemi (permütasyon yöntemi) ve iş etkisi (kazanç eğrisi)
7. Müşteri bazlı risk skoru ve Power BI dashboard

## Önemli bulgular
- **Ülke:** en yüksek kayıp **Almanya** grubunda (%32,4, n=2.509); en düşük kayıp **Fransa** grubunda (%16,2, n=5.014).
- **Yaş grubu:** en yüksek kayıp **51-60** grubunda (%56,2, n=797); en düşük kayıp **18-30** grubunda (%7,5, n=1.968).
  - Kayıp yaşla birlikte artıyor, ancak en yaşlı grupta (60+) kayıp oranı daha düşük: %24,8.
- **Ürün sayısı:** en yüksek kayıp **3 ürün** grubunda (%82,7, n=266); en düşük kayıp **2 ürün** grubunda (%7,6, n=4.590).
  - Çok küçük gruplar (n < 100), yüzdeleri güvenilir değildir: 4 ürün: %100,0 (n=60).
- **Aktiflik durumu:** en yüksek kayıp **Pasif üye** grubunda (%26,9, n=4.849); en düşük kayıp **Aktif üye** grubunda (%14,3, n=5.151).
- **Cinsiyet:** en yüksek kayıp **Kadın** grubunda (%25,1, n=4.543); en düşük kayıp **Erkek** grubunda (%16,5, n=5.457).
- **Bakiye grubu:** en yüksek kayıp **3) 100-150 bin** grubunda (%25,8, n=3.830); en düşük kayıp **1) Bakiyesiz** grubunda (%13,8, n=3.617).
- **En riskli segmentler** (ülke × yaş × aktiflik, n ≥ 100):

| Segment | Müşteri | Kayıp oranı |
|---|---|---|
| Almanya · 51-60 yaş · Pasif üye | 131 | %88,5 |
| Fransa · 51-60 yaş · Pasif üye | 142 | %83,8 |
| Almanya · 41-50 yaş · Pasif üye | 370 | %55,9 |
| Almanya · 51-60 yaş · Aktif üye | 112 | %47,3 |
| Almanya · 41-50 yaş · Aktif üye | 308 | %40,3 |

- **Bakiye:** ayrılan müşteriler toplam bakiyenin %24,3'ini taşıyordu.
- **Dikkat (karıştırıcı etki):** Almanya müşterilerinin hiçbiri bakiyesiz değil; bu yüzden bakiye grupları arasındaki fark kısmen ülke farkını yansıtıyor. Aynı ülke içinde karşılaştırınca: Fransa: bakiyesi olanlarda kayıp %18,3, bakiyesizlerde %13,9; İspanya: bakiyesi olanlarda kayıp %19,6, bakiyesizlerde %13,6.

## Veri sızıntısı uyarısı
`Complain` sütunu hedef değişkenle neredeyse özdeş (korelasyon 0.996; şikayet edenlerde kayıp %99,5, etmeyenlerde %0,1). Modelde kullanılırsa başarı yapay olarak şişer, bu yüzden **modelden çıkarıldı**.

## Model sonuçları
| Model | CV ROC-AUC | Test ROC-AUC | Test PR-AUC |
|---|---|---|---|
| Lojistik Regresyon | 0.829 ± 0.008 | 0.848 | 0.630 |
| Random Forest | 0.857 ± 0.007 | 0.870 | 0.711 |
| Gradient Boosting ✅ | 0.859 ± 0.007 | 0.875 | 0.725 |

Seçilen model **Gradient Boosting**. Müşteriler tahmin edilen kayıp olasılığına göre sıralandığında:
- En riskli %20'lik dilimdeki müşterilerin **%64,2**'i gerçekten ayrıldı (genel oran %20,4).
- Bu dilim, tüm ayrılanların **%63,0**'ini yakaladı; rastgele seçime göre **3,1 kat** daha verimli.
- En önemli üç özellik: **Ürün sayısı**, **Yaş**, **Bakiye**.
- Modelin başarısına anlamlı katkı yapmayan değişkenler (permütasyon önemi ≈ 0): Kredi skoru, Kazanılan puan, Kart türü, Müşteri süresi (yıl), Kredi kartı var mı, Memnuniyet puanı, Tahmini maaş.

Risk gruplarında gerçekleşen kayıp oranı (çapraz doğrulamalı skorlarla):

| Risk grubu | Müşteri | Gerçekleşen kayıp oranı |
|---|---|---|
| Düşük Risk | 5.000 | %4,4 |
| Orta Risk | 3.000 | %18,5 |
| Yüksek Risk | 2.000 | %63,3 |

## İş önerileri (test edilmesi gereken hipotezler)
1. **Almanya** müşterilerinde kayıp belirgin yüksek: hizmet kalitesi, fiyatlama ve rakip tekliflerini inceleyen bir neden analizi yapılmalı.
2. **51-60 yaş grubu** için elde tutma programı (kişisel temsilci, uzun vadeli ürünler) tasarlanmalı.
3. **Pasif üye** müşteriler için yeniden aktivasyon kampanyası yapılmalı.
4. Ürün sayısı ile kayıp arasındaki ilişki doğrusal değil: en düşük kayıp **2 ürün** grubunda (%7,6), en yüksek **3 ürün** grubunda (%82,7). Çapraz satış kararları bu desene göre ele alınmalı.
5. Model skoruna göre en riskli %20'lik gruba öncelikli ve proaktif iletişim yapılmalı; bu grup ayrılanların yaklaşık %63'ini kapsıyor.

## Grafikler
![Kayıp oranı: boyutlara göre](figures/01_kayip_orani_boyutlar.png)

![Ülke × yaş ısı haritası](figures/02_isi_haritasi_ulke_yas.png)

![ROC eğrisi](figures/03_roc_egrisi.png)

![Kazanç eğrisi](figures/04_kazanc_egrisi.png)

![Özellik önemi](figures/05_ozellik_onemi.png)

![Risk grupları](figures/06_risk_gruplari.png)

## Sınırlamalar
- Bulgular **ilişkileri** gösterir, nedensellik kanıtı değildir.
- Veri seti halka açık ve eğitim amaçlıdır; gerçek bir bankanın iş kararlarında doğrudan kullanılamaz.
- Ülke ve cinsiyet gibi hassas niteliklerle kurulan bir modelin gerçek kullanımında adil kullanım (fairness) incelemesi ve mevzuat uyumu gerekir.
- 100 müşteriden küçük gruplar yorumlanmadı.

## Repo yapısı
```
├── README.md
├── Banka_Musteri_Kaybi_Analizi.ipynb   # tüm analiz, SQL ve model (çıktılarıyla birlikte)
├── requirements.txt                    # gerekli Python paketleri
├── sql/
│   └── churn_sorgulari.sql             # SQL sorguları (SQLite)
├── data/                               # model skorlu müşteri tablosu ve diğer çıktılar
├── figures/                            # grafikler
├── images/                             # dashboard görüntüleri
└── powerbi/                            # .pbix, PDF ve tema dosyası
```

## Nasıl çalıştırılır
**Google Colab (önerilen)**
1. Veriyi Kaggle'dan indir: *Bank Customer Churn* (`Customer-Churn-Records.csv`).
2. `Banka_Musteri_Kaybi_Analizi.ipynb` dosyasını Colab'da aç, **Çalışma zamanı → Tümünü çalıştır** de.
3. Dosya istendiğinde CSV'yi yükle. Çıktılar `proje_ciktilari.zip` içinde iner.

**Yerel bilgisayar:** `pip install -r requirements.txt` komutundan sonra CSV'yi not defterinin yanına koyup Jupyter'da aç.

> Sonuçlar `scikit-learn 1.8.0` ile üretilmiştir (`random_state=42`). Farklı bir sürümde üçüncü ondalıkta küçük farklar görülebilir; birebir aynı sonuç için `pip install scikit-learn==1.8.0` kullan.

## Araçlar
Python (pandas, NumPy, scikit-learn, Matplotlib) · SQL (SQLite) · Power BI (DAX) · Google Colab
