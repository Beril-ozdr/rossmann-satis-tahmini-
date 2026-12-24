-- genel_ozet
SELECT COUNT(*) AS satir, COUNT(DISTINCT Store) AS magaza, ROUND(AVG(Sales),1) AS ort_satis, MIN(Date) AS ilk_tarih, MAX(Date) AS son_tarih
FROM train WHERE Open = 1 AND Sales > 0;

-- promosyon_etkisi_hafta_ici
SELECT Promo, COUNT(*) AS gun_sayisi, ROUND(AVG(Sales),1) AS ort_satis
FROM train WHERE Open = 1 AND Sales > 0 AND DayOfWeek <= 5 GROUP BY Promo;

-- magaza_tipi
SELECT s.StoreType, COUNT(DISTINCT t.Store) AS magaza, ROUND(AVG(t.Sales),1) AS ort_satis
FROM train t JOIN store s ON s.Store = t.Store
WHERE t.Open = 1 AND t.Sales > 0 GROUP BY s.StoreType ORDER BY ort_satis DESC;

-- aylik_satis
SELECT substr(Date,1,7) AS ay, SUM(Sales) AS toplam_satis, COUNT(DISTINCT Store) AS magaza
FROM train WHERE Open = 1 GROUP BY ay ORDER BY ay;

-- en_yuksek_10_magaza
SELECT Store, ROUND(AVG(Sales),1) AS ort_satis
FROM train WHERE Open = 1 AND Sales > 0 GROUP BY Store ORDER BY ort_satis DESC LIMIT 10;
