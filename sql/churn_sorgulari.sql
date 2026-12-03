-- Banka Müşteri Kaybı: SQL sorguları (SQLite)
--
-- Tablo: musteriler  (Customer-Churn-Records.csv içeriği; not defterinde pandas ile bellekteki
--                     SQLite veritabanına yazılır, bkz. not defteri bölüm 5)
-- Kullanılan sütunlar:
--   Geography       ülke
--   Age             yaş
--   IsActiveMember  1 = aktif üye, 0 = pasif üye
--   NumOfProducts   bankadan kullandığı ürün sayısı
--   Balance         hesap bakiyesi
--   Exited          1 = bankadan ayrıldı, 0 = devam ediyor
-- Gösterilen SQL yapıları: GROUP BY, CASE WHEN, HAVING, CTE (WITH), pencere fonksiyonları (RANK, SUM OVER)

-- 1) Ülke bazında kayıp oranı
SELECT Geography                        AS ulke,
       COUNT(*)                         AS musteri,
       SUM(Exited)                      AS ayrilan,
       ROUND(100.0 * AVG(Exited), 1)    AS kayip_orani
FROM musteriler
GROUP BY Geography
ORDER BY kayip_orani DESC;

-- 2) Yaş grubu x aktiflik: en riskli 10 kombinasyon (CASE WHEN + HAVING)
SELECT CASE WHEN Age < 31 THEN '18-30' WHEN Age < 41 THEN '31-40'
            WHEN Age < 51 THEN '41-50' WHEN Age < 61 THEN '51-60' ELSE '60+' END AS yas_grubu,
       CASE WHEN IsActiveMember = 1 THEN 'Aktif' ELSE 'Pasif' END                  AS aktiflik,
       COUNT(*)                                                                     AS musteri,
       ROUND(100.0 * AVG(Exited), 1)                                                AS kayip_orani
FROM musteriler
GROUP BY yas_grubu, aktiflik
HAVING COUNT(*) >= 100
ORDER BY kayip_orani DESC
LIMIT 10;

-- 3) Ülke x ürün sayısı: risk sıralaması (CTE + RANK penceresi)
WITH segment AS (
    SELECT Geography AS ulke, NumOfProducts AS urun_sayisi,
           COUNT(*) AS musteri, AVG(Exited) AS oran
    FROM musteriler
    GROUP BY Geography, NumOfProducts
    HAVING COUNT(*) >= 50
)
SELECT ulke, urun_sayisi, musteri,
       ROUND(100.0 * oran, 1)              AS kayip_orani,
       RANK() OVER (ORDER BY oran DESC)    AS risk_sirasi
FROM segment
ORDER BY risk_sirasi
LIMIT 10;

-- 4) Ayrılan müşterilerin bakiyesi (risk altındaki bakiye) ve ülkelerin payı
SELECT Geography AS ulke,
       ROUND(SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END), 0) AS ayrilan_bakiye,
       ROUND(100.0 * SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END)
             / SUM(SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END)) OVER (), 1) AS pay_yuzde
FROM musteriler
GROUP BY Geography
ORDER BY ayrilan_bakiye DESC;
