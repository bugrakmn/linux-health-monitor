# linux-health-monitor

![CI](https://github.com/bugrakmn/linux-health-monitor/actions/workflows/ci.yml/badge.svg)

Linux sunucular için bağımlılıksız (sadece bash + coreutils), modüler bir sağlık kontrol aracı. Disk, CPU, RAM kullanımını ve uptime bilgisini tek komutla raporlar; eşik aşımlarını exit code ile dışarıya bildirir, böylece cron/monitoring sistemlerine kolayca bağlanabilir.

## Neden

Sunucu sağlığını hızlıca kontrol etmek için `df`, `free`, `uptime` gibi komutları tek tek çalıştırmak yerine, tek bir komutla eşiklere göre değerlendirilmiş, renkli veya JSON formatında bir özet almak için yazıldı.

## Özellikler

- **Modüler yapı** — her kontrol (`disk`, `cpu`, `ram`, `uptime`) `modules/` altında ayrı bir dosyada, tek sorumluluk prensibiyle
- **Yapılandırılabilir eşikler** — ortam değişkenleriyle WARN/CRIT sınırlarını değiştirebilirsin
- **Otomasyona uygun exit code** — `0` (OK) / `1` (WARN) / `2` (CRIT), cron veya CI pipeline'larında hata kontrolü için kullanılabilir
- **JSON çıktısı** — `--json` ile Prometheus node_exporter textfile collector gibi araçlara beslenebilir
- **Log desteği** — `--log <dosya>` ile sonuçları bir dosyaya ekleyerek geçmiş tutabilirsin

## Kurulum

```bash
git clone https://github.com/bugrakmn/linux-health-monitor.git
cd linux-health-monitor
chmod +x bin/health-check.sh modules/*.sh
```

## Kullanım

**Normal (renkli terminal) çıktı:**
```bash
./bin/health-check.sh
```
```
=== Sunucu Sağlık Raporu — 2026-08-04 12:20:11 ===
DISK     [OK] 41% — /:18%;/sys/firmware/efi/efivars:41%;/boot/efi:1%;
CPU      [OK] 12% — load1=1.00,cores=8
RAM      [OK] 33% — used=5030MB,total=15354MB
UPTIME   [INFO] 0% — up 37 minutes
```

**JSON çıktısı** (başka araçlara aktarmak için):
```bash
./bin/health-check.sh --json
```
```json
{"timestamp":"2026-08-04T12:20:28+03:00","checks":[{"name":"DISK","status":"OK","value":"41","details":"..."},{"name":"CPU","status":"OK","value":"11","details":"load1=0.86,cores=8"},{"name":"RAM","status":"OK","value":"33","details":"used=5045MB,total=15354MB"},{"name":"UPTIME","status":"INFO","value":"0","details":"up 38 minutes"}]}
```

**Sessiz mod** (sadece exit code, otomasyon için):
```bash
./bin/health-check.sh --quiet
echo $?   # 0=OK, 1=WARN, 2=CRIT
```

**Log dosyasına yazma:**
```bash
./bin/health-check.sh --log /var/log/health-check.log
```

**Eşikleri özelleştirme** (ortam değişkenleriyle):
```bash
DISK_WARN_THRESHOLD=70 DISK_CRIT_THRESHOLD=85 ./bin/health-check.sh
```

## Cron ile otomatik çalıştırma

Her 15 dakikada bir çalışıp sadece sonucu log dosyasına ekleyen örnek crontab satırı:

```
*/15 * * * * /opt/linux-health-monitor/bin/health-check.sh --log /var/log/health-check.log --quiet
```

## Mimari

```
bin/
  health-check.sh     # Ana script — argümanları işler, modülleri çağırır, raporu üretir
modules/
  disk.sh              # df çıktısını tarayıp en yüksek kullanımı ve eşik durumunu döner
  cpu.sh                # /proc/loadavg'ı çekirdek sayısına normalize eder
  ram.sh                # free -m üzerinden RAM kullanım yüzdesini hesaplar
  uptime.sh             # Bilgi amaçlı uptime çıktısı (alarm eşiği yok)
```

Her modül, `"İSİM|DURUM|DEĞER|DETAY"` formatında tek satır string döner (örn. `DISK|OK|41|...`). Ana script bu satırları parse edip renkli/JSON çıktıya çevirir ve genel exit code'u hesaplar.

## Gereksinimler

- Bash 4+
- Standart GNU coreutils (`df`, `free`, `uptime`, `awk`, `nproc`)
- Test edilen ortam: Ubuntu (GNOME)

## Lisans

[LICENSE](LICENSE) dosyasına bakınız.
