#!/usr/bin/env bash
#
# test.sh — linux-health-monitor için basit test suite
#
# Harici bir test framework'e (bats vb.) ihtiyaç duymadan,
# modüllerin beklenen formatta çıktı ürettiğini ve health-check.sh'in
# doğru exit code döndürdüğünü kontrol eder.
#
# Kullanım:
#   ./test.sh
#
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PASS=0
FAIL=0

assert_contains() {
    local description="$1"
    local haystack="$2"
    local needle="$3"

    if [[ "$haystack" == *"$needle"* ]]; then
        echo "  ✓ ${description}"
        PASS=$((PASS + 1))
    else
        echo "  ✗ ${description}"
        echo "    Beklenen içerik: ${needle}"
        echo "    Gerçek çıktı: ${haystack}"
        FAIL=$((FAIL + 1))
    fi
}

assert_equal() {
    local description="$1"
    local actual="$2"
    local expected="$3"

    if [[ "$actual" == "$expected" ]]; then
        echo "  ✓ ${description}"
        PASS=$((PASS + 1))
    else
        echo "  ✗ ${description} (beklenen: ${expected}, gerçek: ${actual})"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Modül testleri ==="

# shellcheck source=/dev/null
source "${SCRIPT_DIR}/modules/disk.sh"
result=$(check_disk)
assert_contains "check_disk 'DISK|' ile başlıyor" "$result" "DISK|"

# shellcheck source=/dev/null
source "${SCRIPT_DIR}/modules/cpu.sh"
result=$(check_cpu)
assert_contains "check_cpu 'CPU|' ile başlıyor" "$result" "CPU|"

# shellcheck source=/dev/null
source "${SCRIPT_DIR}/modules/ram.sh"
result=$(check_ram)
assert_contains "check_ram 'RAM|' ile başlıyor" "$result" "RAM|"

# shellcheck source=/dev/null
source "${SCRIPT_DIR}/modules/uptime.sh"
result=$(check_uptime)
assert_contains "check_uptime 'UPTIME|INFO|' ile başlıyor" "$result" "UPTIME|INFO|"

echo ""
echo "=== Ana script testleri ==="

"${SCRIPT_DIR}/bin/health-check.sh" --quiet > /dev/null
exit_code=$?
assert_equal "Normal koşullarda exit code 0" "$exit_code" "0"

json_output=$("${SCRIPT_DIR}/bin/health-check.sh" --json)
assert_contains "JSON çıktısı 'checks' alanı içeriyor" "$json_output" '"checks":['
assert_contains "JSON çıktısı geçerli bir timestamp içeriyor" "$json_output" '"timestamp":'

# Eşiği yapay olarak çok düşük ayarlayıp WARN durumuna zorla
warn_exit=0
DISK_WARN_THRESHOLD=1 "${SCRIPT_DIR}/bin/health-check.sh" --quiet || warn_exit=$?
assert_equal "Düşük eşikle exit code >= 1 dönüyor" "$([[ $warn_exit -ge 1 ]] && echo yes || echo no)" "yes"

echo ""
echo "=== Sonuç ==="
echo "Başarılı: ${PASS}, Başarısız: ${FAIL}"

if [[ $FAIL -gt 0 ]]; then
    exit 1
fi
exit 0
