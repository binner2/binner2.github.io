# Test Script Dokümantasyonu

## 📋 İçindekiler

1. [Genel Bakış](#genel-bakış)
2. [Kurulum ve Hazırlık](#kurulum-ve-hazırlık)
3. [Temel Kullanım](#temel-kullanım)
4. [Test Kategorileri](#test-kategorileri)
5. [Komut Satırı Parametreleri](#komut-satırı-parametreleri)
6. [Test Senaryoları](#test-senaryoları)
7. [Çıktı Analizi](#çıktı-analizi)
8. [Troubleshooting](#troubleshooting)

---

## 🎯 Genel Bakış

`test_all_models.sh` script'i, istatistiksel veri üretim sisteminin kapsamlı bir şekilde test edilmesi için geliştirilmiştir. Script, **14 farklı test kategorisi** ve **100'den fazla test senaryosu** içerir.

### Test Kapsamı

- ✅ 8 farklı istatistiksel dağılım modeli
- ✅ Parametre varyasyonları (100+ kombinasyon)
- ✅ Edge cases (uç durumlar)
- ✅ Performans testleri
- ✅ Gerçek dünya senaryoları
- ✅ Dosya I/O işlemleri
- ✅ Hata durumu testleri

### Özellikler

- 🎨 **Renkli Çıktı**: Kolay takip için ANSI renk kodları
- ⚡ **Hızlı Mod**: Kısa sürede temel testler
- 📊 **Detaylı Raporlama**: Test başarı istatistikleri
- 🔄 **Tekrarlanabilirlik**: Seed kontrolü ile aynı sonuçlar
- 📁 **Organize Çıktı**: Tüm test dosyaları tek klasörde

---

## 🛠️ Kurulum ve Hazırlık

### Gereksinimler

```bash
# C++ derleyici (GCC veya Clang)
g++ --version   # GCC 5.0 veya üzeri
# veya
clang++ --version  # Clang 3.4 veya üzeri

# Bash shell
bash --version  # 4.0 veya üzeri
```

### İlk Kurulum

1. **Script'e çalıştırma izni verin:**
```bash
chmod +x test_all_models.sh
```

2. **Kaynak kodu derleyin:**
```bash
g++ -std=c++14 -O3 -o generate_data generate_data.cpp
```

3. **Script'i çalıştırın:**
```bash
./test_all_models.sh
```

---

## 💻 Temel Kullanım

### Hızlı Başlangıç

```bash
# En basit kullanım (mevcut binary ile)
./test_all_models.sh

# Derleme ile birlikte
./test_all_models.sh --compile

# Hızlı test (az veri)
./test_all_models.sh --quick

# Detaylı çıktı
./test_all_models.sh --verbose

# Kombinasyon
./test_all_models.sh --compile --quick --verbose
```

### Örnek Çıktı

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
İSTATİSTİKSEL VERİ ÜRETİM SİSTEMİ - KAPSAMLI TEST
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Test Konfigürasyonu:
  Derleme: Hayır
  Detaylı: Hayır
  Hızlı Mod: Hayır
  Çıktı Klasörü: test_output

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
TEST 1: YARDIM MESAJI VE TEMEL KULLANIM
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[TEST 1] Yardım mesajı (--help)
✓ Yardım parametresi
...
```

---

## 📊 Test Kategorileri

### Test 1: Yardım Mesajı ve Temel Kullanım
**Amaç**: Programın temel komut satırı arayüzünü test eder

**Test Edilen Durumlar:**
- ✅ `--help` parametresi
- ✅ `-h` kısa parametresi
- ✅ Parametresiz çalıştırma (hata kontrolü)
- ✅ Geçersiz model adı (hata kontrolü)

**Örnek:**
```bash
# Manuel test
./generate_data --help
./generate_data  # Hata beklenir
./generate_data --model invalid_model  # Hata beklenir
```

---

### Test 2: Normal Dağılım Testleri
**Amaç**: Normal (Gaussian) dağılımın farklı parametrelerle doğru çalışmasını test eder

**Test Senaryoları:**

| Test Adı | Parametreler | Kullanım Örneği | Açıklama |
|----------|--------------|-----------------|----------|
| Standart Normal | μ=0, σ=1 | İstatistik teorisi | Z-skorları |
| IQ Dağılımı | μ=100, σ=15 | Gerçek dünya | İnsan zekası |
| Negatif Ortalama | μ=-50, σ=10 | Sıcaklık vb. | Negatif değerler |
| Büyük Std Sapma | μ=0, σ=1000 | Varyans analizi | Geniş dağılım |
| Küçük Std Sapma | μ=50, σ=0.01 | Hassas ölçümler | Dar dağılım |
| Seed Kontrolü | seed=42 | Tekrarlanabilirlik | Aynı sonuçlar |

**Detaylı Örnek:**
```bash
# IQ dağılımı simülasyonu
./generate_data --model normal 100 15 --count 5000 --output iq_scores.txt

# Çıktı analizi (Python ile)
python3 << EOF
import numpy as np
import matplotlib.pyplot as plt

data = np.loadtxt('iq_scores.txt')
print(f"Ortalama: {np.mean(data):.2f} (Beklenen: 100)")
print(f"Std Sapma: {np.std(data):.2f} (Beklenen: 15)")

plt.hist(data, bins=50, density=True, alpha=0.7)
plt.title('IQ Dağılımı')
plt.xlabel('IQ Skoru')
plt.ylabel('Olasılık Yoğunluğu')
plt.savefig('iq_distribution.png')
EOF
```

---

### Test 3: Uniform Dağılım Testleri
**Amaç**: Uniform dağılımın farklı aralıklarda düzgün çalışmasını test eder

**Test Senaryoları:**

| Aralık | Kullanım Alanı | Örnek Uygulama |
|--------|----------------|----------------|
| [0, 1] | Standart uniform | Rastgele sayı üretimi |
| [0, 100] | Yüzdelik değerler | Sınav puanları |
| [-50, 50] | Simetrik aralık | Sıcaklık sapmaları |
| [0.5, 0.9] | Ondalıklı aralık | Olasılık değerleri |
| [-1000, 1000] | Geniş aralık | Finansal veri |

**Pratik Örnek - Zar Simülasyonu:**
```bash
#!/bin/bash
# 6 yüzlü zar simülasyonu
./generate_data --model uniform 1 6 --count 60000 --output dice_rolls.txt

# Her yüzün kaç kere geldiğini say
python3 << 'EOF'
import numpy as np
data = np.loadtxt('dice_rolls.txt')
data_rounded = np.round(data)

for face in range(1, 7):
    count = np.sum(data_rounded == face)
    percentage = (count / len(data)) * 100
    print(f"Yüz {face}: {count:5d} kez ({percentage:.2f}%)")

expected = 100/6
print(f"\nBeklenen: {expected:.2f}% her yüz için")
EOF
```

**Beklenen Çıktı:**
```
Yüz 1:  9987 kez (16.65%)
Yüz 2: 10034 kez (16.72%)
Yüz 3:  9956 kez (16.59%)
...
Beklenen: 16.67% her yüz için
```

---

### Test 4: Exponential Dağılım Testleri
**Amaç**: Exponential dağılımın farklı lambda değerleriyle doğru çalışmasını test eder

**Lambda (λ) Değerleri ve Anlamları:**

| λ | Ortalama Bekleme | Kullanım Alanı |
|---|------------------|----------------|
| 0.01 | 100 birim | Uzun ömürlü sistemler |
| 0.5 | 2 birim | Orta süreli olaylar |
| 1.0 | 1 birim | Standart Poisson süreci |
| 2.0 | 0.5 birim | Hızlı olaylar |
| 10.0 | 0.1 birim | Çok sık olaylar |

**Gerçek Dünya Örneği - Müşteri Hizmetleri:**
```bash
# Müşteri hizmetleri çağrı merkezi
# Ortalama her 3 dakikada bir çağrı geliyor
# λ = 1/3 = 0.333

./generate_data --model exponential 0.333 --count 1000 --output call_intervals.txt

# Analiz
python3 << 'EOF'
import numpy as np
data = np.loadtxt('call_intervals.txt')

print("=== Çağrı Aralıkları İstatistikleri ===")
print(f"Ortalama bekleme: {np.mean(data):.2f} dakika")
print(f"Medyan bekleme: {np.median(data):.2f} dakika")
print(f"En uzun bekleme: {np.max(data):.2f} dakika")

# 5 dakikadan uzun beklemelerin yüzdesi
long_waits = np.sum(data > 5) / len(data) * 100
print(f"5+ dakika bekleyen: {long_waits:.1f}%")
EOF
```

---

### Test 5: Poisson Dağılım Testleri
**Amaç**: Belirli zaman/alan birimindeki olay sayısını modellemek

**Lambda Değerleri ve Uygulamalar:**

| λ | Yorumlama | Gerçek Örnek |
|---|-----------|--------------|
| 0.5 | Nadir olaylar | Saatte 0.5 kaza |
| 1.0 | Düşük frekans | Dakikada 1 çağrı |
| 5.0 | Orta frekans | Saatte 5 müşteri |
| 10.0 | Yüksek frekans | Günde 10 sipariş |
| 25.0 | Çok yüksek | Saatte 25 ziyaretçi |

**Web Sitesi Trafik Analizi:**
```bash
#!/bin/bash
# Web sitesi saatlik ziyaretçi sayısı simülasyonu
# Ortalama: 15 ziyaretçi/saat

./generate_data --model poisson 15 --count 720 --output web_traffic.txt
# 720 saat = 30 gün

python3 << 'EOF'
import numpy as np
import matplotlib.pyplot as plt

data = np.loadtxt('web_traffic.txt').astype(int)

print("=== 30 Günlük Web Trafik İstatistikleri ===")
print(f"Saatlik ortalama: {np.mean(data):.2f} ziyaretçi")
print(f"En yoğun saat: {np.max(data)} ziyaretçi")
print(f"En sakin saat: {np.min(data)} ziyaretçi")
print(f"Günlük toplam ortalama: {np.mean(data)*24:.0f} ziyaretçi")

# Histogram
plt.figure(figsize=(10, 6))
plt.hist(data, bins=range(int(min(data)), int(max(data))+2),
         alpha=0.7, edgecolor='black')
plt.axvline(15, color='red', linestyle='--', label='Beklenen (λ=15)')
plt.xlabel('Saatlik Ziyaretçi Sayısı')
plt.ylabel('Frekans (Saat Sayısı)')
plt.title('Web Sitesi Saatlik Trafik Dağılımı')
plt.legend()
plt.grid(True, alpha=0.3)
plt.savefig('web_traffic_histogram.png')
print("\nHistogram kaydedildi: web_traffic_histogram.png")
EOF
```

---

### Test 6: Binomial Dağılım Testleri
**Amaç**: n bağımsız denemede k başarı sayısını modellemek

**Test Senaryoları:**

| n | p | Uygulama | Yorumlama |
|---|---|----------|-----------|
| 10 | 0.5 | Madeni para | 10 atışta tura sayısı |
| 20 | 0.3 | Pazarlama | 20 müşteriden alım yapan |
| 100 | 0.1 | Kalite kontrol | 100 üründe kusurlu sayısı |
| 5 | 0.9 | Yüksek başarı | 5 denemede başarı |
| 50 | 0.5 | A/B testi | 50 kullanıcıda dönüşüm |

**A/B Test Simülasyonu:**
```bash
#!/bin/bash
# A/B test simülasyonu
# Kontrol Grubu: n=1000, p=0.05 (5% dönüşüm)
# Test Grubu: n=1000, p=0.07 (7% dönüşüm)

echo "=== A/B Test Simülasyonu ==="
echo ""

# 100 günlük simülasyon
echo "Kontrol grubu verileri üretiliyor..."
./generate_data --model binomial 1000 0.05 --count 100 \
    --output ab_test_control.txt --seed 42 > /dev/null

echo "Test grubu verileri üretiliyor..."
./generate_data --model binomial 1000 0.07 --count 100 \
    --output ab_test_treatment.txt --seed 43 > /dev/null

# Analiz
python3 << 'EOF'
import numpy as np
from scipy import stats

control = np.loadtxt('ab_test_control.txt')
treatment = np.loadtxt('ab_test_treatment.txt')

print("=== Sonuçlar ===")
print(f"Kontrol Grubu:")
print(f"  Ortalama dönüşüm: {np.mean(control):.2f}/1000 ({np.mean(control)/10:.2f}%)")
print(f"  Std sapma: {np.std(control):.2f}")

print(f"\nTest Grubu:")
print(f"  Ortalama dönüşüm: {np.mean(treatment):.2f}/1000 ({np.mean(treatment)/10:.2f}%)")
print(f"  Std sapma: {np.std(treatment):.2f}")

# İstatistiksel test
t_stat, p_value = stats.ttest_ind(treatment, control)
print(f"\n=== İstatistiksel Analiz ===")
print(f"t-istatistiği: {t_stat:.4f}")
print(f"p-değeri: {p_value:.4f}")

if p_value < 0.05:
    print("✓ Sonuç: İstatistiksel olarak ANLAMLI fark var (p < 0.05)")
else:
    print("✗ Sonuç: İstatistiksel olarak anlamlı fark YOK (p >= 0.05)")
EOF
```

---

### Test 7: Gamma Dağılım Testleri
**Amaç**: Exponential dağılımın genelleştirilmiş hali

**Parametre Kombinasyonları:**

| α (shape) | β (rate) | Özellik | Kullanım |
|-----------|----------|---------|----------|
| 1.0 | 1.0 | Exponential | Basit bekleme süreleri |
| 2.0 | 2.0 | Erlang-2 | 2 aşamalı süreç |
| 5.0 | 1.0 | Sağa çarpık | Gelir dağılımı |
| 9.0 | 0.5 | Normale yakın | Büyük α değerleri |
| 0.5 | 2.0 | Çok çarpık | Nadir olaylar |

---

### Test 8: Chi-Square Dağılım Testleri
**Amaç**: Hipotez testleri ve varyans analizinde kullanım

**Serbestlik Derecesi (k) Değerleri:**

| k | Uygulama | Test Türü |
|---|----------|-----------|
| 1 | Tek değişken | Goodness of fit |
| 2 | 2x2 tablo | Bağımsızlık testi |
| 5 | Küçük örneklem | Ki-kare testi |
| 10 | Orta örneklem | ANOVA |
| 30 | Büyük örneklem | Normale yakınsar |

---

### Test 9: Student's t-Dağılım Testleri
**Amaç**: Küçük örneklem hipotez testleri

**Serbestlik Derecesi (ν) ve Özellikleri:**

| ν | Özellik | Kuyruk Kalınlığı | Kullanım |
|---|---------|------------------|----------|
| 1 | Cauchy | Çok kalın | Aykırı değerler |
| 2 | Kalın kuyruk | Kalın | Çok küçük örneklem |
| 5 | Orta | Orta kalın | n=6 örneklem |
| 10 | Normale yakın | İnce | n=11 örneklem |
| 30+ | Normal | Çok ince | Büyük örneklem |

---

### Test 10: Performans ve Ölçeklenebilirlik
**Amaç**: Sistemin büyük veri setleriyle performansını test eder

**Test Büyüklükleri:**
- 🔹 **100,000** veri noktası: Orta ölçekli veri
- 🔹 **1,000,000** veri noktası: Büyük veri
- 🔹 Bellek kullanımı kontrolü
- 🔹 Süre ölçümü

**Not**: Hızlı modda (`--quick`) bu testler atlanır.

---

### Test 11: Uç Durumlar (Edge Cases)
**Amaç**: Sınır değerlerde programın kararlılığını test eder

**Test Edilen Durumlar:**
- ✅ Minimum veri (count=1)
- ✅ Az veri (count=10)
- ⚠️ Uniform aynı min-max (edge case)
- ⚠️ Normal sıfır std sapma (edge case)

---

### Test 12: Çoklu Model Kombinasyonları
**Amaç**: Farklı seed'ler ve modellerin birlikte çalışmasını test eder

**Test Kapsamı:**
- ✅ 5 farklı seed değeri
- ✅ 8 farklı model aynı anda
- ✅ Tutarlılık kontrolü

---

### Test 13: Gerçek Dünya Senaryoları
**Amaç**: Pratik uygulamalarda kullanım senaryolarını test eder

| Senaryo | Model | Parametreler | Açıklama |
|---------|-------|--------------|----------|
| Türk erkek boyu | Normal | μ=174, σ=7 | Antropometri |
| Türk kadın boyu | Normal | μ=161, σ=6 | Antropometri |
| Web ziyaretçi | Poisson | λ=850 | Günlük trafik |
| LED ömrü | Exponential | λ=0.00002 | 50000 saat ortalama |
| Sınav puanları | Normal | μ=65, σ=12 | Eğitim |
| Zar atışı | Uniform | [1, 6] | Oyun simülasyonu |
| Kalite kontrol | Binomial | n=100, p=0.02 | Üretim |
| Radyoaktif bozunma | Exponential | λ=0.693 | Fizik |

**Detaylı Senaryo Örneği:**
```bash
#!/bin/bash
# Türkiye boy dağılımı analizi

echo "=== Türkiye Nüfusu Boy Dağılımı Analizi ==="

# Erkek boy verileri
./generate_data --model normal 174 7 --count 5000 \
    --output height_male.txt --seed 100 > /dev/null

# Kadın boy verileri
./generate_data --model normal 161 6 --count 5000 \
    --output height_female.txt --seed 101 > /dev/null

# Görselleştirme ve analiz
python3 << 'EOF'
import numpy as np
import matplotlib.pyplot as plt

male = np.loadtxt('height_male.txt')
female = np.loadtxt('height_female.txt')

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 6))

# Erkek histogram
ax1.hist(male, bins=50, alpha=0.7, color='blue', edgecolor='black')
ax1.axvline(174, color='red', linestyle='--', linewidth=2, label='Ortalama: 174cm')
ax1.set_xlabel('Boy (cm)')
ax1.set_ylabel('Frekans')
ax1.set_title('Türk Erkek Boy Dağılımı (n=5000)')
ax1.legend()
ax1.grid(True, alpha=0.3)

# Kadın histogram
ax2.hist(female, bins=50, alpha=0.7, color='pink', edgecolor='black')
ax2.axvline(161, color='red', linestyle='--', linewidth=2, label='Ortalama: 161cm')
ax2.set_xlabel('Boy (cm)')
ax2.set_ylabel('Frekans')
ax2.set_title('Türk Kadın Boy Dağılımı (n=5000)')
ax2.legend()
ax2.grid(True, alpha=0.3)

plt.tight_layout()
plt.savefig('turkey_height_distribution.png', dpi=300)
print("Görsel kaydedildi: turkey_height_distribution.png")

# İstatistikler
print("\n=== İstatistiksel Özet ===")
print(f"Erkek:")
print(f"  Ortalama: {np.mean(male):.2f} cm")
print(f"  Medyan: {np.median(male):.2f} cm")
print(f"  Std Sapma: {np.std(male):.2f} cm")
print(f"  Aralık: [{np.min(male):.1f}, {np.max(male):.1f}] cm")

print(f"\nKadın:")
print(f"  Ortalama: {np.mean(female):.2f} cm")
print(f"  Medyan: {np.median(female):.2f} cm")
print(f"  Std Sapma: {np.std(female):.2f} cm")
print(f"  Aralık: [{np.min(female):.1f}, {np.max(female):.1f}] cm")

# Boy aralıkları
print("\n=== Boy Aralıkları (Erkek) ===")
print(f"150-160 cm: {np.sum((male >= 150) & (male < 160))} kişi")
print(f"160-170 cm: {np.sum((male >= 160) & (male < 170))} kişi")
print(f"170-180 cm: {np.sum((male >= 170) & (male < 180))} kişi")
print(f"180-190 cm: {np.sum((male >= 180) & (male < 190))} kişi")
print(f"190+ cm: {np.sum(male >= 190)} kişi")
EOF
```

---

### Test 14: Özel Dosya İsimleri ve Yollar
**Amaç**: Dosya sisteminin farklı isim formatlarıyla çalışmasını test eder

**Test Edilen:**
- ✅ Çok uzun dosya adları
- ✅ Özel karakterler (-, _, .)
- ✅ Sayı içeren dosya adları
- ✅ Farklı uzantılar

---

## 🎛️ Komut Satırı Parametreleri

### Detaylı Parametre Açıklamaları

#### `--compile` / `-c`
**Kullanım:**
```bash
./test_all_models.sh --compile
```

**Açıklama:**
- C++ kaynak kodunu yeniden derler
- `g++ -std=c++14 -O3 -Wall -Wextra` ile optimize eder
- Derleme hatalarını gösterir
- Binary dosyası oluşturur: `generate_data`

**Ne Zaman Kullanılmalı:**
- ✅ İlk kurulumda
- ✅ Kaynak kod değiştikten sonra
- ✅ Farklı derleyici bayrakları denemek için
- ❌ Her test için gerekli değil

---

#### `--verbose` / `-v`
**Kullanım:**
```bash
./test_all_models.sh --verbose
```

**Açıklama:**
- Detaylı çıktı gösterir
- Her komutun tam çıktısını ekrana yazar
- Debug için kullanışlı
- Log dosyası için idealdir

**Örnek Kullanım:**
```bash
# Log dosyasına kaydet
./test_all_models.sh --verbose 2>&1 | tee test_log.txt
```

---

#### `--quick` / `-q`
**Kullanım:**
```bash
./test_all_models.sh --quick
```

**Açıklama:**
- Hızlı test modu
- Veri sayılarını azaltır:
  - SMALL: 100 (normal: 1000)
  - MEDIUM: 500 (normal: 5000)
  - LARGE: 1000 (normal: 10000)
- Performans testlerini atlar
- Hızlı validasyon için ideal

**Kullanım Senaryoları:**
- ✅ Hızlı syntax kontrolü
- ✅ CI/CD pipeline'ında
- ✅ Geliştirme sırasında
- ✅ Temel fonksiyonalite testi

---

#### `--help` / `-h`
**Kullanım:**
```bash
./test_all_models.sh --help
```

**Açıklama:**
- Yardım mesajını gösterir
- Tüm parametreleri listeler
- Örnek kullanımları gösterir
- Script'i çalıştırmaz

---

## 📈 Çıktı Analizi

### Test Raporu Formatı

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
TEST RAPORU
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Sonuçlar:
  Toplam Test: 128
  Başarılı: 125
  Başarısız: 3
  Başarı Oranı: 97%

Çıktı Dosyaları:
  Dosya Sayısı: 95
  Toplam Boyut: 42M
  Konum: test_output/

✓ TÜM TESTLER BAŞARILI!
```

### Çıktı Klasör Yapısı

```
test_output/
├── normal_standard.txt          # Standart normal dağılım
├── normal_iq.txt                # IQ dağılımı
├── uniform_01.txt               # [0,1] uniform
├── exp_lambda1.txt              # Exponential λ=1
├── poisson_lambda5.txt          # Poisson λ=5
├── binomial_fair_coin.txt       # Binomial n=10, p=0.5
├── gamma_11.txt                 # Gamma α=1, β=1
├── chisq_k5.txt                 # Chi-square k=5
├── studentt_v10.txt             # Student's t ν=10
├── scenario_height_male_tr.txt  # Gerçek senaryo: Erkek boyu
└── ...
```

### Dosya İçerik Formatı

Her dosya şu formatta:
```
value1
value2
value3
...
```

**Örnek** (`normal_standard.txt`):
```
-0.523412
1.234567
0.012345
-1.987654
...
```

---

## 🔧 Troubleshooting

### Yaygın Hatalar ve Çözümleri

#### 1. "Permission denied: ./test_all_models.sh"
**Sorun**: Script çalıştırma izni yok

**Çözüm:**
```bash
chmod +x test_all_models.sh
```

---

#### 2. "Program bulunamadı: ./generate_data"
**Sorun**: Binary dosyası derlenm emiş

**Çözüm:**
```bash
./test_all_models.sh --compile
# veya manuel derleme
g++ -std=c++14 -O3 -o generate_data generate_data.cpp
```

---

#### 3. "Derleme başarısız!"
**Sorun**: C++ derleyici hatası

**Kontrol Listesi:**
- ✅ GCC/Clang kurulu mu? `g++ --version`
- ✅ C++14 desteği var mı?
- ✅ Kaynak dosyası mevcut mu? `ls generate_data.cpp`

**Çözüm:**
```bash
# GCC kurulumu (Ubuntu/Debian)
sudo apt-get install g++

# GCC kurulumu (macOS)
xcode-select --install
```

---

#### 4. "Testler başarısız"
**Sorun**: Beklenmedik test hataları

**Debug Adımları:**
```bash
# 1. Verbose modda çalıştır
./test_all_models.sh --verbose

# 2. Tek bir model test et
./generate_data --model normal 0 1 --count 100 --output debug.txt

# 3. Çıktıyı kontrol et
head debug.txt
wc -l debug.txt
```

---

#### 5. "Bellek yetersiz"
**Sorun**: Çok büyük veri setleri

**Çözüm:**
```bash
# Hızlı mod kullan (daha az veri)
./test_all_models.sh --quick

# veya manuel olarak küçük veri setleri oluştur
./generate_data --model normal 0 1 --count 1000 --output small_data.txt
```

---

## 📊 İleri Seviye Kullanım

### Custom Test Senaryoları

```bash
#!/bin/bash
# Kendi test senaryonuzu yazın

# Örnek: Monte Carlo Pi Hesaplama
echo "=== Monte Carlo ile π Hesaplama ==="

# Uniform [0,1] x [0,1] karede noktalar
./generate_data --model uniform 0 1 --count 1000000 --output monte_x.txt
./generate_data --model uniform 0 1 --count 1000000 --output monte_y.txt

python3 << 'EOF'
import numpy as np

x = np.loadtxt('monte_x.txt')
y = np.loadtxt('monte_y.txt')

# Çember içinde kalan noktalar (x² + y² < 1)
inside_circle = np.sum(x**2 + y**2 < 1)
total_points = len(x)

# π tahmini
pi_estimate = 4 * inside_circle / total_points

print(f"Toplam nokta: {total_points}")
print(f"Çember içinde: {inside_circle}")
print(f"π tahmini: {pi_estimate:.6f}")
print(f"Gerçek π: {np.pi:.6f}")
print(f"Hata: {abs(pi_estimate - np.pi):.6f}")
EOF
```

### Paralel Test Çalıştırma

```bash
#!/bin/bash
# Paralel olarak birden fazla test

# 8 farklı modeli paralel çalıştır
(./generate_data --model normal 0 1 --count 10000 --output p1.txt &)
(./generate_data --model uniform 0 1 --count 10000 --output p2.txt &)
(./generate_data --model exponential 1 --count 10000 --output p3.txt &)
(./generate_data --model poisson 5 --count 10000 --output p4.txt &)
(./generate_data --model binomial 10 0.5 --count 10000 --output p5.txt &)
(./generate_data --model gamma 2 1 --count 10000 --output p6.txt &)
(./generate_data --model chisquare 5 --count 10000 --output p7.txt &)
(./generate_data --model studentt 10 --count 10000 --output p8.txt &)

# Tüm işlemlerin bitmesini bekle
wait

echo "Tüm testler tamamlandı!"
```

---

## 🎓 Best Practices

### 1. Düzenli Test Çalıştırma
```bash
# Her kod değişikliğinde
git commit -m "..." && ./test_all_models.sh --quick

# Haftalık tam test
./test_all_models.sh --compile > weekly_test.log 2>&1
```

### 2. Sonuçları Saklama
```bash
# Tarih damgalı klasör
DATE=$(date +%Y%m%d_%H%M%S)
./test_all_models.sh
mv test_output test_output_$DATE
```

### 3. CI/CD Entegrasyonu
```yaml
# GitHub Actions örneği
name: Statistical Model Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Run tests
        run: |
          ./test_all_models.sh --compile --quick
```

---

## 📚 Ek Kaynaklar

### Veri Analiz Araçları

**Python ile analiz:**
```python
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from scipy import stats

# Veri yükleme
data = np.loadtxt('data.txt')

# Temel istatistikler
print(pd.Series(data).describe())

# Normallik testi
statistic, pvalue = stats.normaltest(data)
print(f"Normallik testi p-değeri: {pvalue}")

# Histogram
plt.hist(data, bins=50, density=True, alpha=0.7)
plt.show()
```

**R ile analiz:**
```r
# Veri yükleme
data <- scan("data.txt")

# Özet istatistikler
summary(data)

# Normallik testi
shapiro.test(data)

# Histogram
hist(data, breaks=50, prob=TRUE)
```

---

## 📞 Destek ve Katkıda Bulunma

### Hata Bildirimi
```bash
# Hata durumunda şunları paylaşın:
# 1. Test log
./test_all_models.sh --verbose > error_log.txt 2>&1

# 2. Sistem bilgisi
uname -a
g++ --version
bash --version

# 3. Hata mesajı
cat error_log.txt
```

### Yeni Test Ekleme
```bash
# test_all_models.sh dosyasına yeni test kategorisi ekleyin:

print_header "TEST X: YENİ TEST KATEGORİSİ"

print_test "Yeni test senaryosu"
$PROGRAM --model ... --count ... --output ... > /dev/null 2>&1
check_test "Test adı" 0 $?
```

---

## 📝 Versiyon Geçmişi

### Versiyon 1.0.0 (2025-11-23)
- ✅ İlk sürüm
- ✅ 14 test kategorisi
- ✅ 100+ test senaryosu
- ✅ 8 istatistiksel model
- ✅ Renkli çıktı desteği
- ✅ Hızlı mod
- ✅ Gerçek dünya senaryoları

---

**Son Güncelleme**: 2025-11-23
**Versiyon**: 1.0.0
**Yazar**: Modern C++ Implementation
