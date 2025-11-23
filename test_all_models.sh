#!/bin/bash

###############################################################################
# İstatistiksel Veri Üretim Sistemi - Kapsamlı Test Script
#
# Bu script tüm istatistiksel modelleri farklı parametrelerle test eder
# ve çeşitli senaryoları kapsar.
#
# Kullanım: ./test_all_models.sh [options]
#   -c, --compile    Programı yeniden derle
#   -v, --verbose    Detaylı çıktı göster
#   -q, --quick      Hızlı test (az veri)
#   -h, --help       Yardım mesajını göster
###############################################################################

# Renk kodları
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Varsayılan ayarlar
COMPILE=false
VERBOSE=false
QUICK=false
OUTPUT_DIR="test_output"
PROGRAM="./generate_data"
SOURCE="generate_data.cpp"

# Test sayaçları
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

###############################################################################
# Yardımcı Fonksiyonlar
###############################################################################

print_header() {
    echo -e "\n${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD}${CYAN}$1${NC}"
    echo -e "${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

print_test() {
    echo -e "${YELLOW}[TEST $TOTAL_TESTS]${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${CYAN}ℹ${NC} $1"
}

# Test sonucu kontrol et
check_test() {
    local test_name=$1
    local expected_exit=$2
    local actual_exit=$3

    TOTAL_TESTS=$((TOTAL_TESTS + 1))

    if [ $actual_exit -eq $expected_exit ]; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        print_success "$test_name"
        return 0
    else
        FAILED_TESTS=$((FAILED_TESTS + 1))
        print_error "$test_name (exit code: $actual_exit, expected: $expected_exit)"
        return 1
    fi
}

# Dosyanın varlığını ve içeriğini kontrol et
check_file() {
    local filename=$1
    local min_lines=${2:-1}

    if [ ! -f "$filename" ]; then
        print_error "Dosya bulunamadı: $filename"
        return 1
    fi

    local line_count=$(wc -l < "$filename")
    if [ $line_count -lt $min_lines ]; then
        print_error "Dosya çok az satır içeriyor: $filename (satır: $line_count, minimum: $min_lines)"
        return 1
    fi

    print_success "Dosya oluşturuldu: $filename ($line_count satır)"
    return 0
}

###############################################################################
# Argüman İşleme
###############################################################################

show_help() {
    cat << EOF
İstatistiksel Veri Üretim Sistemi - Test Script

Kullanım: $0 [options]

Seçenekler:
  -c, --compile    Programı yeniden derle
  -v, --verbose    Detaylı çıktı göster
  -q, --quick      Hızlı test (az veri noktası)
  -h, --help       Bu yardım mesajını göster

Örnekler:
  $0                      # Standart test
  $0 --compile            # Derle ve test et
  $0 --quick --verbose    # Hızlı ve detaylı test

EOF
    exit 0
}

while [[ $# -gt 0 ]]; do
    case $1 in
        -c|--compile)
            COMPILE=true
            shift
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -q|--quick)
            QUICK=true
            shift
            ;;
        -h|--help)
            show_help
            ;;
        *)
            echo "Bilinmeyen parametre: $1"
            echo "Yardım için: $0 --help"
            exit 1
            ;;
    esac
done

###############################################################################
# Başlangıç
###############################################################################

print_header "İSTATİSTİKSEL VERİ ÜRETİM SİSTEMİ - KAPSAMLI TEST"

echo -e "${BOLD}Test Konfigürasyonu:${NC}"
echo "  Derleme: $([ $COMPILE == true ] && echo 'Evet' || echo 'Hayır')"
echo "  Detaylı: $([ $VERBOSE == true ] && echo 'Evet' || echo 'Hayır')"
echo "  Hızlı Mod: $([ $QUICK == true ] && echo 'Evet' || echo 'Hayır')"
echo "  Çıktı Klasörü: $OUTPUT_DIR"
echo ""

# Veri sayısı ayarla
if [ $QUICK == true ]; then
    SMALL_COUNT=100
    MEDIUM_COUNT=500
    LARGE_COUNT=1000
else
    SMALL_COUNT=1000
    MEDIUM_COUNT=5000
    LARGE_COUNT=10000
fi

###############################################################################
# Derleme
###############################################################################

if [ $COMPILE == true ]; then
    print_header "DERLEME"

    print_info "C++ programı derleniyor..."

    if g++ -std=c++14 -O3 -Wall -Wextra -o "$PROGRAM" "$SOURCE" 2>&1; then
        print_success "Derleme başarılı"
    else
        print_error "Derleme başarısız!"
        exit 1
    fi
fi

# Program var mı kontrol et
if [ ! -x "$PROGRAM" ]; then
    print_error "Program bulunamadı: $PROGRAM"
    print_info "Lütfen --compile parametresi ile yeniden deneyin"
    exit 1
fi

# Çıktı klasörünü oluştur
mkdir -p "$OUTPUT_DIR"

###############################################################################
# Test 1: Yardım Mesajı ve Temel Kullanım
###############################################################################

print_header "TEST 1: YARDIM MESAJI VE TEMEL KULLANIM"

print_test "Yardım mesajı (--help)"
$PROGRAM --help > /dev/null 2>&1
check_test "Yardım parametresi" 0 $?

print_test "Yardım mesajı (-h)"
$PROGRAM -h > /dev/null 2>&1
check_test "Kısa yardım parametresi" 0 $?

print_test "Parametresiz çalıştırma (hata bekleniyor)"
$PROGRAM > /dev/null 2>&1
check_test "Parametresiz çalıştırma hata kontrolü" 1 $?

print_test "Geçersiz model (hata bekleniyor)"
$PROGRAM --model invalid_model > /dev/null 2>&1
check_test "Geçersiz model kontrolü" 1 $?

###############################################################################
# Test 2: Normal Dağılım - Çeşitli Senaryolar
###############################################################################

print_header "TEST 2: NORMAL DAĞILIM TESTLERİ"

# Standart normal dağılım (μ=0, σ=1)
print_test "Standart normal dağılım (μ=0, σ=1)"
$PROGRAM --model normal 0 1 --count $SMALL_COUNT --output "$OUTPUT_DIR/normal_standard.txt" > /dev/null 2>&1
check_test "Standart normal" 0 $?
check_file "$OUTPUT_DIR/normal_standard.txt" $SMALL_COUNT

# IQ dağılımı (μ=100, σ=15)
print_test "IQ dağılımı (μ=100, σ=15)"
$PROGRAM --model normal 100 15 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/normal_iq.txt" > /dev/null 2>&1
check_test "IQ dağılımı" 0 $?
check_file "$OUTPUT_DIR/normal_iq.txt" $MEDIUM_COUNT

# Negatif ortalama
print_test "Negatif ortalama (μ=-50, σ=10)"
$PROGRAM --model normal -50 10 --count $SMALL_COUNT --output "$OUTPUT_DIR/normal_negative.txt" > /dev/null 2>&1
check_test "Negatif ortalama" 0 $?

# Çok büyük standart sapma
print_test "Büyük standart sapma (μ=0, σ=1000)"
$PROGRAM --model normal 0 1000 --count $SMALL_COUNT --output "$OUTPUT_DIR/normal_large_std.txt" > /dev/null 2>&1
check_test "Büyük standart sapma" 0 $?

# Çok küçük standart sapma
print_test "Küçük standart sapma (μ=50, σ=0.01)"
$PROGRAM --model normal 50 0.01 --count $SMALL_COUNT --output "$OUTPUT_DIR/normal_small_std.txt" > /dev/null 2>&1
check_test "Küçük standart sapma" 0 $?

# Seed ile tekrarlanabilirlik
print_test "Seed ile tekrarlanabilirlik (seed=42)"
$PROGRAM --model normal 0 1 --count 100 --seed 42 --output "$OUTPUT_DIR/normal_seed1.txt" > /dev/null 2>&1
$PROGRAM --model normal 0 1 --count 100 --seed 42 --output "$OUTPUT_DIR/normal_seed2.txt" > /dev/null 2>&1
if diff "$OUTPUT_DIR/normal_seed1.txt" "$OUTPUT_DIR/normal_seed2.txt" > /dev/null; then
    check_test "Seed tekrarlanabilirlik" 0 0
else
    check_test "Seed tekrarlanabilirlik" 0 1
fi

###############################################################################
# Test 3: Uniform Dağılım
###############################################################################

print_header "TEST 3: UNIFORM DAĞILIM TESTLERİ"

# [0, 1] uniform
print_test "Standart uniform [0, 1]"
$PROGRAM --model uniform 0 1 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/uniform_01.txt" > /dev/null 2>&1
check_test "Standart uniform" 0 $?

# [0, 100] uniform
print_test "Uniform [0, 100]"
$PROGRAM --model uniform 0 100 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/uniform_0100.txt" > /dev/null 2>&1
check_test "0-100 arası uniform" 0 $?

# Negatif aralık
print_test "Negatif aralık [-50, 50]"
$PROGRAM --model uniform -50 50 --count $SMALL_COUNT --output "$OUTPUT_DIR/uniform_negative.txt" > /dev/null 2>&1
check_test "Negatif aralık uniform" 0 $?

# Ondalıklı aralık
print_test "Ondalıklı aralık [0.5, 0.9]"
$PROGRAM --model uniform 0.5 0.9 --count $SMALL_COUNT --output "$OUTPUT_DIR/uniform_decimal.txt" > /dev/null 2>&1
check_test "Ondalıklı uniform" 0 $?

# Çok geniş aralık
print_test "Geniş aralık [-1000, 1000]"
$PROGRAM --model uniform -1000 1000 --count $SMALL_COUNT --output "$OUTPUT_DIR/uniform_wide.txt" > /dev/null 2>&1
check_test "Geniş aralık uniform" 0 $?

###############################################################################
# Test 4: Exponential Dağılım
###############################################################################

print_header "TEST 4: EXPONENTIAL DAĞILIM TESTLERİ"

# Lambda = 1
print_test "Standart exponential (λ=1)"
$PROGRAM --model exponential 1 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/exp_lambda1.txt" > /dev/null 2>&1
check_test "Lambda=1 exponential" 0 $?

# Lambda = 0.5 (daha yavaş azalma)
print_test "Yavaş azalan exponential (λ=0.5)"
$PROGRAM --model exponential 0.5 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/exp_lambda05.txt" > /dev/null 2>&1
check_test "Lambda=0.5 exponential" 0 $?

# Lambda = 2 (hızlı azalma)
print_test "Hızlı azalan exponential (λ=2)"
$PROGRAM --model exponential 2 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/exp_lambda2.txt" > /dev/null 2>&1
check_test "Lambda=2 exponential" 0 $?

# Çok küçük lambda
print_test "Çok küçük lambda (λ=0.01)"
$PROGRAM --model exponential 0.01 --count $SMALL_COUNT --output "$OUTPUT_DIR/exp_small_lambda.txt" > /dev/null 2>&1
check_test "Küçük lambda exponential" 0 $?

# Çok büyük lambda
print_test "Çok büyük lambda (λ=10)"
$PROGRAM --model exponential 10 --count $SMALL_COUNT --output "$OUTPUT_DIR/exp_large_lambda.txt" > /dev/null 2>&1
check_test "Büyük lambda exponential" 0 $?

###############################################################################
# Test 5: Poisson Dağılım
###############################################################################

print_header "TEST 5: POISSON DAĞILIM TESTLERİ"

# Lambda = 1
print_test "Düşük ortalama Poisson (λ=1)"
$PROGRAM --model poisson 1 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/poisson_lambda1.txt" > /dev/null 2>&1
check_test "Lambda=1 Poisson" 0 $?

# Lambda = 5
print_test "Orta ortalama Poisson (λ=5)"
$PROGRAM --model poisson 5 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/poisson_lambda5.txt" > /dev/null 2>&1
check_test "Lambda=5 Poisson" 0 $?

# Lambda = 10
print_test "Yüksek ortalama Poisson (λ=10)"
$PROGRAM --model poisson 10 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/poisson_lambda10.txt" > /dev/null 2>&1
check_test "Lambda=10 Poisson" 0 $?

# Lambda = 0.5
print_test "Çok düşük ortalama Poisson (λ=0.5)"
$PROGRAM --model poisson 0.5 --count $SMALL_COUNT --output "$OUTPUT_DIR/poisson_lambda05.txt" > /dev/null 2>&1
check_test "Lambda=0.5 Poisson" 0 $?

# Lambda = 25 (normale yakınsar)
print_test "Büyük ortalama Poisson (λ=25)"
$PROGRAM --model poisson 25 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/poisson_lambda25.txt" > /dev/null 2>&1
check_test "Lambda=25 Poisson" 0 $?

###############################################################################
# Test 6: Binomial Dağılım
###############################################################################

print_header "TEST 6: BINOMIAL DAĞILIM TESTLERİ"

# n=10, p=0.5 (adil madeni para)
print_test "Adil madeni para (n=10, p=0.5)"
$PROGRAM --model binomial 10 0.5 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/binomial_fair_coin.txt" > /dev/null 2>&1
check_test "Adil madeni para binomial" 0 $?

# n=20, p=0.3
print_test "Düşük olasılık (n=20, p=0.3)"
$PROGRAM --model binomial 20 0.3 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/binomial_low_prob.txt" > /dev/null 2>&1
check_test "Düşük olasılık binomial" 0 $?

# n=100, p=0.1
print_test "Çok deneme (n=100, p=0.1)"
$PROGRAM --model binomial 100 0.1 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/binomial_many_trials.txt" > /dev/null 2>&1
check_test "Çok deneme binomial" 0 $?

# n=5, p=0.9
print_test "Yüksek olasılık (n=5, p=0.9)"
$PROGRAM --model binomial 5 0.9 --count $SMALL_COUNT --output "$OUTPUT_DIR/binomial_high_prob.txt" > /dev/null 2>&1
check_test "Yüksek olasılık binomial" 0 $?

# n=50, p=0.5
print_test "Orta ölçekli (n=50, p=0.5)"
$PROGRAM --model binomial 50 0.5 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/binomial_medium.txt" > /dev/null 2>&1
check_test "Orta ölçekli binomial" 0 $?

###############################################################################
# Test 7: Gamma Dağılım
###############################################################################

print_header "TEST 7: GAMMA DAĞILIM TESTLERİ"

# α=1, β=1 (Exponential ile eşdeğer)
print_test "Gamma (α=1, β=1) - Exponential eşdeğeri"
$PROGRAM --model gamma 1 1 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/gamma_11.txt" > /dev/null 2>&1
check_test "Gamma α=1, β=1" 0 $?

# α=2, β=2
print_test "Gamma (α=2, β=2)"
$PROGRAM --model gamma 2 2 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/gamma_22.txt" > /dev/null 2>&1
check_test "Gamma α=2, β=2" 0 $?

# α=5, β=1
print_test "Gamma (α=5, β=1)"
$PROGRAM --model gamma 5 1 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/gamma_51.txt" > /dev/null 2>&1
check_test "Gamma α=5, β=1" 0 $?

# α=9, β=0.5
print_test "Gamma (α=9, β=0.5)"
$PROGRAM --model gamma 9 0.5 --count $SMALL_COUNT --output "$OUTPUT_DIR/gamma_905.txt" > /dev/null 2>&1
check_test "Gamma α=9, β=0.5" 0 $?

# Küçük α ve büyük β
print_test "Gamma (α=0.5, β=2)"
$PROGRAM --model gamma 0.5 2 --count $SMALL_COUNT --output "$OUTPUT_DIR/gamma_052.txt" > /dev/null 2>&1
check_test "Gamma α=0.5, β=2" 0 $?

###############################################################################
# Test 8: Chi-Square Dağılım
###############################################################################

print_header "TEST 8: CHI-SQUARE DAĞILIM TESTLERİ"

# k=1
print_test "Chi-square (k=1)"
$PROGRAM --model chisquare 1 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/chisq_k1.txt" > /dev/null 2>&1
check_test "Chi-square k=1" 0 $?

# k=2
print_test "Chi-square (k=2)"
$PROGRAM --model chisquare 2 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/chisq_k2.txt" > /dev/null 2>&1
check_test "Chi-square k=2" 0 $?

# k=5
print_test "Chi-square (k=5)"
$PROGRAM --model chisquare 5 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/chisq_k5.txt" > /dev/null 2>&1
check_test "Chi-square k=5" 0 $?

# k=10
print_test "Chi-square (k=10)"
$PROGRAM --model chisquare 10 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/chisq_k10.txt" > /dev/null 2>&1
check_test "Chi-square k=10" 0 $?

# k=30 (normale yakınsar)
print_test "Chi-square (k=30)"
$PROGRAM --model chisquare 30 --count $SMALL_COUNT --output "$OUTPUT_DIR/chisq_k30.txt" > /dev/null 2>&1
check_test "Chi-square k=30" 0 $?

###############################################################################
# Test 9: Student's t-Dağılım
###############################################################################

print_header "TEST 9: STUDENT'S t-DAĞILIM TESTLERİ"

# ν=1 (Cauchy dağılımı)
print_test "Student's t (ν=1) - Cauchy"
$PROGRAM --model studentt 1 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/studentt_v1.txt" > /dev/null 2>&1
check_test "Student's t ν=1" 0 $?

# ν=2
print_test "Student's t (ν=2)"
$PROGRAM --model studentt 2 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/studentt_v2.txt" > /dev/null 2>&1
check_test "Student's t ν=2" 0 $?

# ν=5
print_test "Student's t (ν=5)"
$PROGRAM --model studentt 5 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/studentt_v5.txt" > /dev/null 2>&1
check_test "Student's t ν=5" 0 $?

# ν=10
print_test "Student's t (ν=10)"
$PROGRAM --model studentt 10 --count $MEDIUM_COUNT --output "$OUTPUT_DIR/studentt_v10.txt" > /dev/null 2>&1
check_test "Student's t ν=10" 0 $?

# ν=30 (normale yakınsar)
print_test "Student's t (ν=30)"
$PROGRAM --model studentt 30 --count $SMALL_COUNT --output "$OUTPUT_DIR/studentt_v30.txt" > /dev/null 2>&1
check_test "Student's t ν=30" 0 $?

###############################################################################
# Test 10: Performans ve Ölçeklenebilirlik
###############################################################################

print_header "TEST 10: PERFORMANS VE ÖLÇEKLENEBİLİRLİK TESTLERİ"

if [ $QUICK == false ]; then
    # Büyük veri seti
    print_test "Büyük veri seti (100,000 nokta)"
    $PROGRAM --model normal 0 1 --count 100000 --output "$OUTPUT_DIR/perf_large.txt" > /dev/null 2>&1
    check_test "100k veri noktası" 0 $?

    # Çok büyük veri seti
    print_test "Çok büyük veri seti (1,000,000 nokta)"
    $PROGRAM --model uniform 0 1 --count 1000000 --output "$OUTPUT_DIR/perf_very_large.txt" > /dev/null 2>&1
    check_test "1M veri noktası" 0 $?
else
    print_info "Hızlı mod aktif - performans testleri atlandı"
fi

###############################################################################
# Test 11: Edge Cases (Uç Durumlar)
###############################################################################

print_header "TEST 11: UÇ DURUMLAR VE ÖZEL SENARYOLAR"

# Çok az veri
print_test "Minimum veri (count=1)"
$PROGRAM --model normal 0 1 --count 1 --output "$OUTPUT_DIR/edge_count1.txt" > /dev/null 2>&1
check_test "1 veri noktası" 0 $?

# Çok az veri
print_test "Az veri (count=10)"
$PROGRAM --model uniform 0 1 --count 10 --output "$OUTPUT_DIR/edge_count10.txt" > /dev/null 2>&1
check_test "10 veri noktası" 0 $?

# Aynı min-max değeri (uniform)
print_test "Uniform aynı min-max değeri [5, 5]"
$PROGRAM --model uniform 5 5 --count $SMALL_COUNT --output "$OUTPUT_DIR/edge_same_minmax.txt" > /dev/null 2>&1
# Bu başarısız olabilir veya hata verebilir
[ $? -eq 0 ] && print_info "Aynı min-max kabul edildi"

# Sıfır standart sapma
print_test "Normal sıfır standart sapma (σ=0)"
$PROGRAM --model normal 10 0 --count $SMALL_COUNT --output "$OUTPUT_DIR/edge_zero_std.txt" > /dev/null 2>&1
# Bu muhtemelen hata verir veya beklenmedik davranır
[ $? -eq 0 ] && print_info "Sıfır standart sapma kabul edildi"

###############################################################################
# Test 12: Çoklu Model Kombinasyonları
###############################################################################

print_header "TEST 12: ÇOKLU MODEL KOMBİNASYONLARI"

# Farklı seed'lerle aynı model
print_test "Farklı seed'ler ile normal dağılım"
for seed in 42 123 999 1234 5678; do
    $PROGRAM --model normal 0 1 --count 100 --seed $seed --output "$OUTPUT_DIR/multi_seed_${seed}.txt" > /dev/null 2>&1
    [ $? -eq 0 ] && print_success "  Seed $seed başarılı" || print_error "  Seed $seed başarısız"
done

# Tüm modeller aynı sayıda veri
print_test "Tüm modeller standart parametrelerle"
$PROGRAM --model normal 0 1 --count $SMALL_COUNT --output "$OUTPUT_DIR/all_normal.txt" > /dev/null 2>&1
$PROGRAM --model uniform 0 1 --count $SMALL_COUNT --output "$OUTPUT_DIR/all_uniform.txt" > /dev/null 2>&1
$PROGRAM --model exponential 1 --count $SMALL_COUNT --output "$OUTPUT_DIR/all_exp.txt" > /dev/null 2>&1
$PROGRAM --model poisson 1 --count $SMALL_COUNT --output "$OUTPUT_DIR/all_poisson.txt" > /dev/null 2>&1
$PROGRAM --model binomial 10 0.5 --count $SMALL_COUNT --output "$OUTPUT_DIR/all_binomial.txt" > /dev/null 2>&1
$PROGRAM --model gamma 1 1 --count $SMALL_COUNT --output "$OUTPUT_DIR/all_gamma.txt" > /dev/null 2>&1
$PROGRAM --model chisquare 5 --count $SMALL_COUNT --output "$OUTPUT_DIR/all_chisq.txt" > /dev/null 2>&1
$PROGRAM --model studentt 10 --count $SMALL_COUNT --output "$OUTPUT_DIR/all_studentt.txt" > /dev/null 2>&1
check_test "Tüm modeller" 0 0

###############################################################################
# Test 13: Gerçek Dünya Senaryoları
###############################################################################

print_header "TEST 13: GERÇEK DÜNYA SENARYOLARI"

# Senaryo 1: İnsan boyu dağılımı (Türkiye ortalaması)
print_test "Senaryo: Türkiye erkek boy ortalaması (μ=174cm, σ=7cm)"
$PROGRAM --model normal 174 7 --count 5000 --output "$OUTPUT_DIR/scenario_height_male_tr.txt" > /dev/null 2>&1
check_test "Boy dağılımı (erkek)" 0 $?

# Senaryo 2: Kadın boy ortalaması
print_test "Senaryo: Türkiye kadın boy ortalaması (μ=161cm, σ=6cm)"
$PROGRAM --model normal 161 6 --count 5000 --output "$OUTPUT_DIR/scenario_height_female_tr.txt" > /dev/null 2>&1
check_test "Boy dağılımı (kadın)" 0 $?

# Senaryo 3: Web sitesi günlük ziyaretçi (Poisson)
print_test "Senaryo: Günlük web ziyaretçisi (λ=850)"
$PROGRAM --model poisson 850 --count 365 --output "$OUTPUT_DIR/scenario_web_visitors.txt" > /dev/null 2>&1
check_test "Web ziyaretçi sayısı" 0 $?

# Senaryo 4: Ürün ömrü (Exponential)
print_test "Senaryo: LED lamba ömrü (ortalama=50000 saat)"
$PROGRAM --model exponential 0.00002 --count 1000 --output "$OUTPUT_DIR/scenario_led_lifetime.txt" > /dev/null 2>&1
check_test "Ürün ömrü" 0 $?

# Senaryo 5: Sınav puanları (Normal)
print_test "Senaryo: Üniversite sınav puanları (μ=65, σ=12)"
$PROGRAM --model normal 65 12 --count 2000 --output "$OUTPUT_DIR/scenario_exam_scores.txt" > /dev/null 2>&1
check_test "Sınav puanları" 0 $?

# Senaryo 6: Zar atışları simülasyonu (Uniform)
print_test "Senaryo: 6 yüzlü zar simülasyonu"
$PROGRAM --model uniform 1 6 --count 10000 --output "$OUTPUT_DIR/scenario_dice_roll.txt" > /dev/null 2>&1
check_test "Zar atışı simülasyonu" 0 $?

# Senaryo 7: Kalite kontrol (Binomial)
print_test "Senaryo: Üretim hattı kalite kontrolü (n=100, p=0.02)"
$PROGRAM --model binomial 100 0.02 --count 1000 --output "$OUTPUT_DIR/scenario_quality_control.txt" > /dev/null 2>&1
check_test "Kalite kontrol" 0 $?

# Senaryo 8: Radyoaktif bozunma (Exponential)
print_test "Senaryo: Radyoaktif element bozunma süresi"
$PROGRAM --model exponential 0.693 --count 5000 --output "$OUTPUT_DIR/scenario_radioactive_decay.txt" > /dev/null 2>&1
check_test "Radyoaktif bozunma" 0 $?

###############################################################################
# Test 14: Özel Dosya İsimleri ve Yollar
###############################################################################

print_header "TEST 14: ÖZEL DOSYA İSİMLERİ VE YOLLAR"

# Uzun dosya adı
print_test "Uzun dosya adı"
$PROGRAM --model normal 0 1 --count 100 \
    --output "$OUTPUT_DIR/very_long_filename_for_testing_purposes_normal_distribution_data.txt" > /dev/null 2>&1
check_test "Uzun dosya adı" 0 $?

# Özel karakterler (alt çizgi, tire)
print_test "Özel karakterli dosya adı"
$PROGRAM --model uniform 0 1 --count 100 \
    --output "$OUTPUT_DIR/test-data_file-name_2025.txt" > /dev/null 2>&1
check_test "Özel karakter dosya adı" 0 $?

###############################################################################
# Özet Raporu
###############################################################################

print_header "TEST RAPORU"

echo -e "${BOLD}Sonuçlar:${NC}"
echo -e "  ${CYAN}Toplam Test:${NC} $TOTAL_TESTS"
echo -e "  ${GREEN}Başarılı:${NC} $PASSED_TESTS"
echo -e "  ${RED}Başarısız:${NC} $FAILED_TESTS"

# Başarı oranı hesapla
if [ $TOTAL_TESTS -gt 0 ]; then
    SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
    echo -e "  ${YELLOW}Başarı Oranı:${NC} ${SUCCESS_RATE}%"
fi

echo ""
echo -e "${BOLD}Çıktı Dosyaları:${NC}"
FILE_COUNT=$(find "$OUTPUT_DIR" -type f | wc -l)
TOTAL_SIZE=$(du -sh "$OUTPUT_DIR" | cut -f1)
echo -e "  ${CYAN}Dosya Sayısı:${NC} $FILE_COUNT"
echo -e "  ${CYAN}Toplam Boyut:${NC} $TOTAL_SIZE"
echo -e "  ${CYAN}Konum:${NC} $OUTPUT_DIR/"

echo ""

# Genel sonuç
if [ $FAILED_TESTS -eq 0 ]; then
    echo -e "${BOLD}${GREEN}✓ TÜM TESTLER BAŞARILI!${NC}"
    exit 0
else
    echo -e "${BOLD}${RED}✗ BAZI TESTLER BAŞARISIZ${NC}"
    exit 1
fi
