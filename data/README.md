# Veri dosyaları

Bu klasördeki dosyalar not defterinin çıktılarıdır (UTF-8, ondalık ayırıcı **nokta**). Ham Kaggle dosyası depoda yoktur; `churn_skorlu.csv` onun işlenmiş hâlidir (soyad ve satır numarası çıkarılmıştır).

## `churn_skorlu.csv` (10.000 satır, 22 sütun): Power BI panosunun veri kaynağı

| Sütun | Açıklama |
|---|---|
| MusteriNo | Müşteri numarası (veri setindeki `CustomerId`) |
| Ulke | Fransa / Almanya / İspanya |
| Cinsiyet | Kadın / Erkek |
| Yas, YasGrubu | Yaş ve yaş grubu (18-30, 31-40, 41-50, 51-60, 60+) |
| KrediSkoru, KrediSkoruGrubu | Kredi skoru (350-850) ve grubu (numaralı etiketler grupların sıralı görünmesini sağlar) |
| MusteriSuresiYil | Müşteri olma süresi, yıl (0-10) |
| Bakiye, BakiyeGrubu | Hesap bakiyesi ve grubu (Bakiyesiz, 0-100 bin, 100-150 bin, 150 bin+) |
| UrunSayisi | Bankadan kullandığı ürün sayısı (1-4) |
| KrediKartiVar | Evet / Hayır |
| AktiflikDurumu | Aktif / Pasif üye |
| TahminiMaas | Tahmini yıllık maaş |
| KartTuru | DIAMOND, GOLD, PLATINUM, SILVER |
| MemnuniyetPuani | Memnuniyet puanı (1-5) |
| KazanilanPuan | Kart kullanımıyla kazanılan puan |
| Sikayet | Şikayet kaydı var mı (Evet / Hayır). **Modelde kullanılmadı**: hedefle neredeyse özdeş (veri sızıntısı) |
| Ayrildi | Hedef değişken: 1 = bankadan ayrıldı, 0 = devam ediyor |
| AyrilmaDurumu | Ayrıldı / Devam Ediyor |
| AyrilmaOlasiligi | Modelin tahmin ettiği ayrılma olasılığı. Çapraz doğrulamalıdır: her müşteri için model o müşteriyi görmeden eğitilmiştir |
| RiskGrubu | Yüksek Risk (olasılıkta en yüksek %20), Orta Risk (sonraki %30), Düşük Risk (kalan %50) |

## Diğer dosyalar

| Dosya | İçerik |
|---|---|
| `ozellik_onemi.csv` | Permütasyon önemi: özellik karıştırıldığında ROC-AUC'nin ne kadar düştüğü (`Onem`) ve standart sapması (`Std`) |
| `segment_tablosu.csv` | Ülke × yaş grubu × aktiflik segmentleri için müşteri sayısı, ayrılan sayısı ve kayıp oranı (n ≥ 100) |
| `model_ozeti.csv` | Üç modelin 5 katlı çapraz doğrulama ve test ROC-AUC / PR-AUC sonuçları |
