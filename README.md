
# Rossmann Mağaza Satış Tahmini ve Güvenlik Stoku Önerisi

Rossmann mağazalarının günlük satışlarını SQL ve zaman serisi yöntemleriyle tahmin eden, promosyon ve tatil etkisini istatistiksel olarak ölçen ve tahmin aralığından güvenlik stoku miktarı öneren bir veri analizi projesi.

## Amaç

Mağazalarda **stok tükenmesi** (kaçan satış) ve **fire** (fazla stok maliyeti) sorunlarını azaltmak. Bunun için:

1. Günlük satışları basit yöntemlere göre daha doğru tahmin etmek,
2. Promosyon ve tatil günlerinin satışa etkisini istatistiksel olarak ölçmek,
3. Tahmin aralığına dayanarak her mağaza için güvenlik stoku miktarı önermek.

## Veri Seti

[Kaggle - Rossmann Store Sales](https://www.kaggle.com/c/rossmann-store-sales)

| Dosya | İçerik |
|---|---|
| `train.csv` | Mağazaların günlük satışları (2013-01-01 / 2015-07-31) |
| `store.csv` | Mağaza bilgileri (tür, ürün çeşidi, rakip mesafesi, uzun dönem promosyon) |
| `test.csv` | Tahmin edilecek dönem (satış bilgisi yok) |

> Ham veri dosyaları bu depoda yer almaz. Kaggle bağlantısından indirilebilir.

## Proje Aşamaları

- [x] Veri temizleme (`notebooks/01_veri_temizleme.ipynb`)
- [x] Keşifsel analiz, görselleştirme ve modelleme (`notebooks/02_modelleme.ipynb`)
- [x] SQL ile analiz (`notebooks/03_sql_analizi.ipynb`)
- [x] Promosyon ve tatil etkisinin istatistiksel testi (`notebooks/04_promosyon_tatil_testi.ipynb`)
- [x] Referans tahmin ve güvenlik stoku (`notebooks/05_guvenlik_stoku.ipynb`)
- [x] Rapor (`rapor/`) ve sunum (`sunum/`)

## Model Sonuçları

Test dönemi: son 6 hafta (20 Haziran - 31 Temmuz 2015).

| Yöntem | R² | MAE | RMSE | MAPE |
|---|---|---|---|---|
| XGBoost | 0,869 | 791 | 1.106 | %12,50 |
| Rastgele Orman | 0,859 | 771 | 1.147 | %11,47 |
| Karar Ağacı | 0,820 | 872 | 1.297 | %12,88 |
| Çoklu Doğrusal Regresyon | 0,218 | 1.993 | 2.701 | %34,04 |

**Basit referansla karşılaştırma:** Mağaza, haftanın günü ve promosyona göre alınan geçmiş ortalama, testte R² 0,868, MAE 744 ve MAPE %10,79 verdi. Yani MAE ve MAPE açısından dört modelden de iyi. Modellerin bu referansı geçmesi için parametre ayarı ve yeni özellikler gerekiyor.

![Gerçek ve tahmin edilen satış](outputs/grafikler/7_tahmin.png)

## Promosyon ve Tatil Etkisi

Her mağaza kendisiyle karşılaştırıldı (hafta içi günler, eşleştirilmiş test).

| Etki | Ortalama fark | %95 güven aralığı | Yorum |
|---|---|---|---|
| Promosyon | %39,9 | %39,2 - %40,7 | Güçlü ve anlamlı |
| Okul tatili | %0,6 | %0,3 - %0,9 | Anlamlı ama çok küçük |
| Resmî tatilde açık olma (156 mağaza) | %-7,6 | %-12,9 - %-2,3 | Belirsiz: iki test farklı sonuç veriyor |

Bu sonuçlar gözlemsel veriye dayanır; tek başına neden-sonuç kanıtı değildir.

## Güvenlik Stoku Önerisi

Testten önceki 6 haftadaki tahmin hatalarının mağaza bazında %95'lik dilimi güvenlik payı olarak kullanıldı. Test döneminde günlerin **%96,6**'sında satış, tahmin + güvenlik payının altında kaldı (paysız: %54,2). Medyan pay, günlük tahminin %24,3'üdür.

Veride ürün adedi olmadığı için öneri **satış tutarı** cinsindendir. Fire ve stok maliyeti verisi olmadığından maliyet etkisi ölçülmemiştir. Mağaza bazında sonuçlar: `outputs/guvenlik_stoku_onerisi.csv`

## Aşama 1: Veri Temizleme Özeti

Her temizlik kararı ve etkilediği satır sayısı `outputs/temizlik_ozeti.csv` dosyasında yer alır.

| Sorun | Etkilenen | Karar |
|---|---|---|
| Mağaza açık görünüyor ama satış 0 | 54 satır | Silindi |
| Mağaza kapalı günler | 172.817 satır | Modelleme tablosundan çıkarıldı |
| 2014 Temmuz-Aralık kaydı olmayan mağaza | 180 mağaza | Doldurulmadı, raporlandı |
| Aykırı satış değerleri | 1.113 satır | Silinmedi, işaretlendi |
| Rekabet mesafesi eksik | 3 mağaza | Medyanla dolduruldu |
| Rakip açılış tarihi hatalı veya boş | 355 mağaza | Uydurma tarih yazılmadı, işaretlendi |

Temizlik sonrası: **1.115 mağaza, 844.338 satır, eksik değer yok.**

## Klasör Yapısı

```
notebooks/   Her aşama için not defteri
sql/         SQL sorguları
outputs/     Özet tablolar ve grafikler
rapor/       Proje raporu
sunum/       Proje sunumu
```

## Çalıştırma

1. `pip install -r requirements.txt`
2. Kaggle'dan `train.csv`, `store.csv`, `test.csv` dosyalarını indirin.
3. `01` numaralı not defteri için dosyaları `notebooks/ham/` klasörüne, `02`-`05` için `notebooks/` klasörüne koyun.

## Hazırlayan

Beril Özdizdar - Manisa Celal Bayar Üniversitesi, Büyük Veri Analistliği
