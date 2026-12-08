#!/usr/bin/env bash
# =============================================================================
#  Мониторинг ПК: VictoriaMetrics + Grafana (Fedora, RTX 5080)
#
#   node_exporter        :9100  CPU, память, сеть, диски, температуры (hwmon),
#                               вентиляторы, потребление CPU (RAPL)
#   nvidia_gpu_exporter  :9835  GPU: загрузка, VRAM, мощность, лимит, температура,
#                               частоты, вентилятор, причины троттлинга, энергия
#   VictoriaMetrics      :8428  хранилище метрик + сбор (promscrape), без vmagent
#   Grafana              :3000  дашборды (VictoriaMetrics подключён как Prometheus)
#
#  Дашборды, которые появятся в Grafana (папка «Компьютер»):
#    • Компьютер — обзор     (dashboards/pc-overview.json из этой папки, домашний)
#    • Node Exporter Full    (grafana.com #1860)
#    • NVIDIA GPU Metrics    (grafana.com #14574)
#
#  Запуск:   ./setup-monitoring.sh        (sudo запросится сам)
#  Повторный запуск обновит все компоненты до последних версий.
#
#  Настройки через переменные окружения:
#      RETENTION=180d GRAFANA_LISTEN=0.0.0.0 ./setup-monitoring.sh
# =============================================================================
set -Eeuo pipefail

RETENTION="${RETENTION:-90d}"                 # сколько хранить метрики
GRAFANA_LISTEN="${GRAFANA_LISTEN:-127.0.0.1}" # 0.0.0.0 — открыть Grafana в локальную сеть
GRAFANA_PORT="${GRAFANA_PORT:-3000}"
NODE_SCRAPE="${NODE_SCRAPE:-10s}"
GPU_SCRAPE="${GPU_SCRAPE:-5s}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

c_reset=$'\e[0m'; c_blue=$'\e[1;34m'; c_green=$'\e[1;32m'; c_yellow=$'\e[1;33m'; c_red=$'\e[1;31m'
step() { echo; echo "${c_blue}==> $*${c_reset}"; }
ok()   { echo "${c_green}  ✔ $*${c_reset}"; }
warn() { echo "${c_yellow}  ! $*${c_reset}"; }
die()  { echo "${c_red}  ✘ $*${c_reset}" >&2; exit 1; }
trap 'echo "${c_red}Ошибка в строке $LINENO: $BASH_COMMAND${c_reset}" >&2' ERR

# Всё ставится в систему — перезапускаемся через sudo
if [[ $EUID -ne 0 ]]; then
    exec sudo --preserve-env=RETENTION,GRAFANA_LISTEN,GRAFANA_PORT,NODE_SCRAPE,GPU_SCRAPE bash "$0" "$@"
fi
[[ $(uname -m) == x86_64 ]] || die "Поддерживается только x86_64"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# --- Скачивание последнего релиза с GitHub (с проверкой sha256) ---------------
# gh_fetch <owner/repo> <regex имени архива>  → печатает путь к скачанному файлу
gh_fetch() {
    local repo="$1" pattern="$2" json asset url sums
    json="$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest")"
    read -r asset url < <(python3 -c '
import json, re, sys
d = json.load(sys.stdin)
for a in d["assets"]:
    if re.fullmatch(sys.argv[1], a["name"]):
        print(a["name"], a["browser_download_url"]); break
' "$pattern" <<<"$json") || true
    [[ -n ${asset:-} ]] || die "$repo: не нашёл файл по шаблону $pattern"

    echo "  $repo → $asset" >&2
    curl -fsSL -o "$WORK/$asset" "$url"

    # Файл контрольных сумм: <архив>_checksums.txt | sha256sums.txt | checksums.txt
    sums="$(python3 -c '
import json, sys
names = {a["name"]: a["browser_download_url"] for a in json.load(sys.stdin)["assets"]}
base = sys.argv[1].removesuffix(".tar.gz")
for n in (base + "_checksums.txt", "sha256sums.txt", "checksums.txt"):
    if n in names:
        print(names[n]); break
' "$asset" <<<"$json")"
    if [[ -n $sums ]]; then
        curl -fsSL "$sums" | grep -E "[ *]$asset\$" > "$WORK/$asset.sha256" || true
        if [[ -s $WORK/$asset.sha256 ]]; then
            (cd "$WORK" && sha256sum -c --quiet "$asset.sha256") >&2 || die "$asset: неверная контрольная сумма"
            echo "    sha256 OK" >&2
        fi
    fi
    echo "$WORK/$asset"
}

# install_bin <архив> <имя бинарника в архиве> <куда>
install_bin() {
    local archive="$1" name="$2" dest="$3" dir
    dir="$(mktemp -d -p "$WORK")"
    tar -xzf "$archive" -C "$dir"
    install -m 0755 "$(find "$dir" -type f -name "$name" | head -n1)" "$dest"
    restorecon "$dest" 2>/dev/null || true
}

# --- 0. Пакеты и датчики ------------------------------------------------------
install_deps() {
    step "Пакеты и датчики (lm_sensors)"
    dnf install -y curl tar python3 lm_sensors policycoreutils
    # Определяем чипы мониторинга материнской платы (nct6775, it87 …),
    # модули грузятся при старте через lm_sensors.service
    sensors-detect --auto >/dev/null 2>&1 || warn "sensors-detect завершился с ошибкой"
    systemctl enable --now lm_sensors.service 2>/dev/null || true
    ok "датчики: $(sensors 2>/dev/null | grep -c '^Adapter:' || true) чип(ов)"
}

# --- 1. node_exporter ---------------------------------------------------------
install_node_exporter() {
    step "node_exporter"
    local f
    f="$(gh_fetch prometheus/node_exporter 'node_exporter-[0-9.]+\.linux-amd64\.tar\.gz')"
    install_bin "$f" node_exporter /usr/local/bin/node_exporter

    cat > /etc/systemd/system/node_exporter.service <<'EOF'
[Unit]
Description=Prometheus node_exporter
After=network-online.target lm_sensors.service

[Service]
DynamicUser=yes
# Чтение /sys/class/powercap/*/energy_uj (RAPL, потребление CPU) доступно только root
AmbientCapabilities=CAP_DAC_READ_SEARCH
CapabilityBoundingSet=CAP_DAC_READ_SEARCH
ExecStart=/usr/local/bin/node_exporter \
    --web.listen-address=127.0.0.1:9100 \
    --collector.systemd \
    --collector.processes
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
    ok "$(/usr/local/bin/node_exporter --version 2>&1 | head -n1)"
}

# --- 2. nvidia_gpu_exporter ---------------------------------------------------
install_gpu_exporter() {
    step "nvidia_gpu_exporter"
    command -v nvidia-smi >/dev/null || warn "nvidia-smi не найден — сначала поставьте драйвер NVIDIA"
    local f
    f="$(gh_fetch utkuozdemir/nvidia_gpu_exporter 'nvidia_gpu_exporter_[0-9.]+_linux_x86_64\.tar\.gz')"
    install_bin "$f" nvidia_gpu_exporter /usr/local/bin/nvidia_gpu_exporter

    cat > /etc/systemd/system/nvidia_gpu_exporter.service <<'EOF'
[Unit]
Description=NVIDIA GPU exporter (nvidia-smi)
After=network-online.target nvidia-power-limit.service
ConditionPathExists=/usr/bin/nvidia-smi

[Service]
DynamicUser=yes
ExecStart=/usr/local/bin/nvidia_gpu_exporter --web.listen-address=127.0.0.1:9835
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
    ok "установлен"
}

# --- 3. VictoriaMetrics -------------------------------------------------------
install_victoriametrics() {
    step "VictoriaMetrics (хранение: $RETENTION)"
    local f
    f="$(gh_fetch VictoriaMetrics/VictoriaMetrics 'victoria-metrics-linux-amd64-v[0-9.]+\.tar\.gz')"
    install_bin "$f" victoria-metrics-prod /usr/local/bin/victoria-metrics

    mkdir -p /etc/victoriametrics
    cat > /etc/victoriametrics/scrape.yml <<EOF
# Что и как часто собирает VictoriaMetrics. После правки:
#   sudo systemctl reload victoriametrics
global:
  scrape_interval: ${NODE_SCRAPE}

scrape_configs:
  - job_name: node
    static_configs:
      - targets: ["127.0.0.1:9100"]

  - job_name: nvidia_gpu
    scrape_interval: ${GPU_SCRAPE}
    static_configs:
      - targets: ["127.0.0.1:9835"]
EOF

    cat > /etc/systemd/system/victoriametrics.service <<EOF
[Unit]
Description=VictoriaMetrics single-node
After=network-online.target

[Service]
DynamicUser=yes
StateDirectory=victoriametrics
ExecStart=/usr/local/bin/victoria-metrics \\
    -storageDataPath=/var/lib/victoriametrics \\
    -retentionPeriod=${RETENTION} \\
    -httpListenAddr=127.0.0.1:8428 \\
    -promscrape.config=/etc/victoriametrics/scrape.yml \\
    -selfScrapeInterval=30s
ExecReload=/bin/kill -HUP \$MAINPID
LimitNOFILE=1048576
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
    ok "$(/usr/local/bin/victoria-metrics -version 2>&1 | head -n1)"
}

# --- 4. Grafana ---------------------------------------------------------------
install_grafana() {
    step "Grafana (официальный репозиторий rpm.grafana.com)"
    cat > /etc/yum.repos.d/grafana.repo <<'EOF'
[grafana]
name=grafana
baseurl=https://rpm.grafana.com
repo_gpgcheck=1
enabled=1
gpgcheck=1
gpgkey=https://rpm.grafana.com/gpg.key
sslverify=1
sslcacert=/etc/pki/tls/certs/ca-bundle.crt
EOF
    dnf install -y grafana
    dnf upgrade -y grafana

    # Источник данных: VictoriaMetrics совместима с Prometheus API
    cat > /etc/grafana/provisioning/datasources/victoriametrics.yaml <<'EOF'
apiVersion: 1
datasources:
  - name: VictoriaMetrics
    uid: victoriametrics
    type: prometheus
    access: proxy
    url: http://127.0.0.1:8428
    isDefault: true
    jsonData:
      timeInterval: 10s
      prometheusType: Prometheus
EOF

    local dash=/var/lib/grafana/dashboards/pc
    mkdir -p "$dash"
    cat > /etc/grafana/provisioning/dashboards/pc.yaml <<EOF
apiVersion: 1
providers:
  - name: pc
    folder: Компьютер
    type: file
    allowUiUpdates: true
    options:
      path: $dash
EOF

    if [[ -f $SCRIPT_DIR/dashboards/pc-overview.json ]]; then
        install -m 0644 "$SCRIPT_DIR/dashboards/pc-overview.json" "$dash/pc-overview.json"
    else
        warn "нет $SCRIPT_DIR/dashboards/pc-overview.json — обзорный дашборд пропущен"
    fi
    local id name id_name
    for id_name in 1860:node-exporter-full 14574:nvidia-gpu-metrics; do
        id="${id_name%%:*}"; name="${id_name#*:}"
        curl -fsSL "https://grafana.com/api/dashboards/$id/revisions/latest/download" -o "$dash/$name.json" \
            || warn "не удалось скачать дашборд #$id"
    done
    chown -R grafana:grafana /var/lib/grafana/dashboards

    # Настройки сервера через переменные окружения (grafana.ini не трогаем)
    mkdir -p /etc/systemd/system/grafana-server.service.d
    cat > /etc/systemd/system/grafana-server.service.d/override.conf <<EOF
[Service]
Environment=GF_SERVER_HTTP_ADDR=${GRAFANA_LISTEN}
Environment=GF_SERVER_HTTP_PORT=${GRAFANA_PORT}
Environment=GF_ANALYTICS_REPORTING_ENABLED=false
Environment=GF_DASHBOARDS_DEFAULT_HOME_DASHBOARD_PATH=${dash}/pc-overview.json
EOF

    if [[ $GRAFANA_LISTEN != 127.0.0.1 ]] && systemctl is-active -q firewalld; then
        firewall-cmd --permanent --add-port="${GRAFANA_PORT}/tcp" >/dev/null
        firewall-cmd --reload >/dev/null
        ok "порт ${GRAFANA_PORT}/tcp открыт в firewalld"
    fi
    ok "$(rpm -q grafana)"
}

# --- Запуск и проверка ---------------------------------------------------------
start_all() {
    step "Запуск сервисов"
    systemctl daemon-reload
    local s
    for s in node_exporter nvidia_gpu_exporter victoriametrics grafana-server; do
        systemctl enable -q "$s"
        systemctl restart "$s" || warn "$s не запустился: journalctl -u $s"
    done

    sleep 15   # даём VictoriaMetrics сделать первые опросы
    curl -fsS 'http://127.0.0.1:8428/api/v1/targets' | python3 -c '
import json, sys
for t in json.load(sys.stdin)["data"]["activeTargets"]:
    mark = "✔" if t["health"] == "up" else "✘"
    job, url, err = t["labels"]["job"], t["scrapeUrl"], t.get("lastError", "")
    print(f"  {mark} {job:<11} {url}  {err}")
' || warn "VictoriaMetrics пока не отвечает"

    # Есть ли данные о потреблении CPU
    if ! curl -fsS 'http://127.0.0.1:9100/metrics' | grep -q '^node_rapl_package_joules_total'; then
        warn "RAPL недоступен — график потребления CPU будет пустым (GPU и остальное работают)"
    fi
}

install_deps
install_node_exporter
install_gpu_exporter
install_victoriametrics
install_grafana
start_all

host="$GRAFANA_LISTEN"; [[ $host == 0.0.0.0 ]] && host="$(hostname -I | awk '{print $1}')"
step "Готово"
cat <<EOF
  Grafana:          http://${host}:${GRAFANA_PORT}   (вход admin / admin, затем смена пароля)
  VictoriaMetrics:  http://127.0.0.1:8428/vmui       (запросы MetricsQL напрямую)
  Цели сбора:       http://127.0.0.1:8428/targets

  Полезное:
    systemctl status node_exporter nvidia_gpu_exporter victoriametrics grafana-server
    sensors                       — какие датчики видит система
    nvidia-smi -q -d POWER        — мощность и лимит GPU
EOF
