#!/usr/bin/env bash
# =============================================================================
#  Fedora + RTX 5080: автоматическая установка рабочего окружения
#
#   1. RPM Fusion (free + nonfree)
#   2. Драйвер NVIDIA через akmods (+ CUDA-библиотеки, suspend/resume)
#      https://rpmfusion.org/Howto/NVIDIA#Akmods
#   3. nvidia-power-limit.service — лимит мощности (250 Вт), сразу и при каждой загрузке
#   4. ComfyUI в папке «Документы» (venv, PyTorch cu130, ComfyUI-Manager)
#   5. ▶ Запуск ComfyUI локально — Manager со всеми правами (Git URL, pip)
#   6. ▶ Запуск ComfyUI для локальной сети (порт 8188) — Manager без Git URL и pip
#   7. llama.cpp, собранный под CUDA (sm_120), с откатом на Vulkan
#   8. LM Studio (AppImage + ярлык в меню)
#   9. Ollama — установить / обновить и показать адрес, где работает служба
#  10. Ollama: запустить (с автозапуском) / остановить — смотря что сейчас
#  11. Мониторинг: установить / обновить VictoriaMetrics + Grafana (monitoring/setup-monitoring.sh)
#  12. Мониторинг: запустить в фоне и включить автозапуск при загрузке
#  13. Мониторинг: остановить и убрать из автозапуска
#  14. Swap-файл: создать / изменить размер (размер спрашивается)
#  15. Swap: удалить (файл, zram или раздел — на выбор из списка)
#  16. Установка .deb-пакета: выбор файла, установка в Ubuntu-контейнер (distrobox) или через alien
#  17. Cut Movie: проверить, каких пакетов не хватает (ничего не устанавливает)
#  18. Cut Movie: установить (github.com/obotkov/drone_cut_mov → ~/Documents/cut_movie)
#  19. Cut Movie: установить все нужные пакеты, включая нейросети (CLIP, YOLO, Ollama + VLM)
#  20. Cut Movie: проверить обновления на GitHub
#  21. Cut Movie: установить обновления
#  22. ▶ Запуск Cut Movie: ссылки для этого компьютера и для других устройств в сети;
#      порт 8000, а если занят — следующий свободный
#  23. Strata (github.com/architectds/Strata): Qwen3.8-Flash-Next 125B на одной видеокарте → ~/Documents/Strata
#  24. ▶ Запуск Strata: внутренний и внешний адрес (локальная сеть); порт 8090, а если занят — следующий
#  25. Basalt (github.com/jesdga95/basalt; для RTX 40 — форк KurrynDev13/Basalt-Ada): Qwen4, Gemma 4,
#      Mistral 5 Nano, Qwen3.8-Flash-Next → ~/Documents/Basalt; последний релиз, повторный запуск обновляет
#  26. ▶ Запуск Basalt: внутренний и внешний адрес (локальная сеть), вход по ключу; порт 8150, а если занят — следующий
#  27. Basalt: скачать ещё одну модель — из списка или любую .basalt с Hugging Face по ссылке
#  28. PolyStrata (github.com/simplexai-labs/PolyStrata): Qwen4-35B-A3B, GLM 5.3 Flash, DeepSeek V4 Flash,
#      Qwen3.6, Gemma 4, LFM2.5 и др. → ~/Documents/PolyStrata. Ставится последний релиз (готовый движок),
#      повторный запуск обновляет до нового релиза; POLYSTRATA_REF=v0.2.20-poly.10 — конкретный релиз
#  29. ▶ Запуск PolyStrata: внутренний и внешний адрес (локальная сеть); порт 8120, а если занят — следующий
#  30. Кулер Ocypus Iota A62: температура процессора на дисплее, °C (служба с автозапуском) — обычный режим
#  31. Кулер Ocypus Iota A62: температура видеокарты на дисплее, °C; вернуть процессор — пункт 30
#  32. DeepSeek Harness (github.com/deepseek-ai/deepseek-harness): агент с веб-интерфейсом — установить / обновить
#      и подключить модели работающих Strata / Basalt / PolyStrata
#  33. ▶ Запуск DeepSeek Harness: порт 3080; модель Strata / Basalt / PolyStrata подключается сама, даже если запущена позже
#  34. DeepSeek Harness — приложение для рабочего стола (официальный AppImage + ярлык в меню): установить / обновить
#      и подключить модели Strata / Basalt / PolyStrata; дальше они подключаются при запуске из этого меню
#  35. Обновить этот скрипт с GitHub (github.com/obotkov/rtx_fedora)
#
#  Установка одной командой (скачает репозиторий в ~/rtx_fedora и откроет меню):
#      curl -fsSL https://raw.githubusercontent.com/obotkov/rtx_fedora/main/install.sh | bash
#  или вручную:
#      git clone https://github.com/obotkov/rtx_fedora.git ~/rtx_fedora
#      ~/rtx_fedora/fedora-rtx5080-setup.sh
#
#  Запуск (от обычного пользователя, НЕ от root):
#      ./fedora-rtx5080-setup.sh              — меню: выбрать нужные пункты цифрами
#      ./fedora-rtx5080-setup.sh 2 3          — сразу пункты 2 и 3, без меню
#      ./fedora-rtx5080-setup.sh 36           — всё, что включено по умолчанию
#      ./fedora-rtx5080-setup.sh 5            — ComfyUI локально (Ctrl+C — остановить)
#      ./fedora-rtx5080-setup.sh 6            — ComfyUI для локальной сети
#      ./fedora-rtx5080-setup.sh 21 22        — обновить Cut Movie и запустить
#      ./fedora-rtx5080-setup.sh 35           — обновить сам скрипт
#      ./fedora-rtx5080-setup.sh 26 33        — Basalt и DeepSeek Harness вместе
#      ./fedora-rtx5080-setup.sh 13           — остановить мониторинг
#      ./fedora-rtx5080-setup.sh 10           — запустить / остановить Ollama
#
#  Настройки можно переопределить переменными окружения, например:
#      POWER_LIMIT_W=280 SWAP_SIZE_GB=32 ./fedora-rtx5080-setup.sh 3 14
#  INSTALL_*=1/0 задают, что входит в «всё» (пункт 36 меню).
#
#  Скрипт можно запускать повторно — уже сделанные шаги пропускаются
#  или обновляются.
# =============================================================================
set -Eeuo pipefail

# ----------------------------- Настройки ------------------------------------
POWER_LIMIT_W="${POWER_LIMIT_W:-250}"         # Вт; у RTX 5080 стоковый TDP 360 Вт
PYTORCH_CUDA="${PYTORCH_CUDA:-cu130}"          # индекс колёс PyTorch (Blackwell требует cu128+)
COMFY_PYTHON="${COMFY_PYTHON:-python3.13}"     # ComfyUI рекомендует 3.13
LLAMA_BACKEND="${LLAMA_BACKEND:-cuda}"         # cuda | vulkan
CUDA_ARCH="${CUDA_ARCH:-120}"                  # RTX 50xx (Blackwell) = sm_120

INSTALL_RPMFUSION="${INSTALL_RPMFUSION:-1}"
INSTALL_NVIDIA="${INSTALL_NVIDIA:-1}"
INSTALL_POWER_LIMIT="${INSTALL_POWER_LIMIT:-1}"
INSTALL_COMFYUI="${INSTALL_COMFYUI:-1}"
INSTALL_LLAMA="${INSTALL_LLAMA:-1}"
INSTALL_LMSTUDIO="${INSTALL_LMSTUDIO:-1}"
INSTALL_OLLAMA="${INSTALL_OLLAMA:-0}"          # опционально: Ollama (официальный install.sh)
INSTALL_MONITORING="${INSTALL_MONITORING:-0}"  # опционально: VictoriaMetrics + Grafana

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_PATH="$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")"
COMFY_PORT="${COMFY_PORT:-8188}"
COMFY_LISTEN="${COMFY_LISTEN:-0.0.0.0}"        # пункт 6: 0.0.0.0 — доступен из локальной сети
COMFY_URL="http://127.0.0.1:${COMFY_PORT}"
SWAP_FILE="${SWAP_FILE:-/swap/swapfile}"       # на btrfs /swap — отдельный подтом
SWAP_SIZE_GB="${SWAP_SIZE_GB:-}"               # пусто — спросить в процессе
DEB_BOX="${DEB_BOX:-ubuntu}"                   # контейнер distrobox для .deb-пакетов
DEB_IMAGE="${DEB_IMAGE:-docker.io/library/ubuntu:24.04}"
CUTMOVIE_REPO="${CUTMOVIE_REPO:-https://github.com/obotkov/drone_cut_mov.git}"
CUTMOVIE_PORT="${CUTMOVIE_PORT:-8000}"         # если занят — Cut Movie возьмёт следующий свободный
CUTMOVIE_PYTHON="${CUTMOVIE_PYTHON:-python3.13}"
CUTMOVIE_VLM_MODEL="${CUTMOVIE_VLM_MODEL:-qwen2.5vl:7b}"  # vision-модель Ollama для анализа Cut Movie (~6 ГБ)
SCRIPT_REPO="${SCRIPT_REPO:-https://github.com/obotkov/rtx_fedora.git}"   # откуда обновляется этот скрипт
SCRIPT_HOME="${SCRIPT_HOME:-$HOME/rtx_fedora}"   # куда скачать, если скрипт скопирован файлом
# Порты программ этого установщика — Cut Movie их не занимает:
# LM Studio 1234, Grafana 3000, llama-server 8080, ComfyUI 8188,
# VictoriaMetrics 8428, node_exporter 9100, nvidia_gpu_exporter 9835, Ollama 11434, Strata 8090, PolyStrata 8120,
# Basalt 8150, DeepSeek Harness 3080
CUTMOVIE_RESERVED_PORTS="1234 3000 3080 8080 8090 8120 8150 8188 8428 9100 9835 11434"
STRATA_REPO="${STRATA_REPO:-https://github.com/architectds/Strata.git}"
STRATA_PORT="${STRATA_PORT:-8090}"             # у Strata по умолчанию 8080 — он занят llama-server
STRATA_BUILD="${STRATA_BUILD:-0}"              # 1 — собрать движок форка из исходников (нужен CUDA Toolkit)
STRATA_API_KEY="${STRATA_API_KEY:-}"           # ключ для доступа из сети (пусто — без ключа)
STRATA_MIN_FREE_GB="${STRATA_MIN_FREE_GB:-90}" # модели занимают 70–120 ГБ
# Basalt: пусто — репозиторий под видеокарту (RTX 50 — jesdga95/basalt, RTX 40 — KurrynDev13/Basalt-Ada)
BASALT_REPO="${BASALT_REPO:-}"
BASALT_REF="${BASALT_REF:-latest}"             # latest — последний релиз или тег, например v0.12.0
BASALT_PORT="${BASALT_PORT:-8150}"             # у Basalt по умолчанию тоже 8080
BASALT_API_KEY="${BASALT_API_KEY:-}"           # пусто — ключ создаётся сам (папка Basalt, файл api_key)
BASALT_MODEL="${BASALT_MODEL:-}"               # сразу эта модель: qwen4, qwen4-stq, gemma4, muse, inkling, mistral5, flash-next или автор/репозиторий на Hugging Face
BASALT_CONTEXT="${BASALT_CONTEXT:-131072}"     # контекст для новых моделей, токенов
HF_TOKEN="${HF_TOKEN:-}"                       # токен Hugging Face на один запуск; пусто — сохранённый или спросить (пункт Basalt)
BASALT_CUBLAS="${BASALT_CUBLAS:-13.0.2.14}"    # cuBLAS 13.0.2 — с ней собраны релизы Basalt
POLYSTRATA_REPO="${POLYSTRATA_REPO:-https://github.com/simplexai-labs/PolyStrata.git}"
POLYSTRATA_PORT="${POLYSTRATA_PORT:-8120}"     # у PolyStrata по умолчанию тоже 8080
POLYSTRATA_BUILD="${POLYSTRATA_BUILD:-0}"
POLYSTRATA_API_KEY="${POLYSTRATA_API_KEY:-$STRATA_API_KEY}"
POLYSTRATA_MIN_FREE_GB="${POLYSTRATA_MIN_FREE_GB:-50}"   # модели от 11 до 181 ГБ
# Версия PolyStrata: latest — последний релиз (готовый движок скачивается, ничего не собирается),
# тег (например v0.2.20-poly.10) — именно он, main — свежая ветка (движок собирается из исходников)
POLYSTRATA_REF="${POLYSTRATA_REF:-latest}"
POLYSTRATA_FAMILY="${POLYSTRATA_FAMILY:-}"     # сразу эта модель: qwen4, qwen36, glm, gemma4 … (пусто — спросит установщик)
POLYSTRATA_BASINKV="${POLYSTRATA_BASINKV:-}"   # 1 — BasinKV (длинный контекст в малой видеопамяти), 0 — нет, пусто — спросить

DSH_VERSION="${DSH_VERSION:-latest}"           # DeepSeek Harness: latest, alpha или номер версии
DSH_PORT="${DSH_PORT:-3080}"
COOLER_REPO="${COOLER_REPO:-DerKyberTakt/ocypus-a62-linux}"   # драйвер дисплея Ocypus Iota A62
COOLER_REF="${COOLER_REF:-261b72e02a18ca9c3787e8dd657faded84c58c2d}"   # v0.2.0
COOLER_SHA256="${COOLER_SHA256:-c66b8a764c8e1267ac183d4aae8abbc29f7fdc4f574b392f0d9c54d05563c066}"
COOLER_METHOD="${COOLER_METHOD:-}"             # feature | output (если дисплей не загорается); пусто — как в настройках, иначе feature

LOG_FILE="${LOG_FILE:-$HOME/fedora-rtx5080-setup.log}"
# ----------------------------------------------------------------------------

# --- Вывод -------------------------------------------------------------------
c_reset=$'\e[0m'; c_blue=$'\e[1;34m'; c_green=$'\e[1;32m'; c_yellow=$'\e[1;33m'; c_red=$'\e[1;31m'
step() { echo; echo "${c_blue}==> $*${c_reset}"; }
ok()   { echo "${c_green}  ✔ $*${c_reset}"; }
warn() { echo "${c_yellow}  ! $*${c_reset}"; }
die()  { echo "${c_red}  ✘ $*${c_reset}" >&2; exit 1; }

set_err_trap() {
    trap 'echo "${c_red}Ошибка в строке $LINENO: $BASH_COMMAND${c_reset}" >&2; echo "Лог: $LOG_FILE" >&2' ERR
}
set_err_trap

NOTES=()          # то, что нужно сказать пользователю в конце
NEED_REBOOT=0

# --- Предварительные проверки (без sudo) --------------------------------------
detect_env() {
    [[ $EUID -ne 0 ]] || die "Запускайте от обычного пользователя (sudo скрипт вызовет сам)."
    [[ -r /etc/fedora-release ]] || die "Это не Fedora."
    command -v dnf >/dev/null || die "dnf не найден."

    FEDORA_VER="$(rpm -E %fedora)"
    ARCH="$(uname -m)"
    [[ $ARCH == x86_64 ]] || die "Поддерживается только x86_64 (обнаружено: $ARCH)."

    # Папка «Документы» с учётом локали (может быть ~/Документы)
    DOCS_DIR="$(xdg-user-dir DOCUMENTS 2>/dev/null || true)"
    if [[ -z $DOCS_DIR || $DOCS_DIR == "$HOME" ]]; then
        DOCS_DIR="$HOME/Documents"
    fi
    CUTMOVIE_DIR="${CUTMOVIE_DIR:-$DOCS_DIR/cut_movie}"
    STRATA_DIR="${STRATA_DIR:-$DOCS_DIR/Strata}"
    BASALT_DIR="${BASALT_DIR:-$DOCS_DIR/Basalt}"
    POLYSTRATA_DIR="${POLYSTRATA_DIR:-$DOCS_DIR/PolyStrata}"
    DSH_WORKDIR="${DSH_WORKDIR:-$DOCS_DIR/dsh}"    # папка, с которой работает агент DeepSeek Harness
}

# --- sudo и общие настройки перед установкой -----------------------------------
preflight() {   # preflight [1|0] — 0: выбранным пунктам sudo не нужен
    mkdir -p "$DOCS_DIR" "$HOME/.local/bin" "$HOME/.local/share/applications"
    echo "Fedora $FEDORA_VER ($ARCH), пользователь: $USER"
    echo "Документы: $DOCS_DIR"
    echo "Лог: $LOG_FILE"
    [[ ${1:-1} == 1 ]] || return 0

    # sudo один раз и держим его «тёплым», пока работает скрипт
    sudo -v
    while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
    SUDO_KEEPALIVE_PID=$!
    trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT

    # Fedora 44 убрала /etc/pki/tls/certs/ca-bundle.crt, а старый grafana.repo (пункт 10) ссылался
    # на него: dnf пишет «Curl error (77): Problem with the SSL CA cert». Без строки берётся системный.
    local repo=/etc/yum.repos.d/grafana.repo ca
    if [[ -f $repo ]] && ca="$(sed -n 's/^sslcacert=//p' "$repo")" && [[ -n $ca && ! -e $ca ]]; then
        sudo sed -i '/^sslcacert=/d' "$repo"
        echo "  grafana.repo: убрал ссылку на несуществующий $ca"
    fi

    # Ускоряем dnf
    if ! grep -q '^max_parallel_downloads' /etc/dnf/dnf.conf; then
        echo 'max_parallel_downloads=10' | sudo tee -a /etc/dnf/dnf.conf >/dev/null
    fi
}

# dnf, который переживает недоступность openh264. Этот пакет лежит не в зеркалах Fedora, а на сервере Cisco
# (ciscobinary.openh264.org), который открывается не из всех сетей, а dnf из-за него отменяет всё остальное.
# При ошибке — ещё одна попытка без этого репозитория; уже скачанные пакеты берутся из кеша.
CISCO_REPO_FILE=/etc/yum.repos.d/fedora-cisco-openh264.repo
dnf_try() {
    if sudo dnf "$@"; then return 0; fi
    [[ -f $CISCO_REPO_FILE ]] || die "dnf $1 не выполнен — причина выше"
    warn "dnf завершился с ошибкой — повторяю без репозитория openh264 (сервер Cisco доступен не из всех сетей)"
    sudo dnf "$@" --disable-repo=fedora-cisco-openh264 || die "dnf $1 не выполнен и без репозитория openh264 — причина выше"
    NOTES+=("Репозиторий openh264 (Cisco) был пропущен: dnf с ним завершался ошибкой. Если позже откроется — 'sudo dnf upgrade'.")
}

# --- 1. RPM Fusion ------------------------------------------------------------
install_rpmfusion() {
    step "RPM Fusion"
    if rpm -q rpmfusion-free-release rpmfusion-nonfree-release >/dev/null 2>&1; then
        ok "уже установлен"
    else
        sudo dnf install -y \
            "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VER}.noarch.rpm" \
            "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VER}.noarch.rpm"
        ok "репозитории добавлены"
    fi
    # AppStream-метаданные (чтобы пакеты RPM Fusion были видны в GNOME Software)
    sudo dnf install -y rpmfusion-\*-appstream-data >/dev/null 2>&1 || true

    step "Обновление системы (может занять время)"
    dnf_try upgrade --refresh -y
    ok "система обновлена"

    sudo dnf install -y git curl wget tar unzip which pciutils
}

# --- 2. Драйвер NVIDIA (akmods) ----------------------------------------------
latest_kernel() {
    rpm -q kernel-core --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' | sort -V | tail -n1
}

setup_secure_boot_key() {
    # https://rpmfusion.org/Howto/Secure%20Boot
    if ! command -v mokutil >/dev/null; then
        sudo dnf install -y mokutil
    fi
    if ! mokutil --sb-state 2>/dev/null | grep -qi 'SecureBoot enabled'; then
        ok "Secure Boot выключен — подпись модуля не нужна"
        return
    fi

    warn "Secure Boot включён — модуль NVIDIA нужно подписать своим ключом"
    sudo dnf install -y kmodtool akmods mokutil openssl
    sudo kmodgenca -a

    if mokutil --test-key /etc/pki/akmods/certs/public_key.der 2>&1 | grep -qi 'already enrolled'; then
        ok "ключ akmods уже зарегистрирован в MOK"
        return
    fi

    echo
    echo "  Сейчас mokutil попросит придумать ОДНОРАЗОВЫЙ пароль (дважды)."
    echo "  После перезагрузки появится синий экран MOK Manager:"
    echo "    Enroll MOK → Continue → Yes → ввести этот пароль → Reboot"
    echo
    sudo mokutil --import /etc/pki/akmods/certs/public_key.der
    NOTES+=("Secure Boot: при перезагрузке выберите «Enroll MOK» и введите пароль, заданный в mokutil. Без этого драйвер NVIDIA не загрузится.")
}

install_nvidia() {
    step "Драйвер NVIDIA (akmod-nvidia)"
    if ! lspci | grep -qi 'vga.*nvidia\|3d.*nvidia'; then
        warn "Видеокарта NVIDIA не обнаружена через lspci — продолжаю всё равно"
    fi

    setup_secure_boot_key

    local kver
    kver="$(latest_kernel)"

    sudo dnf install -y "kernel-devel-${kver%.*}" 2>/dev/null || sudo dnf install -y kernel-devel
    sudo dnf install -y akmod-nvidia xorg-x11-drv-nvidia-cuda xorg-x11-drv-nvidia-power
    # Необязательные дополнения: NVDEC через VA-API, настройки, vulkaninfo
    sudo dnf install -y --skip-unavailable nvidia-settings libva-nvidia-driver vulkan-tools

    # Сохранение видеопамяти при сне/гибернации (RPM Fusion: experimental)
    sudo systemctl enable nvidia-suspend.service nvidia-resume.service nvidia-hibernate.service || true

    step "Сборка модуля ядра для $kver (до ~5 минут)"
    sudo akmods --force --kernels "$kver" || true

    local i
    for i in $(seq 1 60); do
        if modinfo -F version nvidia -k "$kver" >/dev/null 2>&1; then
            break
        fi
        sleep 5
    done
    if modinfo -F version nvidia -k "$kver" >/dev/null 2>&1; then
        ok "модуль nvidia $(modinfo -F version nvidia -k "$kver") собран для $kver"
        # Модуль должен попасть в initramfs, чтобы nouveau не перехватил карту
        sudo dracut --force --kver "$kver"
    else
        warn "модуль ещё не собран; смотрите: journalctl -u akmods, /var/cache/akmods/nvidia/"
        NOTES+=("Модуль nvidia не собрался во время установки — проверьте 'modinfo -F version nvidia' после перезагрузки.")
    fi
    NEED_REBOOT=1
}

# --- 3. Power limit -----------------------------------------------------------
install_power_limit() {
    step "nvidia-power-limit.service (${POWER_LIMIT_W} Вт)"

    # Значение вынесено в отдельный файл — менять можно без правки юнита
    sudo tee /etc/default/nvidia-power-limit >/dev/null <<EOF
# Лимит мощности GPU в ваттах (RTX 5080: стоковый 360 Вт).
# После изменения: sudo systemctl restart nvidia-power-limit.service
POWER_LIMIT=${POWER_LIMIT_W}
EOF

    sudo tee /usr/local/bin/nvidia-power-limit >/dev/null <<'EOF'
#!/usr/bin/env bash
# Устанавливает power limit для всех NVIDIA GPU (значение из /etc/default/nvidia-power-limit)
set -euo pipefail
POWER_LIMIT="${POWER_LIMIT:-250}"
[[ -r /etc/default/nvidia-power-limit ]] && . /etc/default/nvidia-power-limit

# Ждём, пока драйвер поднимется (до 60 с)
for _ in $(seq 1 30); do
    nvidia-smi -L >/dev/null 2>&1 && break
    sleep 2
done
nvidia-smi -L >/dev/null 2>&1 || { echo "nvidia-smi недоступен" >&2; exit 1; }

nvidia-smi -pm 1 >/dev/null || true   # persistence mode, чтобы лимит не сбрасывался

while IFS=', ' read -r idx min max; do
    min="${min%.*}"; max="${max%.*}"
    want="$POWER_LIMIT"
    (( want < min )) && want="$min"
    (( want > max )) && want="$max"
    echo "GPU $idx: power limit ${want} W (допустимо ${min}-${max} W)"
    nvidia-smi -i "$idx" -pl "$want"
done < <(nvidia-smi --query-gpu=index,power.min_limit,power.max_limit --format=csv,noheader,nounits)
EOF
    sudo chmod 755 /usr/local/bin/nvidia-power-limit

    # Запуск при загрузке и повторно после выхода из сна (лимит сбрасывается на resume)
    sudo tee /etc/systemd/system/nvidia-power-limit.service >/dev/null <<'EOF'
[Unit]
Description=Set NVIDIA GPU power limit
After=systemd-modules-load.service nvidia-persistenced.service suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
ConditionPathExists=/usr/bin/nvidia-smi

[Service]
Type=oneshot
ExecStart=/usr/local/bin/nvidia-power-limit

[Install]
WantedBy=multi-user.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
EOF

    sudo systemctl daemon-reload
    sudo systemctl enable nvidia-power-limit.service
    ok "сервис включён — будет срабатывать при каждой загрузке и после сна"

    # Применяем лимит сразу, не дожидаясь перезагрузки
    if nvidia-smi -L >/dev/null 2>&1; then
        if sudo systemctl restart nvidia-power-limit.service; then
            ok "лимит применён сейчас: $(nvidia-smi --query-gpu=power.limit --format=csv,noheader | head -n1)"
        else
            warn "сервис не смог применить лимит — последние строки журнала:"
            sudo journalctl -u nvidia-power-limit.service -n 15 --no-pager || true
        fi
    else
        warn "драйвер NVIDIA ещё не загружен — лимит применится сам после перезагрузки"
    fi
    NOTES+=("Power limit: ${POWER_LIMIT_W} Вт. Изменить — /etc/default/nvidia-power-limit, проверить — 'nvidia-smi -q -d POWER'.")
}

# --- git: клонирование / обновление ------------------------------------------
# Вывод идёт через tee (не терминал), поэтому git сам прогресс не показывает —
# включаем его явно. --depth 1: качаем только последнюю версию, без истории.
clone_or_update() {
    local url="$1" dir="$2"
    if [[ -d $dir ]] && ! git -C "$dir" rev-parse -q --verify HEAD >/dev/null 2>&1; then
        # Остатки прерванного клонирования — откладываем в сторону, не удаляем
        local bak
        bak="$dir.broken-$(date +%Y%m%d-%H%M%S)"
        warn "в $dir незавершённый клон — переношу в $bak"
        mv "$dir" "$bak"
    fi
    if [[ -d $dir/.git ]]; then
        git -C "$dir" pull --ff-only --progress || warn "git pull не удался — оставляю текущую версию"
    else
        git clone --depth 1 --progress "$url" "$dir"
    fi
}

# --- 4. ComfyUI ---------------------------------------------------------------
install_comfyui() {
    local dir="$DOCS_DIR/ComfyUI"
    step "ComfyUI → $dir"

    sudo dnf install -y "$COMFY_PYTHON" "${COMFY_PYTHON}-devel" gcc gcc-c++ git \
        || sudo dnf install -y python3 python3-devel gcc gcc-c++ git
    local py="$COMFY_PYTHON"
    command -v "$py" >/dev/null || py=python3
    echo "  Python: $($py --version)"

    clone_or_update https://github.com/Comfy-Org/ComfyUI.git "$dir"

    if [[ ! -x $dir/venv/bin/python ]]; then
        "$py" -m venv "$dir/venv"
    fi
    local vpy="$dir/venv/bin/python"
    "$vpy" -m pip install --upgrade pip wheel setuptools
    # PyTorch строго из индекса CUDA-сборок (cu130 поддерживает sm_120 / RTX 50xx)
    echo "  Скачиваю PyTorch + CUDA-библиотеки (~3 ГБ) — строки появляются по одной на файл, это не зависание"
    "$vpy" -m pip install --upgrade torch torchvision torchaudio \
        --index-url "https://download.pytorch.org/whl/${PYTORCH_CUDA}"
    "$vpy" -m pip install -r "$dir/requirements.txt"
    if [[ -f $dir/manager_requirements.txt ]]; then
        "$vpy" -m pip install -r "$dir/manager_requirements.txt"
    fi

    cat > "$dir/run.sh" <<EOF
#!/usr/bin/env bash
# Запуск ComfyUI: http://127.0.0.1:8188
cd "$dir"
exec "$dir/venv/bin/python" main.py --enable-manager --listen 127.0.0.1 --port 8188 "\$@"
EOF
    chmod +x "$dir/run.sh"
    ln -sf "$dir/run.sh" "$HOME/.local/bin/comfyui"

    cat > "$HOME/.local/share/applications/comfyui.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=ComfyUI
Comment=Stable Diffusion / Flux node UI (http://127.0.0.1:8188)
Exec="$dir/run.sh" --auto-launch
Icon=applications-graphics
Terminal=true
Categories=Graphics;
EOF
    ok "ComfyUI установлен. Запуск: comfyui  (или ярлык в меню)"
    prepare_comfy_manager "$dir" install
    NOTES+=("ComfyUI: $dir — модели кладите в $dir/models/checkpoints. Запуск: 'comfyui'.")
}

# --- 5. llama.cpp -------------------------------------------------------------
add_cuda_repo() {
    # Ищем репозиторий NVIDIA для текущей Fedora, иначе — ближайший младший
    local v repo_url=""
    for v in $(seq "$FEDORA_VER" -1 $((FEDORA_VER - 3))); do
        local url="https://developer.download.nvidia.com/compute/cuda/repos/fedora${v}/x86_64/cuda-fedora${v}.repo"
        if curl -fsI "$url" >/dev/null 2>&1; then repo_url="$url"; CUDA_REPO_VER="$v"; break; fi
    done
    [[ -n $repo_url ]] || return 1

    local repo_file="/etc/yum.repos.d/cuda-fedora${CUDA_REPO_VER}.repo"
    if [[ ! -f $repo_file ]]; then
        curl -fsSL "$repo_url" | sudo tee "$repo_file" >/dev/null
        # Драйвер берём ТОЛЬКО из RPM Fusion — из репо NVIDIA ставим лишь toolkit
        echo 'exclude=nvidia-driver* nvidia-modprobe* nvidia-persistenced* nvidia-settings* nvidia-libXNVCtrl* nvidia-xconfig* kmod-nvidia* akmod-nvidia* dkms-nvidia* xorg-x11-drv-nvidia* libnvidia* nvidia-kmod* cuda-drivers*' \
            | sudo tee -a "$repo_file" >/dev/null
    fi
    [[ $CUDA_REPO_VER == "$FEDORA_VER" ]] || warn "CUDA-репозиторий для Fedora $FEDORA_VER нет, использую fedora$CUDA_REPO_VER"
}

build_llama_cuda() {
    local src="$1"
    export PATH="/usr/local/cuda/bin:$PATH"
    command -v nvcc >/dev/null || return 1
    echo "  nvcc: $(nvcc --version | tail -n1)"
    rm -rf "$src/build"
    cmake -S "$src" -B "$src/build" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_SHARED_LIBS=OFF \
        -DLLAMA_BUILD_TESTS=OFF \
        -DGGML_CUDA=ON \
        -DCMAKE_CUDA_ARCHITECTURES="$CUDA_ARCH" \
        -DCMAKE_CUDA_COMPILER=/usr/local/cuda/bin/nvcc \
        -DCMAKE_CUDA_FLAGS="-allow-unsupported-compiler" \
    && cmake --build "$src/build" -j"$(nproc)"
}

build_llama_vulkan() {
    local src="$1"
    rm -rf "$src/build"
    cmake -S "$src" -B "$src/build" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_SHARED_LIBS=OFF \
        -DLLAMA_BUILD_TESTS=OFF \
        -DGGML_VULKAN=ON \
    && cmake --build "$src/build" -j"$(nproc)"
}

install_llama() {
    local src="$HOME/.local/src/llama.cpp"
    step "llama.cpp (backend: $LLAMA_BACKEND) → $src"

    sudo dnf install -y cmake ninja-build gcc gcc-c++ git libcurl-devel openssl-devel
    # Зависимости Vulkan-бэкенда (запасной вариант, если CUDA не соберётся)
    sudo dnf install -y --skip-unavailable vulkan-headers vulkan-loader-devel glslc glslang

    mkdir -p "$(dirname "$src")"
    clone_or_update https://github.com/ggml-org/llama.cpp.git "$src"

    local built=""
    if [[ $LLAMA_BACKEND == cuda ]]; then
        if add_cuda_repo && sudo dnf install -y cuda-toolkit; then
            if build_llama_cuda "$src"; then
                built=cuda
            else
                warn "сборка с CUDA не удалась (часто — слишком новый gcc для nvcc). Пробую Vulkan."
            fi
        else
            warn "не удалось поставить CUDA toolkit. Пробую Vulkan."
        fi
    fi
    if [[ -z $built ]]; then
        build_llama_vulkan "$src" || die "llama.cpp не собрался ни с CUDA, ни с Vulkan"
        built=vulkan
    fi

    cmake --install "$src/build" --prefix "$HOME/.local" >/dev/null
    ok "llama.cpp собран ($built): llama-cli, llama-server в ~/.local/bin"
    NOTES+=("llama.cpp ($built): 'llama-server -hf ggml-org/gemma-3-4b-it-GGUF -ngl 99' → http://127.0.0.1:8080. Обновить: перезапустить скрипт с INSTALL_LLAMA=1.")
}

install_ollama() {
    step "Ollama"
    if command -v ollama >/dev/null; then
        ok "уже установлен ($(ollama --version 2>/dev/null | head -n1))"
    else
        curl -fsSL https://ollama.com/install.sh | sh
        ok "Ollama установлен (systemd: ollama.service)"
    fi
    if ! systemctl is-active -q ollama.service 2>/dev/null; then
        sudo systemctl enable -q --now ollama.service 2>/dev/null || true
    fi
    ollama_wait
    ollama_info
}

# Адрес службы: OLLAMA_HOST из её окружения (systemctl edit ollama), иначе 127.0.0.1:11434 → «хост порт»
ollama_addr() {
    local h
    h="$(systemctl show ollama.service -p Environment --value 2>/dev/null | tr ' ' '\n' \
        | sed -n 's/^"\{0,1\}OLLAMA_HOST=//p' | tr -d '"' | tail -n1 || true)"
    h=${h#http://}; h=${h#https://}; h=${h%/}
    [[ -n $h ]] || h=127.0.0.1:11434
    [[ $h == *:* ]] || h="$h:11434"
    echo "${h%:*} ${h##*:}"
}

# Версия запущенной Ollama (пусто — не отвечает)
ollama_version() {
    local port
    read -r _ port <<< "$(ollama_addr)"
    curl -fs --max-time 3 "http://127.0.0.1:$port/api/version" 2>/dev/null \
        | python3 -c 'import json, sys; print(json.load(sys.stdin).get("version", ""))' 2>/dev/null || true
}

# Служба только что запущена — ждём ответа до 15 с
ollama_wait() {
    local i
    for i in $(seq 1 15); do
        [[ -z $(ollama_version) ]] || return 0
        sleep 1
    done
    return 0
}

# Где работает Ollama: адрес на этом компьютере и в локальной сети
ollama_info() {
    local host port ver ip
    read -r host port <<< "$(ollama_addr)"
    ver="$(ollama_version)"
    if [[ -z $ver ]]; then
        warn "Ollama не отвечает на 127.0.0.1:$port — запустить: пункт $(num ollama_toggle)"
        return 0
    fi
    ok "Ollama $ver работает"
    echo "  На этом компьютере:  http://127.0.0.1:$port"
    if [[ $host == 0.0.0.0 || $host == "[::]" || -z $host ]]; then
        for ip in $(lan_ips); do echo "  В локальной сети:    http://$ip:$port"; done
        if systemctl is-active -q firewalld 2>/dev/null; then
            echo "  Если с другого устройства не открывается — порт в firewalld:"
            echo "    sudo firewall-cmd --permanent --add-port=$port/tcp && sudo firewall-cmd --reload"
        fi
    else
        echo "  Из локальной сети:   закрыто (слушает $host). Открыть: sudo systemctl edit ollama →"
        echo "                       [Service] Environment=OLLAMA_HOST=0.0.0.0, затем sudo systemctl restart ollama"
    fi
    echo "  API: /api (Ollama), /v1 (совместимый с OpenAI). Модели: ollama list, скачать: ollama pull <имя>"
}

# Запуск / остановка службы Ollama (с автозапуском при загрузке и без него)
ollama_toggle() {
    step "Ollama: запуск / остановка"
    if ! command -v ollama >/dev/null 2>&1; then
        warn "Ollama не установлена — пункт $(num ollama)"
        return 0
    fi
    if systemctl is-active -q ollama.service 2>/dev/null; then
        sudo systemctl disable -q --now ollama.service
        if systemctl is-active -q ollama.service 2>/dev/null; then
            warn "Ollama ещё работает: systemctl status ollama"
        else
            ok "Ollama остановлена и убрана из автозапуска — модели выгружены, видеопамять свободна"
        fi
    else
        sudo systemctl enable -q --now ollama.service
        ollama_wait
        ollama_info
        echo "  Автозапуск при загрузке включён"
    fi
}

# Строка для меню: работает ли Ollama и где
ollama_state() {
    local host port
    if systemctl is-active -q ollama.service 2>/dev/null; then
        read -r host port <<< "$(ollama_addr)"
        echo "работает: http://127.0.0.1:$port"
    else
        echo "остановлена"
    fi
}

# --- 6. LM Studio -------------------------------------------------------------
install_lmstudio() {
    local appdir="$HOME/Applications"
    local app="$appdir/LM-Studio.AppImage"
    step "LM Studio → $app"

    # AppImage требует FUSE2
    sudo dnf install -y fuse fuse-libs

    mkdir -p "$appdir"
    local url
    url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://lmstudio.ai/download/latest/linux/x64)"
    echo "  $url"
    curl -fL --progress-bar -o "$app.part" "$url"
    mv -f "$app.part" "$app"
    chmod +x "$app"

    # Иконка из AppImage
    local icon="applications-science" tmp
    tmp="$(mktemp -d)"
    if (cd "$tmp" && "$app" --appimage-extract '*.png' >/dev/null 2>&1); then
        local png
        png="$(find "$tmp/squashfs-root" -maxdepth 1 -name '*.png' | head -n1)"
        [[ -z $png ]] && png="$(find "$tmp/squashfs-root" -name '*.png' -path '*512*' | head -n1)"
        if [[ -n $png ]]; then
            mkdir -p "$HOME/.local/share/icons"
            cp "$png" "$HOME/.local/share/icons/lm-studio.png"
            icon="$HOME/.local/share/icons/lm-studio.png"
        fi
    fi
    rm -rf "$tmp"

    cat > "$HOME/.local/share/applications/lm-studio.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=LM Studio
Comment=Run local LLMs
Exec="$app" %U
Icon=$icon
Terminal=false
Categories=Development;Utility;
StartupWMClass=LM Studio
EOF
    ln -sf "$app" "$HOME/.local/bin/lm-studio"
    update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
    ok "LM Studio установлен (меню приложений или 'lm-studio')"
    NOTES+=("LM Studio: после первого запуска CLI включается командой '~/.lmstudio/bin/lms bootstrap'.")
}

# --- 9. Мониторинг -------------------------------------------------------------
# Ищем monitoring/setup-monitoring.sh: MONITORING_SCRIPT, рядом, уровнем выше, в $HOME
find_monitoring_script() {
    local c
    for c in "${MONITORING_SCRIPT:-}" \
             "$SCRIPT_DIR/monitoring/setup-monitoring.sh" \
             "$SCRIPT_DIR/../monitoring/setup-monitoring.sh"; do
        if [[ -n $c && -f $c ]]; then realpath "$c"; return 0; fi
    done
    c="$(find "$HOME" -maxdepth 5 -path '*/monitoring/setup-monitoring.sh' -not -path '*/.*' \
            -print -quit 2>/dev/null || true)"
    [[ -n $c ]] && echo "$c"
}

monitoring_installed() { [[ -f /etc/systemd/system/victoriametrics.service ]]; }
monitoring_state() {
    if systemctl is-active -q victoriametrics.service 2>/dev/null; then echo "работает"; else echo "остановлен"; fi
}

# Запуск в фоне / остановка: службы systemd (см. monitoring/setup-monitoring.sh --start | --stop)
monitoring_ctl() {   # monitoring_ctl start|stop
    local script
    if ! monitoring_installed; then
        warn "мониторинг не установлен — сначала пункт $(num monitoring)"
        return 0
    fi
    if ! script="$(find_monitoring_script)"; then
        warn "не найден monitoring/setup-monitoring.sh — обновите скрипт (пункт $(num self_update))"
        return 0
    fi
    bash "$script" "--$1"
    [[ $1 != start ]] || NOTES+=("Grafana: http://127.0.0.1:3000 — мониторинг работает в фоне и стартует при загрузке.")
}

install_monitoring() {
    local script
    step "Мониторинг: VictoriaMetrics + Grafana"
    script="$(find_monitoring_script)" \
        || die "не найден monitoring/setup-monitoring.sh (искал рядом со скриптом, уровнем выше и в $HOME). Скопируйте папку monitoring рядом с $(basename "$0") или запустите с MONITORING_SCRIPT=/путь/к/setup-monitoring.sh"
    echo "  $script"
    bash "$script"
    NOTES+=("Grafana: http://127.0.0.1:3000 (admin / admin при первом входе).")
}

# --- 10/11. Swap ----------------------------------------------------------------
ask_yes() {   # ask_yes "Вопрос" [ответ по умолчанию 0|1]
    local ans def="${2:-0}"
    if [[ ! -t 0 ]]; then return $(( def == 1 ? 0 : 1 )); fi
    read -r -p "  $1 1 — да, 0 — нет [$def]: " ans || true
    ans="${ans//[[:space:]]/}"
    [[ ${ans:-$def} == 1 ]]
}

swap_active() { [[ " $(swapon --show=NAME --noheadings 2>/dev/null | tr '\n' ' ') " == *" $1 "* ]]; }

# Все swap по строке «имя|тип|размер|состояние»: активные, записи из fstab и наш файл
list_swaps() {
    local name type size seen=" "
    while read -r name type size; do
        [[ -n $name ]] || continue
        [[ $name == /dev/zram* ]] && type=zram
        echo "$name|$type|$size|активен"
        seen+="$name "
    done < <(swapon --show=NAME,TYPE,SIZE --noheadings --raw 2>/dev/null)

    while read -r name; do
        [[ -n $name && $seen != *" $name "* ]] || continue
        if [[ -f $name ]]; then
            echo "$name|file|$(du -h --apparent-size "$name" 2>/dev/null | cut -f1)|не активен"
        else
            echo "$name|partition|?|не активен"
        fi
        seen+="$name "
    done < <(awk '$1 !~ /^#/ && $3 == "swap" {print $1}' /etc/fstab 2>/dev/null || true
             if [[ -f $SWAP_FILE ]]; then echo "$SWAP_FILE"; fi)
}

swap_summary() {
    local name type size state out=""
    while IFS='|' read -r name type size state; do
        [[ $state == активен ]] && out+="${out:+, }${name#/dev/} $size"
    done < <(list_swaps)
    echo "${out:-нет}"
}

# Убирает swap-строки для устройства из /etc/fstab: delete — удалить, comment — закомментировать
fstab_drop() {
    local name="$1" uuid="$2" mode="$3" cond content
    cond='$1 !~ /^#/ && $3 == "swap" && ($1 == n || (u != "UUID=" && $1 == u))'
    awk -v n="$name" -v u="UUID=$uuid" "$cond {f=1} END {exit !f}" /etc/fstab || return 0
    sudo cp -a /etc/fstab "/etc/fstab.bak-$(date +%Y%m%d-%H%M%S)"
    content="$(awk -v n="$name" -v u="UUID=$uuid" -v mode="$mode" "
        $cond { if (mode == \"comment\") print \"# \" \$0 \"   # отключено fedora-rtx5080-setup\"; next }
        { print }" /etc/fstab)"
    [[ -n $content ]] || die "не удалось разобрать /etc/fstab — файл не тронут"
    printf '%s\n' "$content" | sudo tee /etc/fstab >/dev/null
    sudo systemctl daemon-reload
}

remove_swap_entry() {
    local name="$1" type="$2" state="$3" uuid dir
    if [[ $state == активен ]]; then
        echo "  swapoff $name (данные из swap вернутся в RAM, может занять время)…"
        sudo swapoff "$name"
    fi
    case $type in
        zram)
            # Пустой конфиг в /etc перекрывает /usr/lib/systemd/zram-generator.conf → zram не создаётся
            if [[ -f /etc/systemd/zram-generator.conf ]] \
                && ! grep -q fedora-rtx5080-setup /etc/systemd/zram-generator.conf; then
                sudo cp -a /etc/systemd/zram-generator.conf /etc/systemd/zram-generator.conf.bak
            fi
            echo "# zram отключён fedora-rtx5080-setup. Вернуть: sudo rm /etc/systemd/zram-generator.conf" \
                | sudo tee /etc/systemd/zram-generator.conf >/dev/null
            sudo systemctl daemon-reload
            sudo systemctl stop "systemd-zram-setup@${name#/dev/}.service" 2>/dev/null || true
            ok "zram $name отключён и не включится после перезагрузки"
            ;;
        file)
            fstab_drop "$name" "" delete
            sudo rm -f "$name"
            sudo semanage fcontext -d "$name" >/dev/null 2>&1 || true
            # Пустой каталог/подтом /swap, созданный этим скриптом, тоже убираем
            dir="$(dirname "$name")"
            if [[ $name == "$SWAP_FILE" && -d $dir && -z "$(sudo ls -A "$dir")" ]]; then
                sudo btrfs subvolume delete "$dir" >/dev/null 2>&1 || sudo rmdir "$dir" || true
            fi
            ok "swap-файл $name удалён"
            ;;
        *)
            if [[ $name == UUID=* ]]; then
                uuid="${name#UUID=}"
            else
                uuid="$(sudo blkid -s UUID -o value "$name" 2>/dev/null || true)"
            fi
            fstab_drop "$name" "$uuid" comment
            ok "раздел $name отключён: строка в /etc/fstab закомментирована, сам раздел не тронут"
            ;;
    esac
}

remove_swap() {
    step "Удаление swap"
    local rows=() row i name type size state hint choice tok picked=()
    while IFS= read -r row; do rows+=("$row"); done < <(list_swaps)
    if (( ${#rows[@]} == 0 )); then
        ok "swap не настроен — удалять нечего"
        return 0
    fi
    for i in "${!rows[@]}"; do
        IFS='|' read -r name type size state <<<"${rows[i]}"
        case $type in
            zram) hint="zram: сжатый swap в RAM (Fedora по умолчанию)" ;;
            file) hint="swap-файл" ;;
            *)    hint="раздел диска" ;;
        esac
        printf '   %d) %s  %s  %s — %s\n' $((i + 1)) "$name" "$size" "$state" "$hint"
    done
    echo "   0) Отмена"
    if [[ ! -t 0 ]]; then
        warn "для выбора нужен терминал — пропускаю"
        return 0
    fi
    read -r -p "  Что удалить (можно несколько через пробел): " choice || true
    for tok in ${choice//,/ }; do
        if [[ ! $tok =~ ^[0-9]+$ ]] || (( 10#$tok > ${#rows[@]} )); then
            warn "нет пункта «${tok}» — ничего не удаляю"
            return 0
        fi
        if (( 10#$tok == 0 )); then ok "отменено"; return 0; fi
        picked+=("${rows[10#$tok - 1]}")
    done
    if (( ${#picked[@]} == 0 )); then ok "ничего не выбрано"; return 0; fi

    echo "  Будет отключено и удалено:"
    for row in "${picked[@]}"; do echo "    • ${row%%|*}"; done
    if ! ask_yes "Продолжить?" 0; then ok "отменено"; return 0; fi
    for row in "${picked[@]}"; do
        IFS='|' read -r name type size state <<<"$row"
        remove_swap_entry "$name" "$type" "$state"
    done
    echo "  Сейчас: $(swap_summary)"
    if [[ $(swap_summary) == нет ]]; then
        warn "swap не осталось — при нехватке RAM процессы будет завершать OOM killer"
    fi
}

install_swap() {
    step "Swap-файл $SWAP_FILE"
    echo "  Сейчас: $(swap_summary)"
    local dir parent fstype ram_gb free_gb size def state
    dir="$(dirname "$SWAP_FILE")"
    ram_gb="$(awk '/^MemTotal/ {printf "%d", $2 / 1048576 + 0.5}' /proc/meminfo)"

    if [[ -e $SWAP_FILE ]]; then
        echo "  $SWAP_FILE уже есть ($(du -h --apparent-size "$SWAP_FILE" | cut -f1))."
        if ! ask_yes "Пересоздать с другим размером?" 0; then ok "оставляю как есть"; return 0; fi
        state="не активен"; if swap_active "$SWAP_FILE"; then state="активен"; fi
        remove_swap_entry "$SWAP_FILE" file "$state"
    fi

    parent="$dir"; while [[ ! -d $parent ]]; do parent="$(dirname "$parent")"; done
    free_gb="$(df -BG --output=avail "$parent" | tail -n1 | tr -dc '0-9')"
    def=$(( ram_gb < 32 ? ram_gb : 32 ))
    (( def <= free_gb / 2 )) || def=$(( free_gb / 4 ))

    size="$SWAP_SIZE_GB"
    if [[ -z $size ]]; then
        if [[ ! -t 0 ]]; then
            warn "нет терминала и не задан SWAP_SIZE_GB — пропускаю"
            return 0
        fi
        read -r -p "  Размер swap-файла в ГБ (RAM ${ram_gb} ГБ, свободно на диске ${free_gb} ГБ) [${def}]: " size || true
        size="${size//[[:space:]]/}"; size="${size:-$def}"
    fi
    if [[ ! $size =~ ^[0-9]+$ ]] || (( 10#$size == 0 )); then
        warn "размер должен быть целым числом ГБ, а не «${size}» — пропускаю"
        return 0
    fi
    size=$(( 10#$size ))
    if (( size > free_gb - 5 )); then
        warn "не хватает места: нужно ${size} ГБ + 5 ГБ запаса, свободно ${free_gb} ГБ — пропускаю"
        return 0
    fi

    fstype="$(findmnt -no FSTYPE --target "$parent")"
    echo "  Создаю ${size} ГБ на ${fstype}…"
    if [[ $fstype == btrfs ]]; then
        # Отдельный подтом — swap не попадёт в снапшоты; NOCOW и без сжатия выставит mkswapfile
        [[ -d $dir ]] || sudo btrfs subvolume create "$dir"
        sudo btrfs filesystem mkswapfile --size "${size}g" "$SWAP_FILE"
    else
        sudo mkdir -p "$dir"
        sudo fallocate -l "${size}G" "$SWAP_FILE" \
            || sudo dd if=/dev/zero of="$SWAP_FILE" bs=1M count=$(( size * 1024 )) status=progress
        sudo chmod 600 "$SWAP_FILE"
        sudo mkswap "$SWAP_FILE" >/dev/null
    fi

    # SELinux: без метки swapfile_t swapon при загрузке будет запрещён
    sudo dnf install -y -q --skip-unavailable policycoreutils-python-utils >/dev/null 2>&1 || true
    {
        if command -v semanage >/dev/null; then
            sudo semanage fcontext -a -t swapfile_t "$SWAP_FILE" 2>/dev/null \
                || sudo semanage fcontext -m -t swapfile_t "$SWAP_FILE"
            sudo restorecon -F "$SWAP_FILE"
        else
            sudo chcon -t swapfile_t "$SWAP_FILE"
        fi
    } || warn "не удалось выставить SELinux-метку swapfile_t"

    fstab_drop "$SWAP_FILE" "" delete
    echo "$SWAP_FILE none swap defaults,pri=10 0 0" | sudo tee -a /etc/fstab >/dev/null
    sudo systemctl daemon-reload
    sudo swapon --priority 10 "$SWAP_FILE"
    ok "swap-файл ${size} ГБ включён и прописан в /etc/fstab"
    echo "  Сейчас: $(swap_summary)"
    NOTES+=("Swap: $SWAP_FILE ${size} ГБ, приоритет 10 (zram, если есть, используется первым).")
}

# --- 13. Установка .deb-пакета ---------------------------------------------------
# Fedora не ставит .deb напрямую. Два способа:
#   distrobox — контейнер Ubuntu, где .deb ставится через apt со всеми зависимостями,
#               а программа экспортируется в меню Fedora (работает почти всегда);
#   alien     — конвертация в .rpm и установка в саму Fedora (только простые программы).
deb_box() { distrobox enter --no-tty "$DEB_BOX" -- "$@"; }

# Выбор .deb-файла: последние найденные в домашней папке или путь вручную → DEB_FILE
choose_deb() {
    local files=() f i n choice manual
    while IFS=$'\t' read -r _ f; do
        files+=("$f")
    done < <(find "$HOME" -maxdepth 3 -type f -iname '*.deb' -not -path '*/.*' -printf '%T@\t%p\n' 2>/dev/null \
                 | sort -rn | head -n 20)

    echo "  Найденные .deb (сначала новые):"
    for i in "${!files[@]}"; do
        f="${files[i]}"
        printf '   %d) %s  (%s, %s)\n' $((i + 1)) "${f#"$HOME"/}" \
            "$(du -h "$f" | cut -f1)" "$(date -r "$f" +%d.%m.%Y)"
    done
    (( ${#files[@]} > 0 )) || echo "   (в домашней папке .deb не найдено)"
    manual=$(( ${#files[@]} + 1 ))
    printf '   %d) Указать путь вручную (можно перетащить файл в окно терминала)\n' "$manual"
    echo "   0) Отмена"

    read -r -p "  Какой файл установить: " choice || true
    choice="${choice//[[:space:]]/}"
    if [[ ! $choice =~ ^[0-9]+$ ]] || (( 10#$choice == 0 || 10#$choice > manual )); then
        ok "отменено"
        return 1
    fi
    n=$((10#$choice))
    if (( n == manual )); then
        read -r -p "  Путь к .deb: " f || true
        # Перетаскивание в терминал даёт 'путь' или file:///путь
        f="${f#"${f%%[![:space:]]*}"}"; f="${f%"${f##*[![:space:]]}"}"
        f="${f#\'}"; f="${f%\'}"; f="${f#\"}"; f="${f%\"}"; f="${f#file://}"
        f="${f/#\~/$HOME}"
    else
        f="${files[n - 1]}"
    fi

    if [[ ! -f $f ]]; then
        warn "файл не найден: $f"
        return 1
    fi
    if [[ $(head -c 7 "$f") != '!<arch>' ]]; then
        warn "это не .deb-пакет: $f"
        return 1
    fi
    # Контейнер distrobox видит только домашнюю папку — файлы извне копируем в неё
    if [[ $(realpath "$f") != "$HOME"/* ]]; then
        mkdir -p "$HOME/.cache/deb-install"
        cp -f "$f" "$HOME/.cache/deb-install/"
        f="$HOME/.cache/deb-install/$(basename "$f")"
    fi
    DEB_FILE="$(realpath "$f")"
}

install_deb_distrobox() {
    local deb="$1" pkg ver line nv=() exported=0
    sudo dnf install -y distrobox podman
    if ! podman container exists "$DEB_BOX" 2>/dev/null; then
        nvidia-smi -L >/dev/null 2>&1 && nv=(--nvidia)   # драйвер NVIDIA хоста внутри контейнера
        echo "  Создаю контейнер $DEB_BOX ($DEB_IMAGE) — в первый раз это несколько минут…"
        distrobox create --yes --name "$DEB_BOX" --image "$DEB_IMAGE" ${nv[@]+"${nv[@]}"}
    fi

    pkg="$(deb_box dpkg-deb -f "$deb" Package | tr -d '\r')"
    ver="$(deb_box dpkg-deb -f "$deb" Version | tr -d '\r')"
    echo "  Пакет: $pkg $ver"
    deb_box sudo apt-get update
    deb_box sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y "$deb"

    # Ярлыки программы → меню Fedora; если ярлыков нет — команды → ~/.local/bin
    while IFS= read -r line; do
        deb_box distrobox-export --app "$(basename "$line" .desktop)"
        exported=1
    done < <(deb_box dpkg -L "$pkg" | tr -d '\r' | grep -E '^/usr/share/applications/[^/]+\.desktop$' || true)
    if (( exported == 0 )); then
        while IFS= read -r line; do
            deb_box distrobox-export --bin "$line" --export-path "$HOME/.local/bin"
            exported=1
        done < <(deb_box dpkg -L "$pkg" | tr -d '\r' | grep -E '^/usr/(local/)?s?bin/[^/]+$' || true)
    fi

    if (( exported == 1 )); then
        ok "$pkg установлен в контейнер $DEB_BOX и добавлен в меню приложений / ~/.local/bin"
    else
        ok "$pkg установлен в контейнер $DEB_BOX (ярлыков и команд в пакете не нашлось)"
    fi
    NOTES+=("$pkg (.deb): запуск — из меню приложений или 'distrobox enter $DEB_BOX -- <команда>'. Удалить: 'distrobox enter $DEB_BOX -- sudo apt remove $pkg'.")
}

install_deb_alien() {
    local deb="$1" work rpms=()
    if ! sudo dnf install -y alien rpm-build; then
        warn "alien недоступен — используйте способ 1 (distrobox)"
        return 0
    fi
    work="$(mktemp -d)"
    echo "  Конвертирую $(basename "$deb") в .rpm…"
    (cd "$work" && sudo alien --to-rpm --scripts "$deb")
    rpms=("$work"/*.rpm)
    if [[ ! -f ${rpms[0]} ]]; then
        warn "alien не создал .rpm — используйте способ 1 (distrobox)"
        return 0
    fi
    if sudo dnf install -y "${rpms[@]}"; then
        ok "установлено: $(basename "${rpms[0]}")"
        NOTES+=(".deb через alien: $(basename "${rpms[0]}"). Удалить: 'sudo dnf remove $(rpm -qp --qf '%{NAME}' "${rpms[0]}")'.")
    else
        warn "rpm не установился (часто из-за конфликтов с системными пакетами) — используйте способ 1 (distrobox)"
    fi
    if [[ $work == /tmp/* ]]; then sudo rm -rf -- "$work"; fi
}

install_deb() {
    step "Установка .deb-пакета"
    if [[ ! -t 0 ]]; then
        warn "для выбора файла нужен терминал — пропускаю"
        return 0
    fi
    DEB_FILE=""
    choose_deb || return 0
    echo "  Файл: $DEB_FILE"
    echo
    echo "  Как устанавливать:"
    echo "   1) В контейнере Ubuntu (distrobox) — зависимости ставятся сами, работает почти всегда (рекомендуется)"
    echo "   2) Конвертировать в .rpm (alien) и поставить прямо в Fedora — только для простых программ"
    echo "   0) Отмена"
    local method
    read -r -p "  Способ [1]: " method || true
    case ${method//[[:space:]]/} in
        ""|1) install_deb_distrobox "$DEB_FILE" ;;
        2)    install_deb_alien "$DEB_FILE" ;;
        *)    ok "отменено" ;;
    esac
}

# --- 14–18. Cut Movie (Drone Review) ------------------------------------------
# Веб-инструмент разбора и нарезки видео с дрона DJI (FastAPI + ffmpeg NVENC).
# Ставится без контейнера: git clone + venv, ffmpeg с NVENC и vid.stab — из RPM Fusion.
#   14 — проверить, каких пакетов не хватает      15 — установить
#   16 — проверить обновления на GitHub           17 — установить обновления
#   18 — запустить (ссылки для этого компьютера и для других устройств в сети)
# Запуск — ~/.local/bin/cut-movie: сам подбирает свободный порт (см. CUTMOVIE_RESERVED_PORTS).
CUTMOVIE_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/cut-movie/env"
CUTMOVIE_LAUNCHER="$HOME/.local/bin/cut-movie"

# Версия установленного проекта: «a1b2c3d от 2026-11-30»
cm_version() {
    git -C "$CUTMOVIE_DIR" log -1 --format='%h от %cd' --date=short 2>/dev/null || echo "?"
}

# Python-пакеты из requirements-файла, которых нет в .venv или версия не та (по строке на пакет).
# cm_pip_mismatch [requirements.txt|requirements-models.txt]; «>=» проверяется только на наличие
cm_pip_mismatch() {
    local dir="$CUTMOVIE_DIR" req="$CUTMOVIE_DIR/${1:-requirements.txt}"
    [[ -x $dir/.venv/bin/python && -f $req ]] || return 0
    "$dir/.venv/bin/python" - "$req" <<'PY' 2>/dev/null || true
import re, sys
from importlib.metadata import version, PackageNotFoundError
for line in open(sys.argv[1], encoding="utf-8"):
    line = line.split("#")[0].strip()
    m = re.match(r"([A-Za-z0-9_.-]+)(\[[^\]]*\])?\s*(==\s*([^\s;,]+))?", line)
    if not line or not m:
        continue
    name, want = m.group(1), m.group(4)
    try:
        have = version(name)
    except PackageNotFoundError:
        print(f"{name} (не установлен)")
        continue
    if want and have != want:
        print(f"{name} {have} → {want}")
PY
}

# Порт, на котором Cut Movie уже работает (пусто — не запущен)
cm_running_port() {
    local base p
    base="$(cutmovie_port)"
    for (( p = base; p <= base + 50; p++ )); do
        if curl -fs --max-time 2 "http://127.0.0.1:$p/api/config" 2>/dev/null | grep -q '"codecs"'; then
            echo "$p"; return 0
        fi
    done
    return 0
}

# Строка проверки: cm_item 1|0 "что" ["подсказка"]
cm_item() {
    if [[ $1 == 1 ]]; then
        ok "$2"
    else
        warn "нет: $2${3:+ — $3}"
        CM_MISSING+=("$2")
    fi
}

# То же для необязательного (нейросети): cm_opt 1|0 "что" ["подсказка"]
cm_opt() {
    if [[ $1 == 1 ]]; then
        ok "$2"
    else
        warn "нет: $2${3:+ — $3}"
        CM_OPT_MISSING+=("$2")
    fi
}

# Установлены ли Python-модули (быстро, без импорта): cm_has_modules torch open_clip …
cm_has_modules() {
    [[ -x $CUTMOVIE_DIR/.venv/bin/python ]] || return 1
    "$CUTMOVIE_DIR/.venv/bin/python" -c 'import importlib.util as u, sys
sys.exit(0 if all(u.find_spec(m) for m in sys.argv[1:]) else 1)' "$@" 2>/dev/null
}

# Отвечает ли Ollama и есть ли в ней vision-модель для Cut Movie
cm_ollama_up()  { curl -fs --max-time 3 "${OLLAMA_HOST:-http://127.0.0.1:11434}/api/tags" >/dev/null 2>&1; }
cm_ollama_has() {
    local want="${CUTMOVIE_VLM_MODEL%%:*}"
    curl -fs --max-time 3 "${OLLAMA_HOST:-http://127.0.0.1:11434}/api/tags" 2>/dev/null \
        | grep -oE '"name":"[^"]+"' | grep -qE "\"(${CUTMOVIE_VLM_MODEL}|${want}(:[^\"]*)?)\""
}

# Нейросети для анализа (необязательно): CLIP, YOLO, VLM через Ollama
cutmovie_check_models() {
    local dir="$CUTMOVIE_DIR" have bad m
    CM_OPT_MISSING=()
    echo "  Нейросети для анализа (необязательно — без них работает анализ по порогам):"
    if [[ ! -x $dir/.venv/bin/python ]]; then
        cm_opt 0 "окружение Python" "сначала пункт $(num cutmovie)"
        return 0
    fi
    if [[ -f $dir/requirements-models.txt ]]; then
        bad="$(cm_pip_mismatch requirements-models.txt)"
        if [[ -z $bad ]]; then
            ok "Python-пакеты из requirements-models.txt (torch, open_clip, ultralytics)"
        else
            while IFS= read -r m; do cm_opt 0 "Python-пакет $m"; done <<< "$bad"
        fi
    fi
    if cm_has_modules torch; then
        have=0
        "$dir/.venv/bin/python" -c 'import sys, torch; sys.exit(0 if torch.cuda.is_available() else 1)' \
            >/dev/null 2>&1 && have=1
        cm_opt "$have" "torch видит видеокарту (CUDA)" "без этого CLIP и YOLO считают на CPU"
    fi
    have=0; command -v ollama >/dev/null 2>&1 && have=1
    cm_opt "$have" "Ollama (для VLM-описаний сегментов)"
    if [[ $have == 1 ]]; then
        have=0; cm_ollama_up && have=1
        cm_opt "$have" "Ollama запущена (ollama.service)" "sudo systemctl enable --now ollama"
        if [[ $have == 1 ]]; then
            have=0; cm_ollama_has && have=1
            cm_opt "$have" "vision-модель $CUTMOVIE_VLM_MODEL в Ollama" "ollama pull $CUTMOVIE_VLM_MODEL"
        fi
    fi
}

# 14. Что нужно для Cut Movie и чего не хватает (ничего не устанавливает)
cutmovie_check() {
    local dir="$CUTMOVIE_DIR" have bad m
    CM_MISSING=()
    step "Cut Movie: проверка нужных пакетов"

    echo "  Системные пакеты:"
    have=0; rpm -q rpmfusion-free-release rpmfusion-nonfree-release >/dev/null 2>&1 && have=1
    cm_item "$have" "RPM Fusion" "пункт 1 (или $(num cutmovie) — добавит сам)"

    if rpm -q ffmpeg >/dev/null 2>&1; then
        ok "ffmpeg (RPM Fusion)"
    elif rpm -q ffmpeg-free >/dev/null 2>&1; then
        cm_item 0 "ffmpeg из RPM Fusion" "стоит ffmpeg-free из Fedora: без vid.stab, NVENC может не быть"
    else
        cm_item 0 "ffmpeg"
    fi
    if command -v ffmpeg >/dev/null 2>&1; then
        have=0; ffmpeg -hide_banner -encoders 2>/dev/null | grep -q h264_nvenc && have=1
        cm_item "$have" "ffmpeg: кодировщик NVENC (h264_nvenc)" "без него экспорт идёт на CPU"
        have=0; ffmpeg -hide_banner -filters 2>/dev/null | grep -q vidstab && have=1
        cm_item "$have" "ffmpeg: фильтр vid.stab" "без него не работает стабилизация"
    fi
    have=0; nvidia-smi -L >/dev/null 2>&1 && have=1
    cm_item "$have" "драйвер NVIDIA работает (nvidia-smi)" "пункт 2, затем перезагрузка"

    have=0; command -v "$CUTMOVIE_PYTHON" >/dev/null 2>&1 && have=1
    cm_item "$have" "$CUTMOVIE_PYTHON"
    have=0; command -v git >/dev/null 2>&1 && have=1;  cm_item "$have" "git"
    have=0; command -v curl >/dev/null 2>&1 && have=1; cm_item "$have" "curl"
    have=0; command -v ss >/dev/null 2>&1 && have=1;   cm_item "$have" "ss (пакет iproute)"

    echo "  Проект:"
    have=0; [[ -d $dir/.git ]] && have=1
    cm_item "$have" "исходники Cut Movie в $dir"
    have=0; [[ -x $dir/.venv/bin/python ]] && have=1
    cm_item "$have" "окружение Python ($dir/.venv)"
    if [[ $have == 1 ]]; then
        bad="$(cm_pip_mismatch)"
        if [[ -z $bad ]]; then
            ok "Python-пакеты из requirements.txt"
        else
            while IFS= read -r m; do cm_item 0 "Python-пакет $m"; done <<< "$bad"
        fi
    fi
    have=0; [[ -x $CUTMOVIE_LAUNCHER ]] && have=1
    cm_item "$have" "команда запуска cut-movie"
    have=0; [[ -f $CUTMOVIE_CONF ]] && have=1
    cm_item "$have" "настройки $CUTMOVIE_CONF"

    cutmovie_check_models

    echo
    if (( ${#CM_MISSING[@]} == 0 )); then
        ok "Основное на месте. Запуск — пункт $(num cutmovie_run)"
    else
        warn "Не хватает основного: ${#CM_MISSING[@]}. Установить — пункт $(num cutmovie) или $(num cutmovie_deps)"
    fi
    if (( ${#CM_OPT_MISSING[@]} > 0 )); then
        warn "Не хватает для нейросетей: ${#CM_OPT_MISSING[@]}. Установить всё — пункт $(num cutmovie_deps)"
    else
        ok "Нейросети (CLIP, YOLO, VLM) готовы"
    fi
}

# Запускалка ~/.local/bin/cut-movie — общая для меню, ярлыка и терминала.
# Пересоздаётся при установке (15) и обновлении (17).
write_cutmovie_launcher() {
    mkdir -p "$(dirname "$CUTMOVIE_LAUNCHER")" "$HOME/.local/share/applications"
    sed -e "s#__APP_DIR__#${CUTMOVIE_DIR}#" -e "s#__CONF__#${CUTMOVIE_CONF}#" \
        -e "s#__RESERVED__#${CUTMOVIE_RESERVED_PORTS}#" -e "s#__RUN_ITEM__#$(num cutmovie_run)#" \
        > "$CUTMOVIE_LAUNCHER" <<'EOF'
#!/usr/bin/env bash
# Cut Movie (Drone Review) — запуск. Ctrl+C — остановить.
#   cut-movie               — запустить (или открыть уже запущенный)
#   cut-movie --print-port  — только узнать порт: «running ПОРТ» или «free ПОРТ»
# Настройки: __CONF__
# CUTMOVIE_PORT / CUTMOVIE_LISTEN из окружения важнее настроек.
set -euo pipefail
APP_DIR="__APP_DIR__"
CONF="__CONF__"
env_port="${CUTMOVIE_PORT:-}"
env_listen="${CUTMOVIE_LISTEN:-}"
if [[ -r $CONF ]]; then . "$CONF"; fi
CUTMOVIE_PORT="${env_port:-${CUTMOVIE_PORT:-8000}}"
CUTMOVIE_LISTEN="${env_listen:-${CUTMOVIE_LISTEN:-127.0.0.1}}"
# Пустые значения не передаём — тогда приложение берёт свои значения по умолчанию
for v in MEDIA_ROOTS DATA_DIR EXPORT_DIR HWACCEL; do
    if [[ -n ${!v:-} ]]; then export "${v?}"; else unset "$v"; fi
done
# Порты других программ из fedora-rtx5080-setup.sh (ComfyUI, Grafana, llama-server …):
# не занимаем их, даже если программы сейчас выключены
RESERVED=" __RESERVED__ "
LAST=$((CUTMOVIE_PORT + 50))

is_cutmovie() { curl -fs --max-time 2 "http://127.0.0.1:$1/api/config" 2>/dev/null | grep -q '"codecs"'; }
port_busy()   { [[ -n $(ss -Htln "sport = :$1" 2>/dev/null) ]]; }
# Слушает ли порт не только loopback (т.е. доступен ли из сети)
bound_lan()   { ss -Htln "sport = :$1" 2>/dev/null | awk '{print $4}' | grep -qvE '^(127\.|\[::1\]|::1)'; }

show_links() {   # show_links ПОРТ 1|0
    echo "  На этом компьютере:      http://127.0.0.1:$1"
    if [[ $2 == 1 ]]; then
        local ip
        for ip in $(hostname -I 2>/dev/null); do
            [[ $ip == *.*.*.* ]] && echo "  С других устройств сети: http://$ip:$1"
        done
        if systemctl is-active -q avahi-daemon 2>/dev/null; then
            echo "  или по имени:            http://${HOSTNAME%%.*}.local:$1"
        fi
    else
        echo "  С других устройств сети: закрыто — запустите пунктом __RUN_ITEM__ установщика"
        echo "                           или поставьте CUTMOVIE_LISTEN=0.0.0.0 в $CONF"
    fi
}

running=""
for (( p = CUTMOVIE_PORT; p <= LAST; p++ )); do
    if is_cutmovie "$p"; then running=$p; break; fi
done

free=""
if [[ -z $running ]]; then
    for (( p = CUTMOVIE_PORT; p <= LAST; p++ )); do
        if [[ $RESERVED == *" $p "* ]] || port_busy "$p"; then continue; fi
        free=$p; break
    done
    if [[ -z $free ]]; then
        echo "Нет свободного порта в диапазоне $CUTMOVIE_PORT–$LAST" >&2
        exit 1
    fi
fi

if [[ ${1:-} == --print-port ]]; then
    if [[ -n $running ]]; then echo "running $running"; else echo "free $free"; fi
    exit 0
fi

# Уже запущен — показываем ссылки и открываем браузер
if [[ -n $running ]]; then
    lan=0; bound_lan "$running" && lan=1
    echo "Cut Movie уже запущен (порт $running):"
    show_links "$running" "$lan"
    xdg-open "http://127.0.0.1:$running" >/dev/null 2>&1 || true
    exit 0
fi

port=$free
[[ $port == "$CUTMOVIE_PORT" ]] || echo "Порт $CUTMOVIE_PORT занят — использую $port"
lan=1; [[ $CUTMOVIE_LISTEN == 127.* || $CUTMOVIE_LISTEN == localhost ]] && lan=0
echo "Cut Movie: порт $port   (Ctrl+C — остановить)"
show_links "$port" "$lan"
echo "  Видео: ${MEDIA_ROOTS:-не задано — см. $CONF}"
[[ -z ${EXPORT_DIR:-} ]] || mkdir -p "$EXPORT_DIR"

# Браузер откроется, когда сервер ответит
( for _ in $(seq 1 60); do
      if is_cutmovie "$port"; then xdg-open "http://127.0.0.1:$port" >/dev/null 2>&1 || true; exit 0; fi
      sleep 1
  done ) &

cd "$APP_DIR"
export PORT="$port"   # приложение показывает по нему ссылку для сети в шапке интерфейса
exec "$APP_DIR/.venv/bin/uvicorn" app.main:app --host "$CUTMOVIE_LISTEN" --port "$port"
EOF
    chmod +x "$CUTMOVIE_LAUNCHER"

    # Иконка из проекта (packaging/cut-movie.png), если она там есть
    local icon=video-x-generic
    if [[ -f $CUTMOVIE_DIR/packaging/cut-movie.png ]]; then
        mkdir -p "$HOME/.local/share/icons/hicolor/256x256/apps"
        cp -f "$CUTMOVIE_DIR/packaging/cut-movie.png" "$HOME/.local/share/icons/hicolor/256x256/apps/cut-movie.png"
        icon=cut-movie
    fi
    cat > "$HOME/.local/share/applications/cut-movie.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Cut Movie
Comment=Разбор и нарезка видео с дрона DJI
Exec=$CUTMOVIE_LAUNCHER
Icon=$icon
Terminal=true
Categories=AudioVideo;Video;
EOF
    update-desktop-database -q "$HOME/.local/share/applications" 2>/dev/null || true
}

# 15. Установка
install_cutmovie() {
    local dir="$CUTMOVIE_DIR" py
    step "Cut Movie → $dir"

    cm_install_system_pkgs
    py="$CUTMOVIE_PYTHON"; command -v "$py" >/dev/null || py=python3

    mkdir -p "$(dirname "$dir")"
    clone_or_update "$CUTMOVIE_REPO" "$dir"
    [[ -x $dir/.venv/bin/python ]] || "$py" -m venv "$dir/.venv"
    "$dir/.venv/bin/python" -m pip install -q --upgrade pip
    "$dir/.venv/bin/python" -m pip install -r "$dir/requirements.txt"
    cm_after_install_checks
    cm_write_config
    write_cutmovie_launcher
    ok "Cut Movie установлен ($(cm_version)). Запуск: пункт $(num cutmovie_run) меню, ярлык «Cut Movie» или команда 'cut-movie'"
    echo "  Нейросети для анализа (CLIP, YOLO, VLM) — пункт $(num cutmovie_deps)"
    NOTES+=("Cut Movie: папки с видео и порт — в $CUTMOVIE_CONF. Запуск — пункт $(num cutmovie_run) или 'cut-movie'.")
}

# Системные пакеты Cut Movie: ставятся только недостающие
cm_install_system_pkgs() {
    local p pkgs=()
    # ffmpeg — из RPM Fusion: в ffmpeg-free нет vid.stab
    if ! rpm -q ffmpeg >/dev/null 2>&1; then
        if rpm -q ffmpeg-free >/dev/null 2>&1; then
            dnf_try swap -y ffmpeg-free ffmpeg --allowerasing
        else
            pkgs+=(ffmpeg)
        fi
    fi
    for p in "$CUTMOVIE_PYTHON" git curl iproute; do
        rpm -q "$p" >/dev/null 2>&1 || pkgs+=("$p")
    done
    if (( ${#pkgs[@]} > 0 )); then
        echo "  Устанавливаю: ${pkgs[*]}"
        if ! sudo dnf install -y "${pkgs[@]}"; then
            warn "$CUTMOVIE_PYTHON недоступен — беру системный python3"
            pkgs=("${pkgs[@]/$CUTMOVIE_PYTHON/python3}")
            dnf_try install -y "${pkgs[@]}"
        fi
    else
        ok "системные пакеты уже есть"
    fi
}

cm_after_install_checks() {
    if ffmpeg -hide_banner -encoders 2>/dev/null | grep -q h264_nvenc; then
        ok "ffmpeg: NVENC есть"
    else
        warn "ffmpeg без NVENC — экспорт пойдёт на CPU (медленнее)"
    fi
    ffmpeg -hide_banner -filters 2>/dev/null | grep -q vidstab \
        || warn "ffmpeg без vid.stab — стабилизация при экспорте работать не будет"
}

# Настройки запуска: создаём один раз, дальше файл — ваш (повторная установка его не трогает)
cm_write_config() {
    local dir="$CUTMOVIE_DIR" videos roots="" r ans
    if [[ ! -f $CUTMOVIE_CONF ]]; then
        videos="$(xdg-user-dir VIDEOS 2>/dev/null || true)"
        [[ -n $videos && $videos != "$HOME" ]] || videos="$HOME/Videos"
        mkdir -p "$videos"
        for r in /mnt/nas/drone /mnt/mac/drone "$videos"; do
            [[ -d $r ]] && roots+="${roots:+:}$r"
        done
        if [[ -t 0 ]]; then
            echo "  Папки с видео DJI через «:» (NAS, общая папка Mac, локальный диск)."
            read -r -p "  [${roots}]: " ans || true
            ans="${ans#"${ans%%[![:space:]]*}"}"; ans="${ans%"${ans##*[![:space:]]}"}"
            [[ -z $ans ]] || roots="$ans"
        fi
        mkdir -p "$(dirname "$CUTMOVIE_CONF")"
        cat > "$CUTMOVIE_CONF" <<EOF
# Cut Movie — настройки запуска. После правки перезапустите Cut Movie.
# Папки с исходниками DJI (*.MP4 / *.LRF / *.SRT) через «:» — для первого запуска.
# Потом папки удобнее менять в интерфейсе (кнопка «Папки»): выбор там запоминается и важнее этой строки.
MEDIA_ROOTS="${roots}"
# Кэш анализа и превью (лучше на локальном SSD)
DATA_DIR="${dir}/data"
# Куда складывать нарезку для стоков
EXPORT_DIR="${videos}/cut_movie_export"
# auto | cuda | none — декодирование MP4 на видеокарте (NVDEC)
HWACCEL=auto
# Желаемый порт. Если он занят — берётся следующий свободный
# (порты других программ из установщика пропускаются)
CUTMOVIE_PORT=${CUTMOVIE_PORT}
# Для ярлыка и команды cut-movie: 127.0.0.1 — только этот компьютер,
# 0.0.0.0 — ещё и другие устройства в сети. Пункт запуска в меню всегда открывает доступ из сети.
CUTMOVIE_LISTEN=127.0.0.1
EOF
        ok "настройки: $CUTMOVIE_CONF"
    else
        ok "настройки уже есть: $CUTMOVIE_CONF (не трогаю)"
    fi
}

# 16. Все нужные пакеты: системные, Python (основные и нейросети), Ollama + vision-модель
cutmovie_deps() {
    local dir="$CUTMOVIE_DIR" py bad
    step "Cut Movie: установка всех нужных пакетов"
    if [[ ! -d $dir/.git ]]; then
        warn "Cut Movie не установлен — сначала пункт $(num cutmovie)"
        return 0
    fi
    cm_install_system_pkgs
    py="$CUTMOVIE_PYTHON"; command -v "$py" >/dev/null || py=python3
    [[ -x $dir/.venv/bin/python ]] || "$py" -m venv "$dir/.venv"
    "$dir/.venv/bin/python" -m pip install -q --upgrade pip

    bad="$(cm_pip_mismatch)"
    if [[ -n $bad ]]; then
        echo "  Python-пакеты из requirements.txt:"; sed 's/^/    /' <<< "$bad"
        "$dir/.venv/bin/python" -m pip install -r "$dir/requirements.txt"
    else
        ok "Python-пакеты из requirements.txt уже есть"
    fi

    if [[ -f $dir/requirements-models.txt ]]; then
        bad="$(cm_pip_mismatch requirements-models.txt)"
        if [[ -n $bad ]]; then
            echo "  Нейросети (CLIP, YOLO): torch с CUDA, open_clip, ultralytics — около 5 ГБ"
            sed 's/^/    /' <<< "$bad"
            "$dir/.venv/bin/python" -m pip install -r "$dir/requirements-models.txt"
        else
            ok "Python-пакеты нейросетей уже есть"
        fi
    else
        warn "в этой версии Cut Movie нет requirements-models.txt — обновите проект (пункт $(num cutmovie_update))"
    fi
    if "$dir/.venv/bin/python" -c 'import sys, torch; sys.exit(0 if torch.cuda.is_available() else 1)' >/dev/null 2>&1; then
        ok "torch видит видеокарту: $("$dir/.venv/bin/python" -c 'import torch; print(torch.cuda.get_device_name(0))' 2>/dev/null)"
    elif cm_has_modules torch; then
        warn "torch не видит видеокарту — CLIP и YOLO будут считать на CPU (драйвер загружен? nvidia-smi)"
    fi

    # VLM: Ollama + vision-модель (веса CLIP/YOLO скачаются при первом анализе в data/models)
    install_ollama
    if ! cm_ollama_up; then
        sudo systemctl enable --now ollama.service 2>/dev/null || true
        local i
        for i in 1 2 3 4 5 6 7 8 9 10; do cm_ollama_up && break; sleep 1; done
    fi
    if ! cm_ollama_up; then
        warn "Ollama не отвечает — vision-модель не скачана (проверьте: systemctl status ollama)"
    elif cm_ollama_has; then
        ok "vision-модель $CUTMOVIE_VLM_MODEL уже есть"
    else
        echo "  Скачиваю vision-модель $CUTMOVIE_VLM_MODEL (~6 ГБ) ..."
        ollama pull "$CUTMOVIE_VLM_MODEL" || warn "не удалось скачать $CUTMOVIE_VLM_MODEL"
    fi
    [[ -x $CUTMOVIE_LAUNCHER ]] || write_cutmovie_launcher
    NOTES+=("Cut Movie: нейросети включаются галочками в правой колонке, панель «Анализ моделями».")
    cutmovie_check
}

# Скачивает свежую информацию с GitHub (сам код не меняет)
cm_fetch() {
    if ! git -C "$CUTMOVIE_DIR" fetch --quiet origin; then
        warn "не удалось связаться с GitHub ($CUTMOVIE_REPO) — проверьте интернет"
        return 1
    fi
    if ! git -C "$CUTMOVIE_DIR" rev-parse -q --verify '@{u}' >/dev/null 2>&1; then
        warn "у ветки нет связанной ветки на GitHub — переустановите пунктом $(num cutmovie)"
        return 1
    fi
}

# Изменённые вручную файлы проекта (data/, .venv/ и т.п. в .gitignore — не считаются)
cm_dirty() { git -C "$CUTMOVIE_DIR" status --porcelain --untracked-files=no 2>/dev/null; }

# 16. Есть ли на GitHub что-то новее установленного
cutmovie_updates() {
    local dir="$CUTMOVIE_DIR" behind ahead dirty
    step "Cut Movie: проверка обновлений на GitHub"
    if [[ ! -d $dir/.git ]]; then
        warn "Cut Movie не установлен — пункт $(num cutmovie)"
        return 0
    fi
    cm_fetch || return 0
    echo "  Установлено: $(git -C "$dir" log -1 --format='%h  %cd  %s' --date=format:'%Y-%m-%d %H:%M')"
    behind="$(git -C "$dir" rev-list --count 'HEAD..@{u}' 2>/dev/null || echo 0)"
    ahead="$(git -C "$dir" rev-list --count '@{u}..HEAD' 2>/dev/null || echo 0)"
    if (( behind == 0 )); then
        ok "обновлений нет — установлена последняя версия"
    else
        warn "на GitHub новых изменений: $behind"
        git -C "$dir" log --format='    %h  %cd  %s' --date=short 'HEAD..@{u}' | head -n 20
        (( behind <= 20 )) || echo "    … и ещё $((behind - 20))"
        if git -C "$dir" diff --name-only HEAD '@{u}' | grep -qx 'requirements.txt'; then
            echo "  Изменились Python-зависимости — пункт $(num cutmovie_update) их доустановит."
        fi
        echo "  Установить — пункт $(num cutmovie_update)"
    fi
    dirty="$(cm_dirty)"
    if [[ -n $dirty ]]; then
        warn "файлы проекта изменены вручную — пункт $(num cutmovie_update) не обновит, пока они есть:"
        sed 's/^/    /' <<< "$dirty"
    fi
    (( ahead == 0 )) || warn "локальных коммитов, которых нет на GitHub: $ahead"
}

# 17. Установка обновлений с GitHub
cutmovie_update() {
    local dir="$CUTMOVIE_DIR" old behind dirty bad port
    step "Cut Movie: установка обновлений"
    if [[ ! -d $dir/.git ]]; then
        warn "Cut Movie не установлен — пункт $(num cutmovie)"
        return 0
    fi
    cm_fetch || return 0
    dirty="$(cm_dirty)"
    if [[ -n $dirty ]]; then
        warn "файлы проекта изменены вручную — обновление остановлено, чтобы их не потерять:"
        sed 's/^/    /' <<< "$dirty"
        echo "  Отменить изменения: git -C '$dir' checkout -- .   и снова пункт $(num cutmovie_update)"
        return 0
    fi
    old="$(git -C "$dir" rev-parse --short HEAD)"
    behind="$(git -C "$dir" rev-list --count 'HEAD..@{u}' 2>/dev/null || echo 0)"
    if (( behind == 0 )); then
        ok "обновлений нет ($(cm_version))"
    elif git -C "$dir" merge --ff-only --quiet '@{u}'; then
        ok "обновлено: $old → $(cm_version)"
        git -C "$dir" log --format='    %h  %cd  %s' --date=short "$old..HEAD" | head -n 20
    else
        warn "не удалось обновить: версия на компьютере разошлась с GitHub."
        echo "  Посмотреть: git -C '$dir' status"
        return 0
    fi

    bad="$(cm_pip_mismatch)"
    if [[ -n $bad ]]; then
        echo "  Обновляю Python-пакеты:"; sed 's/^/    /' <<< "$bad"
        "$dir/.venv/bin/python" -m pip install -r "$dir/requirements.txt"
    else
        ok "Python-пакеты актуальны"
    fi
    if cm_has_modules torch && [[ -f $dir/requirements-models.txt ]]; then
        bad="$(cm_pip_mismatch requirements-models.txt)"
        if [[ -n $bad ]]; then
            echo "  Обновляю пакеты нейросетей:"; sed 's/^/    /' <<< "$bad"
            "$dir/.venv/bin/python" -m pip install -r "$dir/requirements-models.txt"
        fi
    elif [[ -f $dir/requirements-models.txt ]]; then
        echo "  Нейросети для анализа (CLIP, YOLO, VLM) не установлены — пункт $(num cutmovie_deps)"
    fi
    write_cutmovie_launcher

    port="$(cm_running_port)"
    if [[ -n $port ]] && (( behind > 0 )); then
        warn "Cut Movie сейчас запущен (порт $port) со старой версией — остановите его (Ctrl+C) и запустите снова, пункт $(num cutmovie_run)"
    fi
}

# Порт Cut Movie в firewalld — открываем только на время работы (без --permanent)
CM_FW_PORT=""
open_cutmovie_port() {
    CM_FW_PORT=""
    systemctl is-active -q firewalld 2>/dev/null || return 0
    if sudo firewall-cmd --query-port="$1/tcp" >/dev/null 2>&1; then return 0; fi
    if sudo firewall-cmd --add-port="$1/tcp" >/dev/null; then
        CM_FW_PORT=$1
        ok "порт $1/tcp открыт в firewalld до остановки Cut Movie"
    else
        warn "не удалось открыть порт $1/tcp в firewalld — с других устройств может не открыться"
    fi
}

close_cutmovie_port() {
    [[ -n $CM_FW_PORT ]] || return 0
    sudo firewall-cmd --remove-port="$CM_FW_PORT/tcp" >/dev/null 2>&1 || true
    CM_FW_PORT=""
}

# Свободный порт для запуска (или «уже запущен») → CM_STATE, CM_PORT
cm_pick_port() {
    local info
    CM_STATE=""; CM_PORT=""
    if [[ ! -x $CUTMOVIE_LAUNCHER || ! -x $CUTMOVIE_DIR/.venv/bin/uvicorn ]]; then
        warn "Cut Movie ещё не установлен — выберите пункт $(num cutmovie)"
        return 1
    fi
    info="$("$CUTMOVIE_LAUNCHER" --print-port)" || return 1
    read -r CM_STATE CM_PORT <<< "$info"
    [[ -n $CM_PORT ]]
}

# 18. Запуск с доступом из локальной сети; Ctrl+C останавливает и возвращает в меню
start_cutmovie() {
    cm_pick_port || return 0
    if [[ $CM_STATE == running ]]; then
        step "Cut Movie уже работает"
        "$CUTMOVIE_LAUNCHER" || true   # покажет ссылки и откроет браузер
        return 0
    fi
    step "Запуск Cut Movie (Ctrl+C — остановить и вернуться в меню)"
    open_cutmovie_port "$CM_PORT"
    # Свой обработчик (а не игнор), чтобы Ctrl+C остановил Cut Movie, но не этот скрипт
    trap ':' INT
    CUTMOVIE_LISTEN=0.0.0.0 CUTMOVIE_PORT="$CM_PORT" "$CUTMOVIE_LAUNCHER" || true
    trap - INT
    close_cutmovie_port
    echo
    ok "Cut Movie остановлен"
}

# Фоновый запуск — когда вместе с Cut Movie выбран запуск ComfyUI или Strata (5/6/20 + 18)
CUTMOVIE_BG_PID=""
start_cutmovie_bg() {
    local log="$HOME/.cache/cut-movie.log"
    cm_pick_port || return 0
    if [[ $CM_STATE == running ]]; then
        step "Cut Movie уже работает"
        "$CUTMOVIE_LAUNCHER" || true
        return 0
    fi
    mkdir -p "$(dirname "$log")"
    step "Cut Movie запускается в фоне (лог: $log)"
    open_cutmovie_port "$CM_PORT"
    CUTMOVIE_LISTEN=0.0.0.0 CUTMOVIE_PORT="$CM_PORT" "$CUTMOVIE_LAUNCHER" >"$log" 2>&1 &
    CUTMOVIE_BG_PID=$!
    sleep 2
    if kill -0 "$CUTMOVIE_BG_PID" 2>/dev/null; then
        grep -vE '^(INFO|WARNING|ERROR|DEBUG):' "$log" | sed 's/^/  /' || true
        ok "Cut Movie работает в фоне; остановится вместе с основным сервером"
    else
        warn "Cut Movie не запустился:"; tail -n 5 "$log" >&2 || true
        CUTMOVIE_BG_PID=""
        close_cutmovie_port
    fi
}

stop_cutmovie_bg() {
    [[ -n $CUTMOVIE_BG_PID ]] || return 0
    kill "$CUTMOVIE_BG_PID" 2>/dev/null || true
    wait "$CUTMOVIE_BG_PID" 2>/dev/null || true
    CUTMOVIE_BG_PID=""
    close_cutmovie_port
    ok "Cut Movie остановлен"
}

# --- Strata и PolyStrata: большие модели на одной видеокарте -----------------------
#   Strata      github.com/architectds/Strata         Qwen3.8-Flash-Next 125B (модель 70–120 ГБ)
#   PolyStrata  github.com/simplexai-labs/PolyStrata  14 моделей: Qwen3.8-Flash-Next на движке Strata,
#               GLM 5.3 Flash, DeepSeek V4 Flash, Qwen3.6, Gemma 4, LFM2.5, Flint и др. (11–181 ГБ)
# Установщик проекта (setup.sh → setup.py) сам ставит Python-окружение, движок и модель; модели лежат
# в Strata-data / PolyStrata-data рядом с папкой проекта. Их порт по умолчанию 8080 занят llama-server,
# поэтому Strata запускается с STRATA_PORT (8090+), PolyStrata — с POLYSTRATA_PORT (8120+).
# Обе забирают почти всю видеопамять: одновременно их (и ComfyUI) лучше не запускать.

LLM_APPS=(strata basalt polystrata)
llm_title() { case $1 in strata) echo Strata ;; basalt) echo Basalt ;; polystrata) echo PolyStrata ;; esac; }

# Выбрать проект: llm_use strata|basalt|polystrata → переменные L_*
llm_use() {
    L_APP=$1
    case $1 in
        strata)
            L_NAME=Strata; L_DIR=$STRATA_DIR; L_REPO=$STRATA_REPO; L_PORT=$STRATA_PORT
            L_MIN_GB=$STRATA_MIN_FREE_GB; L_BUILD=$STRATA_BUILD; L_KEY=$STRATA_API_KEY
            L_DATA=Strata-data; L_SIZE="~70 ГБ"; L_OTHER=polystrata; L_REF="" ;;
        polystrata)
            L_NAME=PolyStrata; L_DIR=$POLYSTRATA_DIR; L_REPO=$POLYSTRATA_REPO; L_PORT=$POLYSTRATA_PORT
            L_MIN_GB=$POLYSTRATA_MIN_FREE_GB; L_BUILD=$POLYSTRATA_BUILD; L_KEY=$POLYSTRATA_API_KEY
            L_DATA=PolyStrata-data; L_SIZE="11–181 ГБ, смотря какая модель"; L_OTHER=strata; L_REF=$POLYSTRATA_REF ;;
        basalt)   # ставится и запускается своими функциями; общие — порт, адреса, firewalld
            L_NAME=Basalt; L_DIR=$BASALT_DIR; L_REPO=$BASALT_REPO; L_PORT=$BASALT_PORT
            L_MIN_GB=0; L_BUILD=0; L_KEY=""; L_DATA=""; L_SIZE=""; L_OTHER=""; L_REF=$BASALT_REF ;;
    esac
    # Настройки моделей: в папке terminal/ (PolyStrata, новые версии Strata) или в корне (старые)
    if [[ -f $L_DIR/terminal/setup.py ]]; then L_CFG=$L_DIR/terminal; else L_CFG=$L_DIR; fi
}

# Версия проекта: тег релиза, на котором стоит клон, иначе короткий хеш коммита
llm_version() {
    git -C "$L_DIR" describe --tags --exact-match 2>/dev/null \
        || git -C "$L_DIR" rev-parse --short HEAD 2>/dev/null || echo "?"
}
llm_slug() { sed -E 's#^https?://github\.com/##; s#\.git$##' <<< "$L_REPO"; }

# Какую версию ставить: тег последнего релиза (L_REF=latest), заданный тег или main
llm_resolve_ref() {
    local ref=$L_REF
    if [[ $ref == latest ]]; then
        ref="$(curl -fsSL --max-time 15 "https://api.github.com/repos/$(llm_slug)/releases/latest" 2>/dev/null \
            | python3 -c 'import json, sys; print(json.load(sys.stdin).get("tag_name", ""))' 2>/dev/null || true)"
        if [[ -z $ref ]]; then
            ref="$(git -C "$L_DIR" describe --tags --exact-match 2>/dev/null || echo main)"
            warn "не удалось узнать последний релиз $L_NAME (нет сети?) — беру $ref" >&2
        fi
    fi
    echo "$ref"
}

# Клон на нужной версии: llm_checkout <тег|main>. Свои правки в файлах проекта не затираются.
llm_checkout() {
    local dir=$L_DIR ref=$1 old new dirty
    if [[ -d $dir && ! -d $dir/.git ]]; then
        warn "в $dir не git-клон — переношу в $dir.broken-$(date +%Y%m%d-%H%M%S)"
        mv "$dir" "$dir.broken-$(date +%Y%m%d-%H%M%S)"
    fi
    if [[ ! -d $dir/.git ]]; then
        if [[ $ref == main ]]; then
            git clone --depth 1 --progress "$L_REPO" "$dir"
        else
            git -c advice.detachedHead=false clone --depth 1 --branch "$ref" --progress "$L_REPO" "$dir"
        fi
        ok "$L_NAME $(llm_version)"
        return 0
    fi
    old="$(llm_version)"
    # права на файлы (chmod +x setup.sh) правкой не считаем
    dirty="$(git -C "$dir" -c core.fileMode=false status --porcelain --untracked-files=no)"
    if [[ -n $dirty ]]; then
        warn "файлы $L_NAME изменены вручную — версию не меняю (стоит $old):"
        sed 's/^/    /' <<< "$dirty" | head -n 10
        return 0
    fi
    if [[ $ref == main ]]; then
        git -C "$dir" fetch -q --depth 1 origin main && git -C "$dir" checkout -q -B main FETCH_HEAD \
            || { warn "не удалось обновить $L_NAME до main — оставляю $old"; return 0; }
    elif [[ $old != "$ref" ]]; then
        git -C "$dir" fetch -q --depth 1 origin tag "$ref" \
            && git -C "$dir" -c advice.detachedHead=false checkout -q "$ref" \
            || { warn "не удалось перейти на $ref — оставляю $old"; return 0; }
    fi
    new="$(llm_version)"
    if [[ $new == "$old" ]]; then ok "$L_NAME $new — уже эта версия"; else ok "$L_NAME: $old → $new"; fi
}

# Переменные окружения для setup.sh проекта → LLM_ENV
llm_env() {
    local tag
    LLM_ENV=()
    [[ $L_APP == polystrata ]] || return 0
    # Клон на релизе: готовый движок — из ЭТОГО релиза (по умолчанию установщик ищет в последнем)
    tag="$(git -C "$L_DIR" describe --tags --exact-match 2>/dev/null || true)"
    [[ -z $tag ]] || LLM_ENV+=("STRATA_POLY_PREBUILT_URL=https://github.com/$(llm_slug)/releases/download/$tag/")
    # Версию выбирает этот скрипт: --update не делает git pull (на теге он и не может)
    LLM_ENV+=("STRATA_UPDATE_PULLED=1")
}

# Установленные модели (setup.py пишет strata-<модель>.json)
llm_models() {
    local f
    for f in "$L_CFG"/strata-*.json; do
        if [[ -f $f && $f != *.shared-settings.json ]]; then
            basename "$f" .json | sed 's/^strata-//'
        fi
    done
    return 0   # пустой список — не ошибка (иначе set -e + pipefail прерывают установку)
}
strata_models() { llm_use strata; llm_models; }

llm_installed() {   # llm_installed strata|basalt|polystrata
    llm_use "$1"
    if [[ $1 == basalt ]]; then basalt_installed; return; fi
    [[ -f $L_DIR/setup.sh && -n $(llm_models) ]]
}

# Папка данных проекта: data_dir из его settings.json (~/.config/strata | polystrata), иначе <рядом>/<Имя>-data
llm_data_dir() {
    local f="${XDG_CONFIG_HOME:-$HOME/.config}/$L_APP/settings.json" d=""
    if [[ -r $f ]]; then
        d="$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1])).get("data_dir") or "")' "$f" 2>/dev/null || true)"
    fi
    echo "${d:-$(dirname "$L_DIR")/$L_DATA}"
}

# Размер файла в байтах (GNU stat; запасной вариант — BSD)
file_bytes() { stat -c %s "$1" 2>/dev/null || stat -f %z "$1"; }

# Общие файлы модели у Strata и PolyStrata. Обе качают Qwen3.8-Flash-Next с одной закреплённой ревизии
# ISTA-DASLab и кладут их одинаково — <данные>/models/<размер>/*.gguf. Недостающие у одного проекта файлы
# копируются от другого через reflink (btrfs: два независимых файла с общими данными на диске, место
# не тратится), а если reflink недоступен — жёсткой ссылкой. Только эти GGUF: packs/ и mtp/ собирает
# движок своей версии, а Coder у проектов закреплён на разных ревизиях — их не трогаем.
LLM_SHARE_PATTERN='Qwen3.8-Flash-Next-GSQ-RCO-*.gguf'
llm_share_models() {
    local sa sb src dst f rel how n=0 bytes=0 pair
    local save_app=${L_APP:-}
    llm_use strata;     sa="$(llm_data_dir)/models"
    llm_use polystrata; sb="$(llm_data_dir)/models"
    [[ -z $save_app ]] || llm_use "$save_app"
    for pair in "$sa|$sb" "$sb|$sa"; do
        src=${pair%%|*}; dst=${pair#*|}
        [[ -d $src ]] || continue
        while IFS= read -r -d '' f; do
            rel=${f#"$src"/}
            [[ $rel != *Coder* && ! -e $dst/$rel ]] || continue
            mkdir -p "$(dirname "$dst/$rel")"
            rm -f "$dst/$rel.sharing"
            if cp --reflink=always "$f" "$dst/$rel.sharing" 2>/dev/null; then
                how="reflink"
            elif ln "$f" "$dst/$rel.sharing" 2>/dev/null; then
                how="жёсткая ссылка"
            else
                rm -f "$dst/$rel.sharing"
                continue
            fi
            mv -f "$dst/$rel.sharing" "$dst/$rel"
            n=$((n + 1)); bytes=$((bytes + $(file_bytes "$f")))
            echo "  общий файл ($how): $rel → $(dirname "$dst")"
        done < <(find "$src" -mindepth 2 -maxdepth 2 -type f -name "$LLM_SHARE_PATTERN" -print0 2>/dev/null)
    done
    if (( n > 0 )); then
        ok "модели Strata и PolyStrata: общих файлов — $n, повторно не скачивается и не занимает места $(awk -v b="$bytes" 'BEGIN { printf "%.1f", b / 1073741824 }') ГБ"
    fi
    return 0
}

# Порт, на котором проект уже работает (пусто — не запущен)
llm_running_port() {
    local p
    for (( p = L_PORT; p <= L_PORT + 20; p++ )); do
        if curl -fs --max-time 2 "http://127.0.0.1:$p/health" 2>/dev/null | grep -q '"max_context"'; then
            echo "$p"; return 0
        fi
    done
    return 0
}

# Вторая большая модель рядом не поместится в видеопамять: llm_check_busy <проект, который запускаем>.
# Код 1 — пользователь передумал.
llm_check_busy() {
    local app port
    for app in "${LLM_APPS[@]}"; do
        [[ $app != "$1" ]] || continue
        llm_use "$app"; port="$(llm_running_port)"; llm_use "$1"
        [[ -n $port ]] || continue
        warn "уже работает $(llm_title "$app") (порт $port) — вдвоём им не хватит видеопамяти; сначала остановите её (Ctrl+C в её окне)"
        ask_yes "Всё равно запустить $L_NAME?" 0 || return 1
    done
    return 0
}

# Первый свободный порт (порты других программ установщика пропускаются)
llm_free_port() {
    local p reserved=" $CUTMOVIE_RESERVED_PORTS "
    for (( p = L_PORT; p <= L_PORT + 20; p++ )); do
        [[ $reserved == *" $p "* && $p != "$L_PORT" ]] && continue
        [[ -n $(ss -Htln "sport = :$p" 2>/dev/null) ]] && continue
        echo "$p"; return 0
    done
    return 1
}

# Слушает ли порт не только этот компьютер (т.е. доступен ли из сети)
bound_lan_port() { ss -Htln "sport = :$1" 2>/dev/null | awk '{print $4}' | grep -qvE '^(127\.|\[::1\]|::1)'; }

# Ссылки: внутренняя (этот компьютер) и внешняя (другие устройства в локальной сети)
llm_links() {   # llm_links ПОРТ 1|0(доступ из сети)
    local ip any=0
    echo "  Внутренний адрес (этот компьютер):  http://127.0.0.1:$1"
    if [[ $2 == 1 ]]; then
        for ip in $(lan_ips); do
            echo "  Внешний адрес (локальная сеть):     http://$ip:$1"
            any=1
        done
        (( any == 1 )) || echo "  Внешний адрес: IP в локальной сети не найден (нет сети?)"
        if systemctl is-active -q avahi-daemon 2>/dev/null; then
            echo "  или по имени:                       http://${HOSTNAME%%.*}.local:$1"
        fi
        echo "  API для приложений: http://<адрес>:$1/v1  (OpenAI), /v1/messages (Anthropic)"
    else
        echo "  Внешний адрес: закрыт — $L_NAME слушает только этот компьютер; остановите и запустите пунктом $(num "${L_APP}_run")"
    fi
}

# Порт в firewalld — только на время работы (без --permanent)
LLM_FW_PORT=""
open_llm_port() {
    LLM_FW_PORT=""
    systemctl is-active -q firewalld 2>/dev/null || return 0
    if sudo firewall-cmd --query-port="$1/tcp" >/dev/null 2>&1; then return 0; fi
    if sudo firewall-cmd --add-port="$1/tcp" >/dev/null; then
        LLM_FW_PORT=$1
        ok "порт $1/tcp открыт в firewalld до остановки $L_NAME"
    else
        warn "не удалось открыть порт $1/tcp в firewalld — с других устройств может не открыться"
    fi
}

close_llm_port() {
    [[ -n $LLM_FW_PORT ]] || return 0
    sudo firewall-cmd --remove-port="$LLM_FW_PORT/tcp" >/dev/null 2>&1 || true
    LLM_FW_PORT=""
}

# Установка: install_llm strata|polystrata
install_llm() {
    llm_use "$1"
    local dir="$L_DIR" free_gb args=() models p pkgs=()
    step "$L_NAME → $dir"

    if ! nvidia-smi -L >/dev/null 2>&1; then
        warn "драйвер NVIDIA не работает (nvidia-smi) — $L_NAME нужен драйвер 580+: пункт $(num nvidia) и перезагрузка"
    fi
    for p in git curl python3 python3-pip iproute; do
        rpm -q "$p" >/dev/null 2>&1 || pkgs+=("$p")
    done
    if (( ${#pkgs[@]} > 0 )); then
        echo "  Устанавливаю: ${pkgs[*]}"
        sudo dnf install -y "${pkgs[@]}"
    fi

    # Уже скачанное вторым проектом (Strata ↔ PolyStrata) — общими файлами, без повторной загрузки
    llm_share_models

    # Модели — в $L_DATA рядом с папкой проекта (место проверяем перед первой установкой)
    mkdir -p "$(dirname "$dir")"
    models="$(llm_models | paste -sd ' ' -)"
    free_gb="$(df -Pk "$(dirname "$dir")" | awk 'NR==2 {print int($4 / 1048576)}')"
    if [[ -n $models ]]; then
        :
    elif [[ -n $free_gb ]] && (( free_gb < L_MIN_GB )); then
        warn "на диске с $(dirname "$dir") свободно ${free_gb} ГБ, а модели $L_NAME занимают $L_SIZE"
        ask_yes "Всё равно продолжить?" 0 || return 0
    else
        ok "место на диске: ${free_gb:-?} ГБ свободно"
    fi

    if [[ -n $L_REF ]]; then
        local ref
        ref="$(llm_resolve_ref)"
        echo "  Версия: $ref$([[ $L_REF == latest ]] && echo " (последний релиз)")"
        if [[ $ref == main ]]; then
            warn "ветка main новее релиза: готового движка для неё нет — установщик соберёт его из исходников (CUDA Toolkit, компилятор, 20–40 минут)"
        fi
        llm_checkout "$ref"
    else
        clone_or_update "$L_REPO" "$dir"
    fi
    chmod +x "$dir/setup.sh" "$dir/update.sh" 2>/dev/null || true
    llm_use "$1"   # после клонирования могла появиться папка terminal/
    llm_env

    # Общие параметры установщика: свой порт (8080 у llama-server), без запуска модели
    args=(--port "$L_PORT" --no-start)
    [[ $L_BUILD == 1 ]] && args+=(--build)
    [[ -t 0 ]] || args+=(--yes)
    # Для новой модели: сразу нужная модель и BasinKV (PolyStrata)
    local setup_args=("${args[@]}")
    if [[ $L_APP == polystrata ]]; then
        [[ -z $POLYSTRATA_FAMILY ]] || setup_args+=(--family "$POLYSTRATA_FAMILY")
        local basin=$POLYSTRATA_BASINKV
        if [[ -z $basin ]]; then
            basin=0
            if [[ -t 0 ]]; then
                echo
                echo "  BasinKV (с релиза 0.2.20-poly.10): длинный контекст — до 256K — почти без роста видеопамяти;"
                echo "  история разговора уходит в RAM. Для Qwen4, Qwen3.6, Ornith, Tiel, Clover, Groot и Inkling,"
                echo "  другим моделям не мешает. Немного медленнее на коротких разговорах."
                ask_yes "Включить BasinKV?" 0 && basin=1
            fi
        fi
        [[ $basin != 1 ]] || setup_args+=(--basinkv)
    fi

    if [[ -z $models ]]; then
        echo
        echo "  Установщик $L_NAME задаст несколько вопросов: модель и размер, контекст, картинки."
        echo "  Enter — рекомендуемый ответ (он сам предложит модель под объём RAM и видеокарту)."
        echo "  Затем скачается модель ($L_SIZE). Если загрузка прервётся — запустите пункт $(num "$L_APP") снова."
        (cd "$dir" && env ${LLM_ENV[@]+"${LLM_ENV[@]}"} ./setup.sh --setup "${setup_args[@]}")
    else
        ok "уже установлено: $models"
        echo "  Обновляю $L_NAME (движок, Python-пакеты; модели не трогаются) ..."
        if [[ -x $dir/update.sh ]]; then
            (cd "$dir" && ./update.sh) || warn "обновление $L_NAME не удалось — причина выше"
        else
            (cd "$dir" && env ${LLM_ENV[@]+"${LLM_ENV[@]}"} ./setup.sh --update) \
                || warn "обновление $L_NAME не удалось — причина выше"
        fi
        if ask_yes "Установить ещё одну модель или изменить настройки?" 0; then
            (cd "$dir" && env ${LLM_ENV[@]+"${LLM_ENV[@]}"} ./setup.sh --setup "${setup_args[@]}")
        fi
    fi

    models="$(llm_models | paste -sd ' ' -)"
    llm_share_models   # новые файлы — сразу и второму проекту
    if [[ -n $models ]]; then
        ok "$L_NAME $(llm_version): установлено $models. Запуск — пункт $(num "${L_APP}_run")"
        NOTES+=("$L_NAME: запуск — пункт $(num "${L_APP}_run") (порт ${L_PORT}+). Модели — в $(dirname "$dir")/$L_DATA.")
    else
        warn "модель $L_NAME не установлена — запустите пункт $(num "$L_APP") ещё раз (загрузка продолжится)"
    fi
}

# Запуск с доступом из локальной сети; Ctrl+C останавливает и возвращает в меню. start_llm strata|polystrata
start_llm() {
    local port args=()
    if ! llm_installed "$1"; then
        warn "$L_NAME ещё не установлена — выберите пункт $(num "$L_APP")"
        return 0
    fi
    port="$(llm_running_port)"
    if [[ -n $port ]]; then
        step "$L_NAME уже работает (порт $port)"
        local lan=0
        ss -Htln "sport = :$port" 2>/dev/null | awk '{print $4}' | grep -qvE '^(127\.|\[::1\]|::1)' && lan=1
        llm_links "$port" "$lan"
        return 0
    fi
    llm_check_busy "$1" || return 0
    if ! port="$(llm_free_port)"; then
        warn "нет свободного порта в диапазоне $L_PORT–$((L_PORT + 20))"
        return 0
    fi

    step "Запуск $L_NAME (Ctrl+C — остановить и вернуться в меню)"
    [[ $port == "$L_PORT" ]] || echo "  Порт $L_PORT занят — использую $port"
    open_llm_port "$port"
    echo
    llm_links "$port" 1
    echo
    echo "  Модель загружается 1–3 минуты: компьютер может подтормаживать — это нормально."
    echo "  Ссылки заработают, когда $L_NAME напишет «ready». Ключа доступа нет: в локальной сети"
    echo "  ей может пользоваться любой (задать ключ: $(echo "$L_APP" | tr a-z A-Z)_API_KEY=секрет перед запуском скрипта)."
    echo

    # --host 0.0.0.0: доступ из сети (setup.py запомнит это в настройках модели)
    args=(--port "$port" --host 0.0.0.0)
    [[ -n $L_KEY ]] && args+=(--api-key "$L_KEY")
    [[ $L_BUILD == 1 ]] && args+=(--build)
    llm_env
    chmod +x "$L_DIR/setup.sh" 2>/dev/null || true
    # Свой обработчик (а не игнор), чтобы Ctrl+C остановил сервер, но не этот скрипт
    trap ':' INT
    (cd "$L_DIR" && exec env ${LLM_ENV[@]+"${LLM_ENV[@]}"} ./setup.sh "${args[@]}") || true
    trap - INT
    close_llm_port
    echo
    ok "$L_NAME остановлена"
}

# --- Basalt: ещё один движок для больших моделей ------------------------------------
#   RTX 50 (Blackwell, sm_120)  github.com/jesdga95/basalt           — исходный проект
#   RTX 40 (Ada, sm_89)         github.com/KurrynDev13/Basalt-Ada    — его форк; на RTX 50 не запускается
# Ставится готовый релиз (ничего не собирается). В папке Basalt: app/ — движок и его Python-окружение,
# models/ — модели (.basalt), cublas/ — библиотека cuBLAS, если её нет в системе, basalt_config.json —
# настройки моделей (скрипт только добавляет новые), api_key — ключ доступа.
# ключ|название|репозиторий Hugging Face|файл|ГБ|--kv|описание
BASALT_MODELS=(
    "qwen4|Qwen4-35B-A3B|jesdga/Qwen4-35B-A3B-Basalt|Qwen4-35B-A3B-NVFP4.basalt|32|int8|основная сборка авторов; часть модели — в RAM"
    "qwen4-stq|Qwen4-35B-A3B (сжатая)|florian862-art/Qwen4-35B-A3B-STQ-Basalt|Qwen4-35B-A3B-STQ-3.000bpw-16GB.basalt|27|int8|сборка сообщества под 16 ГБ видеопамяти; точность ниже"
    "gemma4|Gemma 4 26B A4B|jesdga/Gemma-4-Basalt|Gemma-4-26B-A4B-it-NVFP4-F8.basalt|18|fp8|часть модели — в RAM"
    "muse|Muse Glimmer 1.5 30B (сжатая)|florian862-art/Muse-Glimmer-1.5-30B-STQ-Basalt|Muse-Glimmer-1.5-30B-STQ-2.50bpw-Attn3.00.basalt|13|int8|сборка сообщества; помещается в 16 ГБ видеопамяти целиком"
    "inkling|Inkling 2 Mini|jesdga/Inkling-2-Mini-Basalt|Inkling-2-Mini-NVFP4-MX8.basalt|19|fp8|почти вся в видеопамяти, остаток — в RAM"
    "mistral5|Mistral 5 Nano 95B|jesdga/Mistral-5-Nano-Basalt|Mistral-5-Nano-Preview-MXFP4.basalt|56|fp8|нужно около 60 ГБ RAM"
    "flash-next|Qwen3.8-Flash-Next 125B|jesdga/Qwen3.8-Flash-Next-Basalt|Qwen3.8-FN-UD-IQ3_XXS.basalt|82|int8|та же модель, что в Strata, но файл свой; займёт почти всю RAM"
)

basalt_version() { cat "$BASALT_DIR/app/.release" 2>/dev/null || echo "?"; }
# Модели из basalt_config.json, чьи файлы на месте, — их имена (первая загружается при запуске)
basalt_models() {
    python3 - "$BASALT_DIR" 2>/dev/null <<'PY' || true
import glob, json, os, sys
root = sys.argv[1]
conf = os.path.join(root, "basalt_config.json")
if os.path.isfile(conf):
    try:
        models = json.load(open(conf, encoding="utf-8"))["models"]
    except (ValueError, KeyError, TypeError):   # файл правили руками, например с комментариями
        models = [{"model": f} for f in sorted(glob.glob(os.path.join(root, "models", "**", "*.basalt"), recursive=True))]
    for m in models:
        if os.path.isfile(os.path.join(root, m.get("model", "-"))):
            print(m.get("alias") or os.path.basename(m["model"]))
PY
}
basalt_installed() {
    [[ -x $BASALT_DIR/app/bin/basalt && -x $BASALT_DIR/app/.venv/bin/python && -s $BASALT_DIR/basalt_config.json ]]
}
basalt_key() {
    if [[ -n $BASALT_API_KEY ]]; then echo "$BASALT_API_KEY"; else head -n1 "$BASALT_DIR/api_key" 2>/dev/null || true; fi
}

# Репозиторий под видеокарту → BASALT_SLUG. Код 1 — карта не подходит.
BASALT_SLUG=""
basalt_pick_repo() {
    local cap
    if [[ -n $BASALT_REPO ]]; then
        BASALT_SLUG="$(L_REPO=$BASALT_REPO llm_slug)"; return 0
    fi
    cap="$(nvidia-smi --query-gpu=compute_cap --format=csv,noheader 2>/dev/null | head -n1 | tr -d ' ' || true)"
    case $cap in
        8.9)  BASALT_SLUG=KurrynDev13/Basalt-Ada ;;
        12.*) BASALT_SLUG=jesdga95/basalt ;;
        [0-9]*) warn "Basalt работает только на RTX 40 и RTX 50 (архитектура этой карты: $cap)"; return 1 ;;
        *)    BASALT_SLUG=jesdga95/basalt   # драйвер ещё не загружен; скрипт рассчитан на RTX 5080
              warn "драйвер NVIDIA не работает (nvidia-smi) — Basalt нужен драйвер 580+: пункт $(num nvidia) и перезагрузка" ;;
    esac
}

# «тег адрес sha256» архива для Linux x64; пусто — GitHub не ответил или такого релиза нет
basalt_release() {
    local what=latest
    [[ $BASALT_REF == latest ]] || what="tags/$BASALT_REF"
    curl -fsSL --max-time 20 "https://api.github.com/repos/$BASALT_SLUG/releases/$what" 2>/dev/null | python3 -c '
import json, sys
d = json.load(sys.stdin)
for a in d["assets"]:
    if a["name"].endswith("-linux-x64.tar.gz"):
        print(d["tag_name"], a["browser_download_url"], (a.get("digest") or "").removeprefix("sha256:") or "-")
        break' 2>/dev/null || true
}

# Движок: скачать релиз, проверить сумму, поставить Python-окружение. Старая версия остаётся, пока новая не готова.
basalt_install_app() {
    local dir=$BASALT_DIR tag url sha tmp now want
    read -r tag url sha <<< "$(basalt_release)" || true
    now="$(basalt_version)"
    if [[ -z $tag ]]; then
        [[ -x $dir/app/.venv/bin/python ]] || die "не удалось получить релиз Basalt ($BASALT_REF) с github.com/$BASALT_SLUG"
        warn "не удалось узнать о релизе $BASALT_REF (нет сети?) — оставляю $now"
        return 0
    fi
    want="$BASALT_SLUG $tag"
    if [[ $now == "$want" && -x $dir/app/.venv/bin/python ]]; then
        ok "Basalt $tag — уже эта версия"
        return 0
    fi
    echo "  Скачиваю Basalt $tag (github.com/$BASALT_SLUG)…"
    tmp="$dir/.download"
    rm -rf "$tmp"; mkdir -p "$tmp/app"
    curl -fL --progress-bar -o "$tmp/basalt.tar.gz" "$url"
    if [[ $sha != - ]]; then
        echo "$sha  $tmp/basalt.tar.gz" | sha256sum -c --quiet - || die "контрольная сумма Basalt не совпала — запустите пункт ещё раз"
    fi
    tar -xzf "$tmp/basalt.tar.gz" -C "$tmp/app" --strip-components=1
    [[ -x $tmp/app/bin/basalt ]] || die "в архиве Basalt нет программы bin/basalt"

    rm -rf "$dir/app.old"
    [[ ! -d $dir/app ]] || mv "$dir/app" "$dir/app.old"
    mv "$tmp/app" "$dir/app"
    rm -rf "$tmp"
    echo "  Python-окружение…"
    if ! (cd "$dir/app" && uv sync --locked --quiet); then
        rm -rf "$dir/app"
        [[ ! -d $dir/app.old ]] || mv "$dir/app.old" "$dir/app"
        die "не удалось поставить Python-пакеты Basalt — причина выше$([[ ! -d $dir/app ]] || echo "; осталась прежняя версия")"
    fi
    echo "$want" > "$dir/app/.release"
    rm -rf "$dir/app.old"
    ok "Basalt $tag"
}

# cuBLAS 13: системная (CUDA Toolkit), иначе — пакет NVIDIA с PyPI в папку Basalt
BASALT_CUBLAS_SUB=cublas/nvidia/cu13/lib
basalt_install_cublas() {
    if [[ $(ldconfig -p 2>/dev/null) == *libcublas.so.13* ]]; then
        ok "cuBLAS 13 есть в системе"
    elif [[ -e $BASALT_DIR/$BASALT_CUBLAS_SUB/libcublas.so.13 ]]; then
        ok "cuBLAS 13 уже скачана"
    else
        echo "  Скачиваю cuBLAS $BASALT_CUBLAS (библиотека NVIDIA, несколько сотен МБ)…"
        uv pip install --quiet --python "$BASALT_DIR/app/.venv/bin/python" --target "$BASALT_DIR/cublas" "nvidia-cublas==$BASALT_CUBLAS"
        [[ -e $BASALT_DIR/$BASALT_CUBLAS_SUB/libcublas.so.13 ]] || die "в пакете nvidia-cublas нет libcublas.so.13"
        ok "cuBLAS $BASALT_CUBLAS"
    fi
}

# Запуск программы basalt с нужной cuBLAS
basalt_cmd() {
    local libs=${LD_LIBRARY_PATH:-}
    [[ ! -d $BASALT_DIR/$BASALT_CUBLAS_SUB ]] || libs="$BASALT_DIR/$BASALT_CUBLAS_SUB${libs:+:$libs}"
    (cd "$BASALT_DIR/app" && exec env ${libs:+"LD_LIBRARY_PATH=$libs"} bin/basalt "$@")
}

# Выбор модели → строка из BASALT_MODELS в BASALT_PICK (пусто — пропустить)
BASALT_PICK=""
BASALT_PICK_DIR=""   # подпапка в models/ для моделей не из списка: имена файлов у разных авторов совпадают

# --kv под семейство модели (чужое значение Basalt не примет); пусто — по умолчанию у движка
basalt_guess_kv() {
    case ${1,,} in
        *qwen*|*muse*) echo int8 ;;
        *gemma*|*mistral*|*nemochonk*|*inkling*|*deepseek*) echo fp8 ;;
    esac
}

# Модель по ссылке на Hugging Face → BASALT_PICK: basalt_custom_model [автор/репозиторий или ссылка]
basalt_custom_model() {
    local link=${1:-} repo want="" list rc n i ans file gb m name rows=()
    if [[ -z $link ]]; then
        echo "  Готовые модели: https://huggingface.co/models?search=basalt"
        echo "  Сборки сообщества никто не проверяет — берите у авторов, которым доверяете."
        read -r -p "  Ссылка или автор/репозиторий (Enter — отмена): " link || true
    fi
    link="${link//[[:space:]]/}"; link="${link%%[?#]*}"
    link="${link#http://}"; link="${link#https://}"; link="${link#www.}"; link="${link#huggingface.co/}"; link="${link#hf.co/}"
    [[ -n $link ]] || return 0
    if [[ ! $link =~ ^([A-Za-z0-9._-]+/[A-Za-z0-9._-]+)(/(blob|resolve|tree)/[^/]+(/(.*))?)?/?$ ]]; then
        warn "не похоже на модель Hugging Face: нужно вида jesdga/Gemma-4-Basalt или ссылка на её страницу"
        return 0
    fi
    repo="${BASH_REMATCH[1]}"; want="${BASH_REMATCH[5]:-}"
    rc=0
    list="$(trap - ERR; HF_TOKEN="$HF_TOKEN" python3 - "$repo" "$HF_MODE" "$(hf_token_file)" <<'PY'
import json, os, re, sys, urllib.error, urllib.request
repo, mode, path = sys.argv[1:]
token = os.environ.get("HF_TOKEN", "")
if mode == "anon":
    token = ""
elif not token and os.path.isfile(path):
    token = open(path).read().strip()
req = urllib.request.Request(f"https://huggingface.co/api/models/{repo}?blobs=true")
if token:
    req.add_header("Authorization", "Bearer " + token)
try:
    files = json.load(urllib.request.urlopen(req, timeout=30)).get("siblings", [])
except urllib.error.HTTPError as e:
    sys.exit(3 if e.code in (401, 403, 404) else 4)
except (OSError, ValueError):
    sys.exit(4)
for f in files:
    name = f["rfilename"]
    if name.endswith(".basalt") and re.fullmatch(r"[\w .+()/-]+", name) and ".." not in name:
        print(f"{name}|{-(-(f.get('size') or 0) // 2**30)}")
PY
    )" || rc=$?
    case $rc in
        0) ;;
        3) warn "модель $repo не найдена или закрыта (закрытой нужен токен и согласие с условиями на её странице)"; return 0 ;;
        *) warn "huggingface.co не ответил — попробуйте позже"; return 0 ;;
    esac
    while IFS= read -r m; do
        if [[ -n $m && ( -z $want || ${m%%|*} == "$want" || ${m%%|*} == "${want%/}"/* ) ]]; then rows+=("$m"); fi
    done <<< "$list"
    n=${#rows[@]}
    if (( n == 0 )); then
        warn "в $repo нет файлов .basalt — Basalt открывает только их (GGUF и safetensors не подойдут)"
        return 0
    fi
    i=1
    if (( n > 1 )) && [[ -t 0 ]]; then
        echo "  Файлы в $repo:"
        for i in "${!rows[@]}"; do echo "    $((i + 1))) ${rows[i]%%|*} — ${rows[i]##*|} ГБ"; done
        echo "    0) отмена"
        while true; do
            read -r -p "  Какой файл? " ans || ans=0
            if [[ $ans == 0 ]]; then return 0; fi
            if [[ $ans =~ ^[1-9][0-9]?$ ]] && (( ans <= n )); then i=$ans; break; fi
            echo "  Введите число от 0 до $n"
        done
    fi
    file="${rows[i-1]%%|*}"; gb="${rows[i-1]##*|}"
    for m in "${BASALT_MODELS[@]}"; do   # та же модель есть в списке — берём её настройки оттуда
        if [[ $m == *"|$repo|$file|"* ]]; then BASALT_PICK=$m; return 0; fi
    done
    name="$(basename "$file" .basalt)"
    BASALT_PICK="${name,,}|$name|$repo|$file|$gb|$(basalt_guess_kv "$repo $name")|"
    BASALT_PICK_DIR="${repo/\//--}/"
}

basalt_choose_model() {
    local i m key name file gb note ans mark def=1
    BASALT_PICK=""; BASALT_PICK_DIR=""
    if [[ $BASALT_MODEL == */* ]]; then basalt_custom_model "$BASALT_MODEL"; return 0; fi
    if [[ -n $BASALT_MODEL ]]; then
        for m in "${BASALT_MODELS[@]}"; do
            if [[ ${m%%|*} == "$BASALT_MODEL" ]]; then BASALT_PICK=$m; return 0; fi
        done
        warn "нет модели «$BASALT_MODEL»; есть: $(printf '%s\n' "${BASALT_MODELS[@]}" | cut -d'|' -f1 | paste -sd ' ' -)"
    fi
    if [[ ! -t 0 ]]; then BASALT_PICK=${BASALT_MODELS[0]}; return 0; fi
    echo
    echo "  Модели (видеокарта и RAM работают вместе, поэтому модель может быть больше видеопамяти):"
    for i in "${!BASALT_MODELS[@]}"; do
        IFS='|' read -r key name _ file gb _ note <<< "${BASALT_MODELS[i]}"
        mark=""; [[ ! -f $BASALT_DIR/models/$file ]] || mark=" [скачана]"
        echo "    $((i + 1))) $name — $gb ГБ, $note$mark"
    done
    echo "    $((${#BASALT_MODELS[@]} + 1))) другая — по ссылке на Hugging Face"
    echo "    0) не скачивать сейчас"
    [[ -z $(basalt_models) ]] || def=0
    while true; do
        read -r -p "  Какую модель? [$def]: " ans || ans=0
        ans=${ans:-$def}
        if [[ $ans == 0 ]]; then return 0; fi
        if [[ $ans == $((${#BASALT_MODELS[@]} + 1)) ]]; then basalt_custom_model; return 0; fi
        if [[ $ans =~ ^[1-9]$ ]] && (( ans <= ${#BASALT_MODELS[@]} )); then
            BASALT_PICK=${BASALT_MODELS[ans-1]}; return 0
        fi
        echo "  Введите число от 0 до $((${#BASALT_MODELS[@]} + 1))"
    done
}

# Токен Hugging Face: необязателен (модели Basalt открытые), с ним выше лимиты скачивания.
# Хранится там же, куда его кладёт «hf auth login», поэтому его видят и другие программы на huggingface_hub.
hf_token_file() { echo "${HF_TOKEN_PATH:-${HF_HOME:-${XDG_CACHE_HOME:-$HOME/.cache}/huggingface}/token}"; }

# Проверка: 0 — верный (HF_USER — имя), 1 — отклонён, 2 — проверить не удалось.
# Токен идёт через stdin: в списке процессов и в логе его нет.
HF_USER=""
hf_token_check() {   # hf_token_check токен
    local out code nl=$'\n'
    HF_USER=""
    out="$(printf 'Authorization: Bearer %s\n' "$1" \
        | curl -sS --max-time 15 -H @- -w '\n%{http_code}' https://huggingface.co/api/whoami-v2 2>/dev/null || true)"
    code="${out##*"$nl"}"
    case $code in
        200) HF_USER="$(python3 -c 'import json, sys; print(json.load(sys.stdin).get("name", ""))' <<<"${out%"$nl"*}" 2>/dev/null || true)" ;;
        401|403) return 1 ;;
        *) return 2 ;;
    esac
}

# Найти токен или спросить. HF_MODE: пусто — как обычно; anon — скачивать без токена (сохранённый неверный).
HF_MODE=""
hf_token_setup() {
    local file tok rc
    HF_MODE=""
    file="$(hf_token_file)"
    if [[ -n $HF_TOKEN ]]; then
        rc=0; hf_token_check "$HF_TOKEN" || rc=$?
        if (( rc != 1 )); then
            ok "Токен Hugging Face: из HF_TOKEN${HF_USER:+ ($HF_USER)}, только на этот запуск"
            return 0
        fi
        warn "Hugging Face не принял токен из HF_TOKEN"
        HF_MODE=anon
    elif [[ -s $file ]]; then
        rc=0; hf_token_check "$(head -n1 "$file" | tr -d '[:space:]')" || rc=$?
        if (( rc != 1 )); then
            ok "Токен Hugging Face: сохранён${HF_USER:+ ($HF_USER)}. Удалить: rm $file"
            return 0
        fi
        warn "Hugging Face не принял сохранённый токен: он отозван или истёк"
        HF_MODE=anon
    fi
    [[ -t 0 ]] || return 0
    echo "  Токен Hugging Face (необязательно): с ним выше лимиты скачивания."
    echo "  Создать: https://huggingface.co/settings/tokens → тип Read"
    while true; do
        tok=""
        read -r -s -p "  Вставьте токен (на экране не виден) или нажмите Enter, чтобы пропустить: " tok || true
        echo
        tok="${tok//[[:space:]]/}"
        [[ -n $tok ]] || return 0
        rc=0; hf_token_check "$tok" || rc=$?
        if (( rc == 1 )); then
            warn "Hugging Face не принял этот токен — скопируйте его целиком (начинается с hf_)"
            continue
        fi
        mkdir -p "$(dirname "$file")"
        rm -f "$file.rtx-tmp"
        (umask 077; printf '%s' "$tok" > "$file.rtx-tmp")
        mv -f "$file.rtx-tmp" "$file"
        HF_TOKEN=""; HF_MODE=""
        if (( rc == 0 )); then ok "токен сохранён${HF_USER:+ ($HF_USER)}: $file"
        else warn "токен сохранён, но проверить его не удалось: huggingface.co не ответил"; fi
        return 0
    done
}

# hf download с нужным токеном; неверный мешал бы качать даже открытые модели.
# hf рисует полосу загрузки, только если пишет прямо в терминал, а вывод пунктов идёт через tee в лог, —
# поэтому его вывод отправляется в терминал напрямую (и лог не забивается тысячами строк полосы).
hf_download() {
    local envs=(-u HF_HUB_DISABLE_PROGRESS_BARS)
    if [[ $HF_MODE == anon ]]; then
        envs+=(-u HF_TOKEN -u HUGGING_FACE_HUB_TOKEN HF_HUB_DISABLE_IMPLICIT_TOKEN=1)
    elif [[ -n $HF_TOKEN ]]; then
        export HF_TOKEN
    else
        envs+=(-u HF_TOKEN)
    fi
    local cmd=(env "${envs[@]}" uv tool run --from huggingface-hub hf download "$@")
    if [[ -t 0 ]] && { : > /dev/tty; } 2>/dev/null; then
        "${cmd[@]}" > /dev/tty 2>&1
    else
        "${cmd[@]}"
    fi
}

# Скачать выбранную модель (BASALT_PICK) и записать в basalt_config.json. Первая в файле загружается при запуске,
# остальные — по запросу: Basalt сама меняет модель, когда в приложении выбрана другая. 1 — модель не добавлена.
basalt_add_model() {
    local key name repo file gb kv path dir free_gb ram_gb first=1 vision=dynamic have
    IFS='|' read -r key name repo file gb kv _ <<< "$BASALT_PICK"
    dir="$BASALT_DIR/models/$BASALT_PICK_DIR"; dir="${dir%/}"
    path="models/$BASALT_PICK_DIR$file"
    if [[ ! -f $BASALT_DIR/$path ]]; then
        mkdir -p "$dir"
        free_gb="$(df -Pk "$dir" | awk 'NR==2 {print int($4 / 1048576)}')"
        if [[ -n $free_gb ]] && (( free_gb < gb + 5 )); then
            warn "на диске свободно ${free_gb} ГБ, а $name занимает $gb ГБ"
            ask_yes "Всё равно скачать?" 0 || return 1
        fi
        ram_gb="$(awk '/^MemTotal:/ {print int($2 / 1048576)}' /proc/meminfo 2>/dev/null || true)"
        if [[ -n $ram_gb ]] && (( gb > ram_gb )); then
            warn "$name занимает $gb ГБ, а оперативной памяти $ram_gb ГБ: модель может не запуститься или работать очень медленно"
            ask_yes "Всё равно скачать?" 0 || return 1
        fi
        echo "  Скачиваю $name ($gb ГБ) с huggingface.co/$repo…"
        if ! hf_download "$repo" "$file" --local-dir "$dir" || [[ ! -f $BASALT_DIR/$path ]]; then
            warn "модель не скачалась — запустите пункт ещё раз и выберите её же (загрузка продолжится)"
            return 1
        fi
        ok "$name скачана"
    fi
    have="$(basalt_models)"
    if [[ -n $have && -z $BASALT_MODEL ]]; then
        first=0
        if ask_yes "Загружать $name первой при запуске Basalt? (сейчас первая: $(head -n1 <<< "$have"))" 0; then first=1; fi
    fi
    case ${file,,} in *ernie*|*gemma-4-12b*|*glm*) vision="" ;; esac   # эти читают только текст
    python3 - "$BASALT_DIR/basalt_config.json" "$key" "$path" "$kv" "$BASALT_CONTEXT" "$vision" "$first" <<'PY' || return 1
import json, os, sys
path, alias, model, kv, ctx, vision, first = sys.argv[1:]
cfg = {"version": 2, "models": []}
new = {"model": model, "alias": alias, "max-context": int(ctx)}
if kv:
    new["kv"] = kv
if vision:
    new["vision"] = vision
if os.path.exists(path) and os.path.getsize(path):
    try:
        cfg = json.load(open(path, encoding="utf-8"))
        cfg["models"]
    except (ValueError, KeyError, TypeError):
        # файл правили руками (например, есть комментарии //) — не затираем
        print(f"  ! {path} изменён вручную — добавьте модель сами: " + json.dumps(new))
        sys.exit(1)
models = cfg["models"]
entry = next((m for m in models if m.get("model") == model), None)
if entry is None:
    names, n = {m.get("alias") for m in models}, 2
    while new["alias"] in names:   # одинаковые имена Basalt не принимает
        new["alias"], n = f"{alias}-{n}", n + 1
    entry = new
    models.append(entry)
if first == "1":
    models.remove(entry)
    models.insert(0, entry)
with open(path + ".tmp", "w", encoding="utf-8") as f:
    json.dump(cfg, f, ensure_ascii=False, indent=2)
    f.write("\n")
os.replace(path + ".tmp", path)
print(f"  Имя модели в приложениях: {entry.get('alias') or os.path.basename(model)}")
PY
    if (( first == 1 )); then ok "$name: загружается первой при запуске"
    else ok "$name добавлена: загрузится, когда её выберут в приложении"; fi
}

basalt_doctor() {
    echo "  Проверка (basalt doctor):"
    basalt_cmd doctor --config "$BASALT_DIR/basalt_config.json" --port "$BASALT_PORT" 2>&1 | sed 's/^/    /'
}

# Пункт меню: ещё одна модель. Basalt при этом может работать — новую модель она увидит после перезапуска.
basalt_more_models() {
    local conf="$BASALT_DIR/basalt_config.json" backup=""
    llm_use basalt
    step "Basalt: ещё одна модель → $BASALT_DIR/models"
    if [[ ! -x $BASALT_DIR/app/bin/basalt ]] || ! command -v uv >/dev/null 2>&1; then
        warn "Basalt ещё не установлена — выберите пункт $(num basalt)"
        return 0
    fi
    hf_token_setup
    basalt_choose_model
    [[ -n $BASALT_PICK ]] || return 0
    [[ ! -s $conf ]] || backup="$(cat "$conf")"
    basalt_add_model || return 0
    if ! basalt_doctor; then
        warn "Basalt нашла ошибки (строки error выше)"
        if [[ -n $backup ]] && ask_yes "Убрать эту модель из настроек? Скачанный файл останется." 1; then
            printf '%s\n' "$backup" > "$conf"
            ok "настройки возвращены"
        fi
        return 0
    fi
    if [[ -n $(llm_running_port) ]]; then
        echo "  Basalt сейчас работает: чтобы она увидела модель, остановите её (Ctrl+C в её окне) и запустите снова — пункт $(num basalt_run)"
    else
        echo "  Запуск: пункт $(num basalt_run)"
    fi
    echo "  DeepSeek Harness на этом компьютере увидит модель сам; на другом: Настройки → Модели → Basalt → Изменить →"
    echo "  «Получить доступные модели». При выборе другой модели Basalt переключается на неё несколько минут."
}

install_basalt() {
    llm_use basalt
    step "Basalt → $BASALT_DIR"
    basalt_pick_repo || return 0
    if [[ -n $(llm_running_port) ]]; then
        warn "Basalt сейчас работает — остановите её (Ctrl+C в её окне) и запустите пункт снова"
        return 0
    fi
    local p pkgs=()
    for p in uv curl tar python3 iproute; do
        rpm -q "$p" >/dev/null 2>&1 || pkgs+=("$p")
    done
    if (( ${#pkgs[@]} > 0 )); then
        echo "  Устанавливаю: ${pkgs[*]}"
        dnf_try install -y "${pkgs[@]}"
    fi
    mkdir -p "$BASALT_DIR/models"
    basalt_install_app
    basalt_install_cublas
    # Ключ: Basalt открывается в локальную сеть, а без ключа её авторы этого делать не советуют
    if [[ ! -s $BASALT_DIR/api_key ]]; then
        (umask 077; python3 -c 'import secrets; print(secrets.token_hex(8))' > "$BASALT_DIR/api_key")
    fi

    local have
    have="$(basalt_models | paste -sd ' ' -)"
    BASALT_PICK=""
    if [[ -z $have || -n $BASALT_MODEL ]]; then
        hf_token_setup
        basalt_choose_model
    else
        ok "модели: $have. Скачать ещё или сменить первую — пункт $(num basalt_model)"
    fi
    [[ -z $BASALT_PICK ]] || basalt_add_model || true

    if basalt_installed; then
        if basalt_doctor; then
            ok "Basalt готова. Запуск — пункт $(num basalt_run)"
        else
            warn "Basalt установлена, но не запустится, пока не исправлены ошибки выше (строки error)"
        fi
        NOTES+=("Basalt: запуск — пункт $(num basalt_run) (порт ${BASALT_PORT}+). Модели и настройки — в $BASALT_DIR.")
    else
        warn "модель Basalt не установлена — запустите пункт $(num basalt) ещё раз"
    fi
}

# Запуск с доступом из локальной сети; Ctrl+C останавливает и возвращает в меню
# Что ввести в DeepSeek Harness на другом компьютере в локальной сети. Названия полей — как в его настройках.
# Модель и контекст — из basalt_config.json (при запуске загружается первая модель в списке).
basalt_dsh_help() {   # basalt_dsh_help ПОРТ
    local ips=() ip model="" ctx=""
    while read -r ip; do [[ -z $ip ]] || ips+=("$ip"); done < <(lan_ips)
    (( ${#ips[@]} > 0 )) || return 0
    read -r model ctx < <(python3 - "$BASALT_DIR/basalt_config.json" 2>/dev/null <<'PY' || true
import json, os, sys
m = json.load(open(sys.argv[1], encoding="utf-8"))["models"][0]
print(m.get("alias") or os.path.basename(m["model"]), int(m.get("max-context") or 0))
PY
    ) || true
    echo "  ── DeepSeek Harness на другом компьютере в этой сети ──"
    echo "  Если при первом запуске просит войти — закройте это окно или нажмите «Добавить ключ API» → «Настроить позже»."
    echo
    echo "  1. Меню внизу слева → Настройки → Модели → Добавить провайдера моделей → Пользовательский API моделей"
    echo "     (Settings → Models → Add model provider → Custom model API)"
    echo
    echo "    ID провайдера (Provider ID):            basalt"
    echo "    Отображаемое название (Display name):   Basalt"
    echo "    Протокол API (API protocol):            OpenAI Chat Completions"
    echo "    Базовый URL (Base URL):                 http://${ips[0]}:$1/v1"
    echo "    Ключ API (API key):                     $(basalt_key)"
    echo
    echo "  2. «Получить доступные модели» → «Обновить список» → «Создать провайдера»"
    echo "     (Fetch available models → Update list → Create provider)"
    if [[ -n $model && ${ctx:-0} -gt 0 ]]; then
        echo "     Если список не получен — «Добавить модель»: ID модели $model, контекстное окно $ctx"
    fi
    echo "  3. В новой сессии под полем ввода: «Выберите модель» → ${model:-модель Basalt}"
    echo
    echo "  Ошибка «could not reach» на Mac: Системные настройки → Конфиденциальность и безопасность → Локальная сеть →"
    echo "  включите DeepSeek Harness, затем закройте приложение (Cmd+Q) и откройте снова."
    for ip in "${ips[@]:1}"; do
        echo "  Если адрес не открывается, попробуйте http://$ip:$1/v1"
    done
}

start_basalt() {
    local port keyfile="$BASALT_DIR/api_key" tmpkey=""
    llm_use basalt
    if ! basalt_installed; then
        warn "Basalt ещё не установлена — выберите пункт $(num basalt)"
        return 0
    fi
    port="$(llm_running_port)"
    if [[ -n $port ]]; then
        step "Basalt уже работает (порт $port)"
        if bound_lan_port "$port"; then llm_links "$port" 1; else llm_links "$port" 0; fi
        echo "  Ключ доступа: $(basalt_key)"
        if bound_lan_port "$port"; then echo; basalt_dsh_help "$port"; fi
        return 0
    fi
    llm_check_busy basalt || return 0
    if ! port="$(llm_free_port)"; then
        warn "нет свободного порта в диапазоне $BASALT_PORT–$((BASALT_PORT + 20))"
        return 0
    fi
    # Свой ключ из BASALT_API_KEY — через временный файл, чтобы он не был виден в списке процессов
    if [[ -n $BASALT_API_KEY ]]; then
        tmpkey="$(mktemp)"; echo "$BASALT_API_KEY" > "$tmpkey"; keyfile=$tmpkey
    fi

    step "Запуск Basalt (Ctrl+C — остановить и вернуться в меню)"
    [[ $port == "$BASALT_PORT" ]] || echo "  Порт $BASALT_PORT занят — использую $port"
    open_llm_port "$port"
    echo
    llm_links "$port" 1
    echo
    echo "  Ключ доступа: $(basalt_key)"
    echo "  Страница спросит его при первом открытии; в приложениях он указывается как API key."
    echo
    basalt_dsh_help "$port"
    echo "  Показать эту сводку ещё раз: пункт $(num basalt_run) в другом окне"
    echo
    echo "  Модель загружается несколько минут: компьютер может подтормаживать — это нормально."
    echo

    # Свой обработчик (а не игнор), чтобы Ctrl+C остановил сервер, но не этот скрипт
    trap ':' INT
    # --fit-max-tokens: DeepSeek Harness просит ответ почти во весь свободный контекст и считает токены приблизительно;
    # без этого Basalt ответила бы ошибкой 400, а так она просто укорачивает предел ответа
    basalt_cmd serve --config "$BASALT_DIR/basalt_config.json" --host 0.0.0.0 --port "$port" --api-key-file "$keyfile" --fit-max-tokens || true
    trap - INT
    [[ -z $tmpkey ]] || rm -f "$tmpkey"
    close_llm_port
    echo
    ok "Basalt остановлена"
}

# --- Обновление самого скрипта (github.com/obotkov/rtx_fedora) -------------------
# Скрипт живёт в git-клоне репозитория: обновление — git pull и перезапуск меню.
# Если скрипт скопирован файлом, пункт скачивает репозиторий в SCRIPT_HOME (~/rtx_fedora).
self_is_clone() {
    [[ -d $SCRIPT_DIR/.git ]] && git -C "$SCRIPT_DIR" remote get-url origin 2>/dev/null | grep -q 'rtx_fedora'
}
self_version() { git -C "$SCRIPT_DIR" log -1 --format='%h от %cd' --date=short 2>/dev/null || echo "?"; }

# При запуске меню: тихо узнаём, есть ли новая версия (не дольше 5 с; без сети — молча)
SELF_BEHIND=""
self_check_quiet() {
    SELF_BEHIND=""
    command -v git >/dev/null 2>&1 && self_is_clone || return 0
    timeout 5 git -C "$SCRIPT_DIR" fetch -q origin >/dev/null 2>&1 || return 0
    SELF_BEHIND="$(git -C "$SCRIPT_DIR" rev-list --count 'HEAD..@{u}' 2>/dev/null || true)"
}

# Обновляет скрипт; в SELF_NEW — путь к новой версии для перезапуска (пусто — перезапуск не нужен)
SELF_NEW=""
update_self() {
    local old behind dirty
    SELF_NEW=""
    step "Обновление скрипта с GitHub ($SCRIPT_REPO)"
    command -v git >/dev/null 2>&1 || sudo dnf install -y git
    if ! self_is_clone; then
        warn "этот скрипт скопирован файлом, а не скачан через git — скачиваю репозиторий в $SCRIPT_HOME"
        if [[ -d $SCRIPT_HOME/.git ]]; then
            git -C "$SCRIPT_HOME" pull --ff-only || { warn "не удалось обновить $SCRIPT_HOME"; return 0; }
        else
            git clone "$SCRIPT_REPO" "$SCRIPT_HOME" || { warn "не удалось скачать $SCRIPT_REPO"; return 0; }
        fi
        chmod +x "$SCRIPT_HOME"/*.sh "$SCRIPT_HOME"/monitoring/*.sh 2>/dev/null || true
        ok "скрипт скачан: $SCRIPT_HOME — дальше запускайте его оттуда:"
        echo "    $SCRIPT_HOME/fedora-rtx5080-setup.sh"
        SELF_NEW="$SCRIPT_HOME/fedora-rtx5080-setup.sh"
        return 0
    fi
    if ! git -C "$SCRIPT_DIR" fetch -q origin; then
        warn "не удалось связаться с GitHub — проверьте интернет"
        return 0
    fi
    behind="$(git -C "$SCRIPT_DIR" rev-list --count 'HEAD..@{u}' 2>/dev/null || echo 0)"
    if (( behind == 0 )); then
        ok "уже последняя версия ($(self_version))"
        SELF_BEHIND=0
        return 0
    fi
    echo "  Новое на GitHub ($behind):"
    git -C "$SCRIPT_DIR" log --format='    %h  %cd  %s' --date=short 'HEAD..@{u}' | head -n 20
    dirty="$(git -C "$SCRIPT_DIR" status --porcelain --untracked-files=no)"
    if [[ -n $dirty ]]; then
        warn "файлы скрипта изменены вручную — обновление остановлено, чтобы их не потерять:"
        sed 's/^/    /' <<< "$dirty"
        echo "  Отменить изменения: git -C '$SCRIPT_DIR' checkout -- .   и снова этот пункт"
        return 0
    fi
    old="$(git -C "$SCRIPT_DIR" rev-parse --short HEAD)"
    if ! git -C "$SCRIPT_DIR" merge --ff-only --quiet '@{u}'; then
        warn "не удалось обновить: версия на компьютере разошлась с GitHub (git -C '$SCRIPT_DIR' status)"
        return 0
    fi
    chmod +x "$SCRIPT_DIR"/*.sh "$SCRIPT_DIR"/monitoring/*.sh 2>/dev/null || true
    ok "скрипт обновлён: $old → $(self_version)"
    SELF_BEHIND=0
    SELF_NEW="$SCRIPT_PATH"
}

# --- DeepSeek Harness (dsh): агент с веб-интерфейсом на моделях Strata / Basalt / PolyStrata -----
# github.com/deepseek-ai/deepseek-harness, пакет npm @deepseek-ai/dsh (нужен Node 24.22.3+: в Fedora — nodejs24).
# Модели подключаются отдельным слоем настроек (dsh --patch), свои настройки DSH скрипт не трогает.
# DSH перечитывает слой на ходу, поэтому модель, запущенная позже, появляется без перезапуска.
DSH_PREFIX="$HOME/.local/share/dsh-app"
DSH_JS="$DSH_PREFIX/lib/node_modules/@deepseek-ai/dsh/lib/bin.js"
DSH_RUN="$DSH_PREFIX/run-dsh"
DSH_LAYER="$HOME/.config/rtx_fedora/dsh-models.yml"

dsh_installed() { [[ -f $DSH_JS && -x $DSH_RUN ]]; }
dsh_version() {
    sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' "${DSH_JS%/lib/bin.js}/package.json" 2>/dev/null | head -n1
}

install_dsh() {
    step "DeepSeek Harness"
    # nodejs24 ставится рядом с другими версиями Node (команды node-24 и npm-24); bubblewrap — песочница для команд агента
    sudo dnf install -y nodejs24 nodejs24-npm bubblewrap
    if ! node-24 -e 'const [a, b, c] = process.versions.node.split(".").map(Number); process.exit(a == 24 && (b > 22 || (b == 22 && c >= 3)) ? 0 : 1)'; then
        die "нужен Node 24.22.3 или новее, а установлен $(node-24 --version). Обновите систему: sudo dnf upgrade nodejs24"
    fi

    # DSH и его модули вызывают просто «node» — даём им нужную версию, не меняя системную
    mkdir -p "$DSH_PREFIX/node-bin"
    ln -sfn "$(command -v node-24)" "$DSH_PREFIX/node-bin/node"
    echo "  Скачиваю @deepseek-ai/dsh@$DSH_VERSION (около 750 МБ на диске)…"
    PATH="$DSH_PREFIX/node-bin:$PATH" npm-24 install --prefix "$DSH_PREFIX" -g --no-fund --no-audit --no-update-notifier --loglevel=error \
        "@deepseek-ai/dsh@$DSH_VERSION"

    cat > "$DSH_RUN" <<EOF
#!/usr/bin/env bash
# Создан fedora-rtx5080-setup.sh: DeepSeek Harness на Node 24
export PATH="$DSH_PREFIX/node-bin:\$PATH"
exec node "$DSH_JS" "\$@"
EOF
    chmod +x "$DSH_RUN"
    # Команда dsh в терминале; чужую с таким же именем не заменяем
    if [[ ! -e $HOME/.local/bin/dsh && ! -L $HOME/.local/bin/dsh ]] \
        || [[ $(readlink "$HOME/.local/bin/dsh" 2>/dev/null) == "$DSH_RUN" ]]; then
        ln -sfn "$DSH_RUN" "$HOME/.local/bin/dsh"
    else
        warn "$HOME/.local/bin/dsh уже занят другой программой — не трогаю; DSH запускается пунктом $(num dsh_run)"
    fi
    ok "DeepSeek Harness $(dsh_version) установлен"
    local rc=0
    dsh_connect || rc=$?
    (( rc != 1 )) || echo "  Сейчас ни одна модель не запущена: она подключится сама, когда заработает"
    echo "  Запуск: пункт $(num dsh_run). Вместе с моделью: «$(num strata_run) $(num dsh_run)», «$(num basalt_run) $(num dsh_run)» или «$(num polystrata_run) $(num dsh_run)»"
    NOTES+=("DeepSeek Harness — предварительная версия: агент выполняет команды и меняет файлы. Держите его в отдельной папке ($DSH_WORKDIR).")
}

# Записывает в слой модели работающих Strata, Basalt и PolyStrata. Код 1 — ни одна не запущена, 2 — запущена, но
# не ответила (нужен ключ, модель ещё грузится); в обоих случаях слой не меняется.
# Печатает подключённые модели, если слой изменился или не задано quiet.
dsh_connect() {   # dsh_connect [quiet]
    local app port args=()
    for app in "${LLM_APPS[@]}"; do
        llm_use "$app"
        port="$(llm_running_port)"
        if [[ -n $port ]]; then args+=("$app" "$L_NAME" "$port"); fi
    done
    (( ${#args[@]} > 0 )) || return 1
    dsh_keys
    local profile=""
    if dshd_installed; then
        dshd_keys
        profile="$DSHD_PROFILE"
    fi
    python3 - "$DSH_LAYER" "$profile" "${1:-}" "${args[@]}" <<'PY'
import io, json, os, sys, urllib.error, urllib.request

path, profile, quiet, rest = sys.argv[1], sys.argv[2], sys.argv[3] == "quiet", sys.argv[4:]
rows, lines, default = [], [], None
for app, title, port in zip(rest[::3], rest[1::3], rest[2::3]):
    env = f"RTX_DSH_{app.upper()}_KEY"
    base = f"http://127.0.0.1:{port}/v1"
    req = urllib.request.Request(base + "/models", headers={"Authorization": "Bearer " + os.environ[env]})
    try:
        with urllib.request.urlopen(req, timeout=5) as r:
            data = json.load(r).get("data", [])
    except urllib.error.HTTPError as e:
        if not quiet:
            hint = f"нужен ключ: {app.upper()}_API_KEY=ключ перед запуском скрипта" if e.code in (401, 403) else f"ответ {e.code}"
            print(f"  ! {title} (порт {port}): {hint}")
        continue
    except (OSError, ValueError) as e:
        if not quiet:
            print(f"  ! {title} (порт {port}): не отвечает ({e})")
        continue
    models = []
    for m in data:
        arch = m.get("architecture") or {}
        ctx = int(m.get("context_length") or 0)
        # Модели картинок и повторные имена (alias) агенту не нужны
        status = m.get("status") or {}
        if ("text" not in arch.get("output_modalities", ["text"]) or m.get("alias_of") or ctx <= 0
                or (isinstance(status, dict) and status.get("value") == "failed")):
            continue
        # Ответ — не больше четверти контекста, иначе для разговора не останется места
        cap = max(4096, ctx // 4)
        out = int((m.get("limit") or {}).get("output") or 0)
        entry = {"id": m["id"], "contextWindow": ctx, "maxTokens": min(cap, out) if out > 0 else cap}
        if "image" in arch.get("input_modalities", []):
            entry["input"] = ["text", "image"]
        models.append(entry)
        lines.append(f"  ✔ {title}: {m['id']}, контекст {ctx // 1024}K")
        if ctx < 65536:
            how = ("поставьте max-context 65536 в её basalt_config.json" if app == "basalt"
                   else "в её папке выполните ./setup.sh --setup --context 65536")
            lines.append("  ! контекст меньше 64K: служебный текст DSH занимает заметную его часть, а автосжатие разговора\n"
                         f"    не включится. Увеличить: остановите {title} и {how}")
        default = default or {"provider": app, "model": m["id"]}
    if models:
        rows.append({"id": f"llm-rtx-{app}", "name": "@deepseek-ai/dsh-llm-pi-ai/provider",
                     "config": {"provider": app, "displayName": title, "apiKeyEnv": env,
                                "api": "openai-completions", "baseURL": base, "models": models}})
if not rows:
    sys.exit(2)
layer = [{"insert": rows}, {"id": "agent-default-model", "config": default}]
# JSON — это тоже YAML
text = ("# Создан fedora-rtx5080-setup.sh: модели работающих Strata / Basalt / PolyStrata для DeepSeek Harness.\n"
        "# Перезаписывается при подключении; свои настройки — в ~/.dsh/profiles/web/cordis.patch.yml\n"
        + json.dumps(layer, ensure_ascii=False, indent=2) + "\n")
try:
    old = open(path, encoding="utf-8").read()
except OSError:
    old = ""
if text != old:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path + ".tmp", "w", encoding="utf-8") as f:
        f.write(text)
    os.replace(path + ".tmp", path)


def connect_desktop():
    """Приложение не принимает --patch: правим его cordis.patch.yml. В этом же файле оно хранит настройки
    пользователя, поэтому меняем только свои строки (llm-rtx-*) и модель по умолчанию."""
    from ruamel.yaml import YAML
    from ruamel.yaml.comments import CommentedSeq
    yaml = YAML()
    yaml.preserve_quotes, yaml.width = True, 4096
    try:
        with open(profile, encoding="utf-8") as f:
            doc = yaml.load(f)
    except FileNotFoundError:
        doc = None
    if doc is None:
        doc = CommentedSeq()
    if not isinstance(doc, list):
        raise ValueError("ожидался список")

    def ours(row):
        return isinstance(row, dict) and str(row.get("id", "")).startswith("llm-rtx-")

    plain = lambda x: json.loads(json.dumps(x, default=str))
    found = [r for item in doc if isinstance(item, dict) for r in item.get("insert") or [] if ours(r)]
    changed = plain(found) != rows
    if changed:
        for i in range(len(doc) - 1, -1, -1):
            inserted = doc[i].get("insert") if isinstance(doc[i], dict) else None
            if not inserted or not any(ours(r) for r in inserted):
                continue
            for j in range(len(inserted) - 1, -1, -1):
                if ours(inserted[j]):
                    del inserted[j]
            if not inserted:
                del doc[i]
        doc.append({"insert": rows})
    # Модель, выбранную пользователем, не трогаем; свою меняем, только если она больше не работает
    chosen = [x for x in doc if isinstance(x, dict) and x.get("id") == "agent-default-model" and x.get("config")]
    if not chosen:
        doc.append({"id": "agent-default-model", "config": default})
        changed = True
    else:
        conf = chosen[-1]["config"]
        running = {(r["config"]["provider"], m["id"]) for r in rows for m in r["config"]["models"]}
        if (conf.get("provider") in ("strata", "basalt", "polystrata")
                and (conf.get("provider"), conf.get("model")) not in running):
            conf.update(default)
            changed = True
    if not changed:
        return False
    doc.fa.set_block_style()
    out = io.StringIO()
    yaml.dump(doc, out)
    os.makedirs(os.path.dirname(profile), mode=0o700, exist_ok=True)
    with open(profile + ".rtx-tmp", "w", encoding="utf-8") as f:
        f.write(out.getvalue())
    os.replace(profile + ".rtx-tmp", profile)
    return True


desktop = False
if profile:
    try:
        desktop = connect_desktop()
    except Exception as e:
        if not quiet:
            print(f"  ! приложение DeepSeek Harness: не удалось подключить модель, {profile} не изменён ({e})")
if text != old or desktop or not quiet:
    print("\n".join(lines))
PY
}

# Ключи серверов — через окружение, в файл не пишутся. Без ключа DSH не отправляет запрос, поэтому «local».
dsh_keys() {
    export RTX_DSH_STRATA_KEY="${STRATA_API_KEY:-local}" RTX_DSH_POLYSTRATA_KEY="${POLYSTRATA_API_KEY:-local}"
    RTX_DSH_BASALT_KEY="$(basalt_key)"; export RTX_DSH_BASALT_KEY="${RTX_DSH_BASALT_KEY:-local}"
}

# Перед запуском: слой, рабочая папка, порт (DSH_USE_PORT). Код 1 — запускать нельзя.
DSH_USE_PORT=""
dsh_prepare() {   # dsh_prepare [модель, которая запускается следом]
    if ! dsh_installed; then
        warn "DeepSeek Harness ещё не установлен — выберите пункт $(num dsh)"
        return 1
    fi
    if ! DSH_USE_PORT="$(L_PORT=$DSH_PORT; llm_free_port)"; then
        warn "нет свободного порта в диапазоне $DSH_PORT–$((DSH_PORT + 20))"
        return 1
    fi
    dsh_keys
    mkdir -p "$DSH_WORKDIR" "$(dirname "$DSH_LAYER")"
    local rc=0
    dsh_connect || rc=$?
    # Старый слой указывал бы на остановленный сервер
    (( rc == 0 )) || echo '[]' > "$DSH_LAYER"
    if (( rc == 1 )) && [[ -n ${1:-} ]]; then
        echo "  Модель подключится к DeepSeek Harness сама, когда загрузится"
    elif (( rc == 1 )); then
        echo "  Модель не запущена. Запустите её (пункт $(num strata_run), $(num basalt_run) или $(num polystrata_run), можно"
        echo "  в другом окне) — она подключится сама за несколько секунд после загрузки"
    fi
}

# Пока работает DSH: раз в 10 с смотрим, не появилась ли новая модель
DSH_WATCH_PID=""
dsh_watch() {
    (
        set +eE; trap - ERR EXIT INT
        while sleep 10 && kill -0 "$$" 2>/dev/null; do dsh_connect quiet; done
    ) &
    DSH_WATCH_PID=$!
}
dsh_watch_stop() {
    [[ -n $DSH_WATCH_PID ]] || return 0
    kill "$DSH_WATCH_PID" 2>/dev/null || true
    wait "$DSH_WATCH_PID" 2>/dev/null || true
    DSH_WATCH_PID=""
}

start_dsh() {
    step "Запуск DeepSeek Harness (Ctrl+C — остановить и вернуться в меню)"
    dsh_prepare || return 0
    [[ $DSH_USE_PORT == "$DSH_PORT" ]] || echo "  Порт $DSH_PORT занят — использую $DSH_USE_PORT"
    echo "  Рабочая папка: $DSH_WORKDIR. Открывайте ссылку целиком, вместе с token: без него DSH не пустит."
    echo
    dsh_watch
    trap ':' INT
    (cd "$DSH_WORKDIR" && exec "$DSH_RUN" --profile web --patch "$DSH_LAYER" --port "$DSH_USE_PORT") || true
    trap - INT
    dsh_watch_stop
    echo
    ok "DeepSeek Harness остановлен"
}

# В фоне — когда в этом же окне работает Strata, Basalt, PolyStrata или ComfyUI
DSH_BG_PID=""
start_dsh_bg() {   # start_dsh_bg [модель, которая запускается следом]
    local log="$HOME/.cache/dsh.log" i
    step "DeepSeek Harness запускается в фоне (лог: $log)"
    dsh_prepare "${1:-}" || return 0
    mkdir -p "$(dirname "$log")"
    (cd "$DSH_WORKDIR" && exec "$DSH_RUN" --profile web --patch "$DSH_LAYER" --port "$DSH_USE_PORT") >"$log" 2>&1 &
    DSH_BG_PID=$!
    for (( i = 0; i < 30; i++ )); do
        if grep -q 'http://' "$log" 2>/dev/null || ! kill -0 "$DSH_BG_PID" 2>/dev/null; then break; fi
        sleep 1
    done
    if kill -0 "$DSH_BG_PID" 2>/dev/null; then
        sed -n 's/^dsh web: /  /p' "$log"
        ok "DeepSeek Harness работает в фоне; остановится вместе с основным сервером"
        dsh_watch
    else
        warn "DeepSeek Harness не запустился:"; tail -n 8 "$log" >&2 || true
        DSH_BG_PID=""
    fi
}
stop_dsh_bg() {
    dsh_watch_stop
    [[ -n $DSH_BG_PID ]] || return 0
    kill "$DSH_BG_PID" 2>/dev/null || true
    wait "$DSH_BG_PID" 2>/dev/null || true
    DSH_BG_PID=""
    ok "DeepSeek Harness остановлен"
}

# --- Кулер Ocypus Iota A62: температура процессора или видеокарты на дисплее ------
# Драйвер — один файл на Python без зависимостей: github.com/DerKyberTakt/ocypus-a62-linux (MIT).
# Проект для A40 (moyunkz/ocypus-a40-digital-linux) здесь не подходит: у A62 тот же USB-код, но в пакете
# нужны байты включения дисплея (0xFF 0xFF), и цифры стоят на другом месте.
# Версия закреплена по коммиту и SHA-256: служба работает от root, подмена файла не пройдёт.
COOLER_BIN=/usr/local/bin/ocypus-a62
COOLER_CONF=/etc/ocypus-a62/config.toml
COOLER_GPU_BIN=/usr/local/bin/ocypus-a62-gpu
COOLER_UNIT_FILE=/etc/systemd/system/ocypus-a62.service

# Что сейчас показывает служба: cpu, gpu или пусто (не установлена)
cooler_source() {
    [[ -r $COOLER_UNIT_FILE ]] || return 0
    if grep -q "^ExecStart=$COOLER_GPU_BIN " "$COOLER_UNIT_FILE"; then echo gpu; else echo cpu; fi
}

# Температура видеокарты. Драйвер NVIDIA не даёт датчик в /sys/class/hwmon, откуда читает ocypus-a62, поэтому здесь
# тот же драйвер дисплея, но с датчиком из NVML (библиотека драйвера, на которой работает и nvidia-smi).
cooler_install_gpu_bin() {
    local tmp
    tmp="$(mktemp)"
    cat > "$tmp" <<'PY'
#!/usr/bin/python3 -IS
# Создан fedora-rtx5080-setup.sh: ocypus-a62 с температурой видеокарты NVIDIA вместо процессора
import ctypes
import sys
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader

sys.dont_write_bytecode = True
loader = SourceFileLoader("ocypus_a62", "/usr/local/bin/ocypus-a62")
drv = module_from_spec(spec_from_loader("ocypus_a62", loader))
loader.exec_module(drv)


class GpuSensor(drv.Sensor):
    """Температура первой видеокарты NVIDIA, °C."""

    __slots__ = ("nvml", "card")

    def _locate(self):
        try:
            self.nvml = ctypes.CDLL("libnvidia-ml.so.1")
        except OSError as exc:
            self._fail(f"нет библиотеки драйвера NVIDIA ({exc})")
        self.card = ctypes.c_void_p()
        rc = self.nvml.nvmlInit_v2()
        if rc == 0:
            rc = self.nvml.nvmlDeviceGetHandleByIndex_v2(ctypes.c_uint(0), ctypes.byref(self.card))
        if rc != 0:
            self._fail(f"драйвер NVIDIA не отвечает (NVML {rc})")
        name = ctypes.create_string_buffer(96)
        self.nvml.nvmlDeviceGetName(self.card, name, ctypes.c_uint(len(name)))
        self.description = f"GPU {name.value.decode(errors='replace')}"

    def read_celsius(self):
        value = ctypes.c_uint()
        rc = self.nvml.nvmlDeviceGetTemperature(self.card, ctypes.c_int(0), ctypes.byref(value))
        if rc != 0:
            self._fail(f"видеокарта не отдала температуру (NVML {rc})")
        return float(value.value)

    @staticmethod
    def _fail(msg):
        # Выходим, а не ждём: systemd перезапустит службу и заново откроет ей доступ к /dev/nvidia*
        drv.die(msg, 1)


drv.Sensor = GpuSensor
sys.exit(drv.main())
PY
    sudo install -m 755 "$tmp" "$COOLER_GPU_BIN"
    rm -f "$tmp"
    sudo restorecon "$COOLER_GPU_BIN" 2>/dev/null || true
}

# Подключён ли дисплей кулера по USB (определяется как «SEMICO USB Gaming Keyboard»)
cooler_connected() {
    local d
    for d in /sys/bus/usb/devices/*; do
        if [[ -r $d/idVendor && -r $d/idProduct ]] \
            && [[ $(< "$d/idVendor") == 1a2c && $(< "$d/idProduct") == 434d ]]; then
            return 0
        fi
    done
    return 1
}

# Датчик температуры процессора: «k10temp» (AMD) или «coretemp» (Intel); пусто — не найден
cooler_sensor() {
    local f name
    for f in /sys/class/hwmon/hwmon*/name; do
        [[ -r $f ]] || continue
        name="$(< "$f")"
        if [[ $name == k10temp || $name == coretemp ]]; then echo "$name"; return 0; fi
    done
    return 0
}

cooler_state() {
    if systemctl is-active -q ocypus-a62.service 2>/dev/null; then echo "работает"; else echo "остановлено"; fi
}

install_cooler() {   # install_cooler cpu|gpu
    local source=$1 tmp sensor label method connected=0 before what=процессора title="CPU temperature" bin=$COOLER_BIN devices="" blank=""
    if [[ $source == gpu ]]; then
        what=видеокарты; title="GPU temperature"; bin=$COOLER_GPU_BIN
        # Имена из /proc/devices; nvidia* — это /dev/nvidia0 и /dev/nvidiactl
        devices=$'\nDeviceAllow=char-nvidia* rw'
        # Если видеокарта перестала отвечать — погасить дисплей, а не оставлять на нём старую цифру
        blank=$'\n'"ExecStopPost=-$COOLER_BIN -c $COOLER_CONF blank"
    fi
    step "Ocypus Iota A62: температура $what на дисплее"
    before="$(cooler_source)"
    if [[ $source == gpu ]] && ! nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader >/dev/null 2>&1; then
        die "драйвер NVIDIA не отвечает (nvidia-smi). Сначала установите его: пункт $(num nvidia), затем перезагрузка"
    fi

    sensor="$(cooler_sensor)"
    if [[ -z $sensor ]]; then
        # Модуль обычно загружается сам; лишний для этого процессора просто не загрузится
        sudo modprobe k10temp 2>/dev/null || true
        sudo modprobe coretemp 2>/dev/null || true
        sensor="$(cooler_sensor)"
    fi
    case $sensor in
        k10temp)  label="Tctl" ;;
        coretemp) label="Package id 0" ;;
        *) [[ $source == gpu ]] || die "не найден датчик температуры процессора (k10temp у AMD, coretemp у Intel). Проверьте: cat /sys/class/hwmon/hwmon*/name" ;;
    esac
    if [[ $source == gpu ]]; then
        ok "датчик: $(nvidia-smi --query-gpu=name,temperature.gpu --format=csv,noheader | head -n1) °C"
    else
        ok "датчик: $sensor ($label)"
    fi

    if ! echo "$COOLER_SHA256  $COOLER_BIN" | sha256sum -c --status 2>/dev/null; then
        tmp="$(mktemp)"
        curl -fsSL "https://raw.githubusercontent.com/${COOLER_REPO}/${COOLER_REF}/ocypus-a62.py" -o "$tmp"
        if ! echo "$COOLER_SHA256  $tmp" | sha256sum -c --status; then
            rm -f "$tmp"
            die "контрольная сумма драйвера не совпала — не устанавливаю (ожидалась $COOLER_SHA256)"
        fi
        sudo install -m 755 "$tmp" "$COOLER_BIN"
        rm -f "$tmp"
        sudo restorecon "$COOLER_BIN" 2>/dev/null || true
    fi
    [[ $source == cpu ]] || cooler_install_gpu_bin
    ok "драйвер: $bin"

    # Способ отправки, подобранный раньше, при переключении сохраняется
    method=$COOLER_METHOD
    [[ -n $method ]] || method="$(sed -n 's/^method *= *"\([a-z]*\)".*/\1/p' "$COOLER_CONF" 2>/dev/null | head -n1 || true)"
    sudo mkdir -p "$(dirname "$COOLER_CONF")"
    sudo tee "$COOLER_CONF" >/dev/null <<EOF
# Дисплей Ocypus Iota A62. После изменения: sudo systemctl restart ocypus-a62
interval = 2.0          # как часто обновлять, секунды
unit = "c"              # °C
method = "${method:-feature}"     # feature; если дисплей не загорается — output
blank_on_exit = true    # гасить дисплей при остановке службы

# Датчик процессора (видеокарту читает ocypus-a62-gpu, ему этот раздел не нужен)
[sensor]
hwmon = "${sensor:-k10temp}"
label = "${label:-Tctl}"
EOF

    # Служба системная: дисплей работает и до входа в систему. Из прав — только устройства hidraw (и видеокарта, если показываем её).
    sudo tee "$COOLER_UNIT_FILE" >/dev/null <<EOF
[Unit]
Description=Ocypus Iota A62: $title on the cooler display

[Service]
ExecStart=$bin -c $COOLER_CONF run$blank
Restart=always
RestartSec=5
Nice=10
NoNewPrivileges=yes
CapabilityBoundingSet=
DevicePolicy=closed
DeviceAllow=char-hidraw rw$devices
PrivateNetwork=yes
PrivateTmp=yes
ProtectSystem=strict
ProtectHome=yes
ProtectKernelModules=yes
ProtectKernelTunables=yes
ProtectControlGroups=yes

[Install]
WantedBy=multi-user.target
EOF
    sudo systemctl daemon-reload

    if systemctl is-active -q ocypus-lcd.service 2>/dev/null; then
        warn "работает ocypus-lcd.service (драйвер для A40) — он пишет в тот же дисплей. Отключить: sudo systemctl disable --now ocypus-lcd"
    fi

    if cooler_connected; then
        connected=1
        ok "дисплей найден (USB 1a2c:434d)"
        # Проверка до запуска службы, чтобы они не писали в дисплей одновременно
        sudo systemctl stop ocypus-a62.service 2>/dev/null || true
        if [[ -n $before && $before != "$source" ]]; then
            echo "  Переключаю дисплей на температуру $what"
        else
            echo "  Проверка: на кулере по очереди появятся 12, 34 и температура $what"
            sudo "$bin" -c "$COOLER_CONF" test --hold 3 \
                || warn "проверка не прошла — сообщение выше"
        fi
    else
        warn "дисплей не найден по USB (1a2c:434d). Подключите кабель кулера к разъёму USB 2.0 на плате (F_USB) при выключенном компьютере."
        echo "  Служба всё равно включена: температура появится сама, когда дисплей будет подключён"
    fi

    sudo systemctl enable -q ocypus-a62.service
    sudo systemctl restart ocypus-a62.service
    sleep 2
    if systemctl is-active -q ocypus-a62.service; then
        ok "служба работает: температура $what, °C; так будет и после перезагрузки"
    else
        warn "служба не запустилась — последние строки журнала:"
        sudo journalctl -u ocypus-a62.service -n 15 --no-pager || true
        return 0
    fi
    if (( connected == 1 )); then
        echo "  Дисплей пустой или цифры неверные — другой способ отправки: COOLER_METHOD=output $0 $(num "$([[ $source == gpu ]] && echo cooler_gpu || echo cooler)")"
    fi
    if [[ $source == gpu ]]; then echo "  Вернуть температуру процессора: пункт $(num cooler)"
    else echo "  Показывать температуру видеокарты: пункт $(num cooler_gpu)"; fi
    echo "  Выключить: sudo systemctl disable --now ocypus-a62 · журнал: journalctl -u ocypus-a62"
    NOTES+=("Ocypus A62: температура $what на дисплее, настройки — $COOLER_CONF.")
}

# --- DeepSeek Harness: приложение для рабочего стола ---------------------------
# Официальный AppImage (apps/desktop в github.com/deepseek-ai/deepseek-harness). Адрес и контрольная сумма — из того же
# списка обновлений на сервере DeepSeek, которым пользуется само приложение. Node и пункт dsh ему не нужны: всё внутри.
# Модели — в его профиле (dsh_connect), ключи — в ~/.dsh/.env: из меню приложение запускается без переменных скрипта.
DSHD_FEED="https://download.deepseek.com/dsh-desk/feeds/linux-x64/stable-linux.yml"
# Сервер DeepSeek иногда отвечает ошибкой 522. Если список версий недоступен, берётся эта проверенная версия.
DSHD_PIN_VERSION=0.4.0-rc.2
DSHD_PIN_URL="https://download.deepseek.com/dsh-desk/bin/linux-x64/stable/deepseek-harness-0.4.0-rc.2-linux-x86_64.AppImage"
DSHD_PIN_SUM="F5flwYC15FCMQ5JKpwC0rIMDas52Au9C+iBeHpuIO+fmNIvM4T8dxxYmsdwJcmSxhuhbRaXczb/ZQcXKES6JZw=="
DSHD_LATEST="https://download.deepseek.com/desktop/dsh-latest-linux-x64.AppImage"   # тот же файл по постоянному адресу
# Другие узлы той же сети доставки (Гонконг, Сингапур, Европа): из России ближайший узел может отвечать 522.
# Сертификат сервера и контрольная сумма проверяются как обычно.
DSHD_NODES=(43.132.84.153 43.152.43.115 43.168.100.63)
DSHD_RETRY_WAIT=5
DSHD_FILE="${DSHD_FILE:-}"   # скачанный вручную AppImage; пусто — поискать в «Загрузках»
DSHD_APP="$HOME/Applications/DeepSeek-Harness.AppImage"
DSHD_HOME="$HOME/.dsh"
DSHD_PROFILE="$DSHD_HOME/profiles/desktop/cordis.patch.yml"

dshd_installed() { [[ -x $DSHD_APP ]]; }
# Имя процесса в Linux обрезается до 15 символов
dshd_running() { pgrep -u "$(id -u)" -x deepseek-harnes >/dev/null 2>&1; }

# SHA-512 файла в base64, как в списке обновлений
dshd_sha512() {
    python3 -c 'import base64, hashlib, sys
with open(sys.argv[1], "rb") as f:
    print(base64.b64encode(hashlib.file_digest(f, "sha512").digest()).decode())' "$1"
}

# Скачанный вручную файл с нужной суммой → DSHD_FOUND
DSHD_FOUND=""
dshd_find_file() {   # dshd_find_file сумма
    local d f dirs=("$HOME/Downloads" "$HOME/Загрузки" "$HOME")
    DSHD_FOUND=""
    d="$(xdg-user-dir DOWNLOAD 2>/dev/null || true)"
    [[ -z $d ]] || dirs=("$d" "${dirs[@]}")
    for d in "${dirs[@]}"; do
        for f in "$DSHD_FILE" "$d"/deepseek-harness-*.AppImage "$d"/dsh-latest-linux-x64*.AppImage; do
            [[ -f $f ]] || continue
            if [[ $(dshd_sha512 "$f") == "$1" ]]; then DSHD_FOUND=$f; return 0; fi
        done
    done
    return 1
}

# Скачать файл с нужной контрольной суммой: dshd_fetch файл сумма адрес. Скачанная часть не теряется.
# Сначала два обычных адреса, затем тот же файл через другие узлы сети доставки.
dshd_fetch() {
    local part=$1 sum=$2 url=$3 node i=0 total=$(( ${#DSHD_NODES[@]} + 2 )) from opts
    for node in "" "" "${DSHD_NODES[@]}"; do
        i=$((i + 1)); from=$url; opts=()
        (( i != 2 )) || from=$DSHD_LATEST
        if [[ -n $node ]]; then
            echo "  Пробую другой узел сети доставки: $node"
            opts=(--resolve "download.deepseek.com:443:$node")
        fi
        if [[ -s $part && $(dshd_sha512 "$part") == "$sum" ]]; then return 0; fi
        if curl -fL -C - ${opts[@]+"${opts[@]}"} --connect-timeout 20 --speed-limit 1000 --speed-time 60 --progress-bar -o "$part" "$from"; then
            if [[ $(dshd_sha512 "$part") == "$sum" ]]; then return 0; fi
            warn "контрольная сумма не совпала — скачиваю заново"
            rm -f "$part"
        fi
        if (( i < total )); then
            echo "  Сервер DeepSeek не отдал файл, попытка $((i + 1)) из $total через $DSHD_RETRY_WAIT с…"
            sleep "$DSHD_RETRY_WAIT"
        fi
    done
    return 1
}

# Ключи серверов для приложения. Заданный раньше ключ заглушкой «local» не затираем.
dshd_keys() {
    dsh_keys
    python3 - "$DSHD_HOME/.env" <<'PY'
import os, sys

path = sys.argv[1]
try:
    with open(path, encoding="utf-8") as f:
        old = f.read()
except FileNotFoundError:
    old = ""
lines = old.splitlines()
for app in ("STRATA", "BASALT", "POLYSTRATA"):
    name = f"RTX_DSH_{app}_KEY"
    value = os.environ[name]
    at = [i for i, line in enumerate(lines) if line.startswith(name + "=")]
    row = f"{name}='{value}'"
    if not at:
        lines.append(row)
    elif value != "local":
        lines[at[-1]] = row
text = "\n".join(lines) + "\n"
if text != old:
    os.makedirs(os.path.dirname(path), mode=0o700, exist_ok=True)
    fd = os.open(path + ".rtx-tmp", os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(text)
    os.replace(path + ".rtx-tmp", path)
PY
}

# Ярлык и иконка — те же файлы, что создаёт приложение при запуске (с его меткой), поэтому второго ярлыка не будет
dshd_shortcut() {
    local data="$HOME/.local/share" icon="deepseek-harness" tmp png
    local entry="$data/applications/deepseek-harness.desktop"
    mkdir -p "$data/applications" "$data/pixmaps"
    if [[ -e $entry ]] && ! grep -qx 'X-DeepSeek-Harness-Managed=true' "$entry"; then
        return 0   # ярлык изменён пользователем
    fi
    tmp="$(mktemp -d)"
    if (cd "$tmp" && "$DSHD_APP" --appimage-extract 'usr/share/icons/*' >/dev/null 2>&1); then
        png="$(find "$tmp/squashfs-root" -type f -name 'deepseek-harness.png' 2>/dev/null | head -n1)"
        if [[ -n $png ]]; then
            install -m 644 "$png" "$data/pixmaps/deepseek-harness.png"
            icon="$data/pixmaps/deepseek-harness.png"
        fi
    fi
    rm -rf "$tmp"
    cat > "$entry" <<EOF
[Desktop Entry]
Name=DeepSeek Harness
Exec=/usr/bin/env -- "$DSHD_APP" %u
X-DeepSeek-Harness-Managed=true
Terminal=false
Type=Application
Icon=$icon
StartupWMClass=deepseek-harness
Comment=AI-агент на локальных моделях
MimeType=x-scheme-handler/dsh;
Categories=Development;
EOF
    update-desktop-database "$data/applications" 2>/dev/null || true
}

install_dsh_desktop() {
    step "DeepSeek Harness: приложение → $DSHD_APP"
    # AppImage требует FUSE; bubblewrap — песочница для команд агента (без неё он их не выполнит);
    # ruamel-yaml правит настройки приложения, не теряя чужих строк
    sudo dnf install -y fuse fuse-libs bubblewrap python3-ruamel-yaml desktop-file-utils

    local feed="" version url sum part i
    for i in 1 2 3; do
        if feed="$(trap - ERR; curl -fsSL --connect-timeout 15 --max-time 40 "$DSHD_FEED")"; then break; fi
        feed=""
        if (( i < 3 )); then
            echo "  Сервер DeepSeek не ответил, повторяю через $DSHD_RETRY_WAIT с…"
            sleep "$DSHD_RETRY_WAIT"
        fi
    done
    version="$(sed -n 's/^version: *//p' <<<"$feed" | head -n1)"
    url="$(grep -oE 'https://download\.deepseek\.com/[^[:space:]]+\.AppImage' <<<"$feed" | head -n1 || true)"
    sum="$(grep -oE '[A-Za-z0-9+/]{86}==' <<<"$feed" | head -n1 || true)"
    if [[ -z $version || -z $url || -z $sum ]]; then
        if dshd_installed; then
            warn "сервер DeepSeek не отдал список версий — оставляю установленную, обновить можно позже"
            version=""
        else
            warn "сервер DeepSeek не отдал список версий — ставлю проверенную $DSHD_PIN_VERSION"
            version=$DSHD_PIN_VERSION; url=$DSHD_PIN_URL; sum=$DSHD_PIN_SUM
        fi
    fi

    if [[ -z $version ]]; then
        :   # обновить не удалось, остальное ниже всё равно нужно
    elif dshd_installed && [[ $(dshd_sha512 "$DSHD_APP") == "$sum" ]]; then
        ok "Уже последняя версия: $version"
    else
        mkdir -p "$(dirname "$DSHD_APP")"
        part="$DSHD_APP.$(tr -dc 'A-Za-z0-9' <<<"$sum" | cut -c1-10).part"   # сумма в имени: часть другой версии не продолжится
        if dshd_find_file "$sum"; then
            echo "  Версия $version: беру скачанный файл $DSHD_FOUND"
            cp -f "$DSHD_FOUND" "$part"
        else
            echo "  Версия $version (около 400 МБ): $url"
        fi
        if ! dshd_fetch "$part" "$sum" "$url"; then
            echo
            echo "  Сервер DeepSeek не отдаёт файл в вашу сеть. Скачайте его в браузере через VPN или на другом компьютере:"
            echo "    $url"
            echo "  Положите в папку «Загрузки» (имя не меняйте) и снова запустите пункт $(num dsh_desktop): скрипт найдёт файл и проверит его."
            echo "  Веб-версия качается с другого сервера: пункты $(num dsh) и $(num dsh_run)."
            die "приложение DeepSeek Harness не скачалось"
        fi
        chmod +x "$part"
        mv -f "$part" "$DSHD_APP"
        rm -f "$DSHD_APP.part" "$DSHD_APP".*.part
        ok "DeepSeek Harness $version установлен"
        if dshd_running; then
            warn "приложение сейчас открыто в старой версии — закройте его полностью (значок в трее → выход) и откройте снова"
        fi
    fi
    dshd_shortcut
    dshd_keys

    local rc=0
    dsh_connect || rc=$?
    (( rc != 1 )) || echo "  Сейчас ни одна модель не запущена: она подключится, когда вы запустите её пунктом $(num strata_run), $(num basalt_run) или $(num polystrata_run)"
    echo "  Открыть: меню приложений → DeepSeek Harness"
    if (( rc != 0 )); then
        echo "  Если приложение открыто раньше модели и просит войти: Add API Key → Set up later"
    fi
    NOTES+=("DeepSeek Harness (приложение): откройте из меню приложений. Агент выполняет команды и меняет файлы — выбирайте для него отдельную папку.")
}

# --- Пункты меню ---------------------------------------------------------------
# Порядок в меню (номер = позиция + 1)
MENU=(rpmfusion nvidia power_limit comfyui comfy_local comfy_lan llama lmstudio ollama ollama_toggle monitoring monitoring_start monitoring_stop swap_add swap_remove deb_install cutmovie_check cutmovie cutmovie_deps cutmovie_updates cutmovie_update cutmovie_run strata strata_run basalt basalt_run basalt_model polystrata polystrata_run cooler cooler_gpu dsh dsh_run dsh_desktop self_update)
# Порядок выполнения выбранного (swap сначала удаляется, потом создаётся)
RUN_ORDER=(rpmfusion nvidia power_limit comfyui llama lmstudio ollama ollama_toggle monitoring monitoring_start monitoring_stop swap_remove swap_add deb_install cutmovie_check cutmovie cutmovie_deps cutmovie_updates cutmovie_update strata basalt basalt_model polystrata cooler cooler_gpu dsh dsh_desktop)
MENU_ALL=$(( ${#MENU[@]} + 1 ))   # 36 — всё по умолчанию
MENU_EXIT=0

# Номер пункта меню по имени: «пункт $(num cutmovie)» не ломается, когда пункты добавляются
num() {
    local i
    for i in "${!MENU[@]}"; do
        if [[ ${MENU[i]} == "$1" ]]; then echo $((i + 1)); return 0; fi
    done
    echo "?"
}

step_title() {
    case $1 in
        rpmfusion)   echo "RPM Fusion + обновление системы" ;;
        nvidia)      echo "Драйвер NVIDIA (akmods, CUDA, suspend/resume)" ;;
        power_limit) echo "Power limit GPU ${POWER_LIMIT_W} Вт — применить сейчас и при каждой загрузке" ;;
        comfyui)     echo "ComfyUI → $DOCS_DIR/ComfyUI" ;;
        comfy_local)
            if step_installed comfyui; then
                echo "▶ Запустить ComfyUI локально — Manager со всеми правами ($COMFY_URL)"
            else
                echo "▶ Запустить ComfyUI локально — сначала установите (пункт 4)"
            fi ;;
        comfy_lan)
            if step_installed comfyui; then
                local ip; ip="$(lan_ips | head -n1)"
                echo "▶ Запустить ComfyUI для локальной сети (http://${ip:-<IP>}:${COMFY_PORT}) — Manager без Git URL и pip"
            else
                echo "▶ Запустить ComfyUI для локальной сети — сначала установите (пункт 4)"
            fi ;;
        llama)       echo "llama.cpp (CUDA, запасной вариант — Vulkan)" ;;
        lmstudio)    echo "LM Studio (AppImage)" ;;
        ollama)
            if command -v ollama >/dev/null 2>&1; then
                echo "Ollama — установить / обновить, показать адрес ($(ollama_state))"
            else
                echo "Ollama — установить и показать адрес"
            fi ;;
        ollama_toggle)
            if ! command -v ollama >/dev/null 2>&1; then
                echo "Ollama: запустить / остановить — сначала установите (пункт $(num ollama))"
            elif systemctl is-active -q ollama.service 2>/dev/null; then
                echo "Ollama: остановить (сейчас $(ollama_state))"
            else
                echo "Ollama: запустить с автозапуском (сейчас остановлена)"
            fi ;;
        monitoring)  echo "Мониторинг: установить / обновить VictoriaMetrics + Grafana" ;;
        monitoring_start)
            if monitoring_installed; then
                echo "Мониторинг: запустить в фоне и включить автозапуск (сейчас: $(monitoring_state))"
            else
                echo "Мониторинг: запустить в фоне — сначала установите (пункт $(num monitoring))"
            fi ;;
        monitoring_stop)  echo "Мониторинг: остановить и убрать из автозапуска" ;;
        swap_add)    echo "Swap-файл: создать / изменить размер ($SWAP_FILE)" ;;
        swap_remove) echo "Swap: удалить (сейчас: $(swap_summary))" ;;
        deb_install) echo "Установить .deb-пакет (выбор файла; Ubuntu-контейнер или конвертация в rpm)" ;;
        cutmovie_check)   echo "Cut Movie: проверить, каких пакетов не хватает" ;;
        cutmovie)         echo "Cut Movie: установить (разбор и нарезка видео с дрона) → $CUTMOVIE_DIR" ;;
        cutmovie_deps)    echo "Cut Movie: установить все нужные пакеты — и нейросети CLIP, YOLO, Ollama + $CUTMOVIE_VLM_MODEL (~11 ГБ)" ;;
        cutmovie_updates)
            if [[ -d $CUTMOVIE_DIR/.git ]]; then
                echo "Cut Movie: проверить обновления на GitHub (сейчас: $(cm_version))"
            else
                echo "Cut Movie: проверить обновления на GitHub — сначала установите (пункт $(num cutmovie))"
            fi ;;
        cutmovie_update)  echo "Cut Movie: установить обновления" ;;
        cutmovie_run)
            if step_installed cutmovie; then
                echo "▶ Запустить Cut Movie — ссылки для этого компьютера и для сети (порт $(cutmovie_port)+)"
            else
                echo "▶ Запустить Cut Movie — сначала установите (пункт $(num cutmovie))"
            fi ;;
        strata)           echo "Strata — Qwen3.8-Flash-Next 125B на видеокарте (модель 70–120 ГБ) → $STRATA_DIR" ;;
        strata_run)
            if step_installed strata; then
                echo "▶ Запустить Strata — внутренний и внешний адрес для локальной сети (порт ${STRATA_PORT}+)"
            else
                echo "▶ Запустить Strata — сначала установите (пункт $(num strata))"
            fi ;;
        basalt)
            if [[ -f $BASALT_DIR/app/.release ]]; then
                local ver; ver="$(basalt_version)"
                echo "Basalt — установить / обновить (сейчас ${ver##* })"
            else
                echo "Basalt — модели Qwen4, Gemma 4, Mistral 5, Muse, Inkling, Qwen3.8-Flash-Next (13–82 ГБ) → $BASALT_DIR"
            fi ;;
        basalt_run)
            if step_installed basalt; then
                echo "▶ Запустить Basalt — внутренний и внешний адрес для локальной сети (порт ${BASALT_PORT}+)"
            else
                echo "▶ Запустить Basalt — сначала установите (пункт $(num basalt))"
            fi ;;
        basalt_model)
            if step_installed basalt; then
                echo "Basalt: скачать ещё одну модель (есть: $(basalt_models | paste -sd ' ' -))"
            else
                echo "Basalt: скачать ещё одну модель — сначала установите (пункт $(num basalt))"
            fi ;;
        polystrata)
            if [[ -d $POLYSTRATA_DIR/.git ]]; then
                llm_use polystrata
                echo "PolyStrata — установить / обновить до последнего релиза (сейчас $(llm_version)); Qwen4, GLM 5.3, DeepSeek V4 …"
            else
                echo "PolyStrata — модели Qwen4, GLM 5.3, DeepSeek V4, Qwen3.6, Gemma 4 … (11–181 ГБ) → $POLYSTRATA_DIR"
            fi ;;
        polystrata_run)
            if step_installed polystrata; then
                echo "▶ Запустить PolyStrata — внутренний и внешний адрес для локальной сети (порт ${POLYSTRATA_PORT}+)"
            else
                echo "▶ Запустить PolyStrata — сначала установите (пункт $(num polystrata))"
            fi ;;
        cooler)
            if step_installed cooler; then
                echo "Кулер Ocypus Iota A62: температура процессора на дисплее (сейчас $(cooler_state))"
            else
                echo "Кулер Ocypus Iota A62: показывать температуру процессора"
            fi ;;
        cooler_gpu)
            if step_installed cooler_gpu; then
                echo "Кулер Ocypus Iota A62: температура видеокарты на дисплее (сейчас $(cooler_state))"
            else
                echo "Кулер Ocypus Iota A62: показывать температуру видеокарты"
            fi ;;
        dsh)
            if dsh_installed; then
                echo "DeepSeek Harness — обновить и подключить модели Strata / Basalt / PolyStrata (сейчас $(dsh_version))"
            else
                echo "DeepSeek Harness — агент с веб-интерфейсом на моделях Strata / Basalt / PolyStrata: установить"
            fi ;;
        dsh_run)
            if dsh_installed; then
                echo "▶ Запустить DeepSeek Harness с моделью Strata / Basalt / PolyStrata (порт ${DSH_PORT}+)"
            else
                echo "▶ Запустить DeepSeek Harness — сначала установите (пункт $(num dsh))"
            fi ;;
        dsh_desktop)
            if dshd_installed; then
                echo "DeepSeek Harness, приложение для рабочего стола — обновить и подключить модели"
            else
                echo "DeepSeek Harness, приложение для рабочего стола (своё окно, ярлык в меню): установить"
            fi ;;
        self_update)
            if self_is_clone; then
                if [[ -n $SELF_BEHIND && $SELF_BEHIND != 0 ]]; then
                    echo "${c_yellow}Обновить этот скрипт с GitHub — есть новая версия (изменений: $SELF_BEHIND)${c_reset}"
                else
                    echo "Обновить этот скрипт с GitHub (сейчас: $(self_version))"
                fi
            else
                echo "Обновить этот скрипт с GitHub (скопирован файлом — скачать в $SCRIPT_HOME)"
            fi ;;
    esac
}

step_installed() {
    case $1 in
        rpmfusion)   rpm -q rpmfusion-nonfree-release ;;
        nvidia)      rpm -q akmod-nvidia ;;
        power_limit) systemctl is-enabled nvidia-power-limit.service ;;
        comfyui)     [[ -x $DOCS_DIR/ComfyUI/venv/bin/python ]] ;;
        llama)       [[ -x $HOME/.local/bin/llama-server ]] ;;
        lmstudio)    [[ -x $HOME/Applications/LM-Studio.AppImage ]] ;;
        ollama)      command -v ollama ;;
        monitoring)  monitoring_installed ;;
        swap_add)    swap_active "$SWAP_FILE" ;;
        cutmovie)    [[ -x $CUTMOVIE_DIR/.venv/bin/uvicorn && -x $CUTMOVIE_LAUNCHER ]] ;;
        strata)      llm_installed strata ;;
        basalt)      basalt_installed ;;
        polystrata)  llm_installed polystrata ;;
        cooler)      [[ $(cooler_source) == cpu ]] && systemctl is-enabled ocypus-a62.service ;;
        cooler_gpu)  [[ $(cooler_source) == gpu ]] && systemctl is-enabled ocypus-a62.service ;;
        dsh)         dsh_installed ;;
        dsh_desktop) dshd_installed ;;
        cutmovie_deps) cm_has_modules torch open_clip ultralytics && command -v ollama ;;
        *)           false ;;
    esac >/dev/null 2>&1
}

# Пункты-действия: у них нет состояния «установлено»
step_is_action() {
    case $1 in
        comfy_local|comfy_lan|swap_remove|deb_install|monitoring_start|monitoring_stop|ollama_toggle) return 0 ;;
        cutmovie_check|cutmovie_updates|cutmovie_update|cutmovie_run|strata_run|basalt_run|basalt_model|polystrata_run|dsh_run|self_update) return 0 ;;
    esac
    return 1
}

# Пункты только для чтения: без подтверждения
step_is_check() { [[ $1 == cutmovie_check || $1 == cutmovie_updates ]]; }

# Пункты, которым не нужен sudo
step_no_sudo() { [[ $1 == cutmovie_check || $1 == cutmovie_updates || $1 == cutmovie_update || $1 == basalt_model ]]; }

# Желаемый порт Cut Movie (из его настроек, иначе CUTMOVIE_PORT)
cutmovie_port() {
    local p=""
    [[ -r $CUTMOVIE_CONF ]] && p="$(sed -n 's/^CUTMOVIE_PORT=\([0-9]*\).*/\1/p' "$CUTMOVIE_CONF" | tail -n1)"
    echo "${p:-$CUTMOVIE_PORT}"
}

# Входит ли пункт в «всё» (по переменным INSTALL_*)
step_default() {
    local var="INSTALL_${1^^}"
    [[ ${!var:-0} == 1 ]]
}

run_step() {
    case $1 in
        rpmfusion)   install_rpmfusion ;;
        nvidia)      install_nvidia ;;
        power_limit) install_power_limit ;;
        comfyui)     install_comfyui ;;
        llama)       install_llama ;;
        lmstudio)    install_lmstudio ;;
        ollama)      install_ollama ;;
        monitoring)  install_monitoring ;;
        monitoring_start) monitoring_ctl start ;;
        ollama_toggle)    ollama_toggle ;;
        monitoring_stop)  monitoring_ctl stop ;;
        swap_add)    install_swap ;;
        swap_remove) remove_swap ;;
        deb_install) install_deb ;;
        cutmovie)    install_cutmovie ;;
        cutmovie_check)   cutmovie_check ;;
        cutmovie_updates) cutmovie_updates ;;
        cutmovie_update)  cutmovie_update ;;
        cutmovie_deps)    cutmovie_deps ;;
        strata)           install_llm strata ;;
        basalt)           install_basalt ;;
        basalt_model)     basalt_more_models ;;
        polystrata)       install_llm polystrata ;;
        cooler)           install_cooler cpu ;;
        cooler_gpu)       install_cooler gpu ;;
        dsh)              install_dsh ;;
        dsh_desktop)      install_dsh_desktop ;;
    esac
}

is_selected() {
    local s
    for s in ${SELECTED[@]+"${SELECTED[@]}"}; do [[ $s == "$1" ]] && return 0; done
    return 1
}

# Разбирает выбор: «2 3», «4,5», «1-3», «12» (всё по умолчанию) → SELECTED
parse_selection() {
    local input="$1" tok i a b
    SELECTED=()
    for tok in ${input//,/ }; do
        if [[ $tok =~ ^[0-9]+$ ]] && (( 10#$tok == MENU_ALL )); then
            for i in "${MENU[@]}"; do step_default "$i" && SELECTED+=("$i"); done
        elif [[ $tok =~ ^([0-9]+)-([0-9]+)$ ]]; then
            a=$((10#${BASH_REMATCH[1]})); b=$((10#${BASH_REMATCH[2]}))
            (( a >= 1 && b <= ${#MENU[@]} && a <= b )) || return 1
            for (( i = a; i <= b; i++ )); do SELECTED+=("${MENU[i-1]}"); done
        elif [[ $tok =~ ^[0-9]+$ ]]; then
            tok=$((10#$tok))
            (( tok >= 1 && tok <= ${#MENU[@]} )) || return 1
            SELECTED+=("${MENU[tok-1]}")
        else
            return 1
        fi
    done
    (( ${#SELECTED[@]} > 0 ))
}

show_menu() {
    local i name mark defaults=()
    echo
    echo "${c_blue}=== Fedora $FEDORA_VER + RTX 5080: установка ===${c_reset}"
    if [[ -n $SELF_BEHIND && $SELF_BEHIND != 0 ]]; then
        echo "${c_yellow}  Доступна новая версия скрипта — пункт $(num self_update)${c_reset}"
    fi
    echo
    for i in "${!MENU[@]}"; do
        name=${MENU[i]}
        if step_is_action "$name"; then mark="   "
        elif step_installed "$name"; then mark="${c_green}[✔]${c_reset}"
        else mark="[ ]"
        fi
        step_default "$name" && defaults+=($((i + 1)))
        printf '  %2d) %s %s\n' $((i + 1)) "$mark" "$(step_title "$name")"
    done
    echo
    printf '  %2d) Всё по умолчанию (%s)\n' "$MENU_ALL" "${defaults[*]}"
    printf '  %2d) Выход\n' "$MENU_EXIT"
    echo
    echo "  [✔] — уже установлено (повторный запуск обновит)."
    echo "  Можно выбрать несколько: «2 3», «4,5», «1-3»."
}

# Встроенный ComfyUI-Manager: пакет, отдельные копии, режим для локальной сети.
# prepare_comfy_manager <папка ComfyUI> install|local|lan
prepare_comfy_manager() {
    local dir="$1" mode="$2" py="$1/venv/bin/python" d bak cfg

    # 1. Пакет comfyui-manager (из manager_requirements.txt) — без него --enable-manager не работает
    if ! "$py" -c 'import importlib.util, sys; sys.exit(importlib.util.find_spec("comfyui_manager") is None)'; then
        if [[ -f $dir/manager_requirements.txt ]]; then
            echo "  Ставлю ComfyUI-Manager…"
            "$py" -m pip install -q -r "$dir/manager_requirements.txt" \
                || warn "не удалось установить ComfyUI-Manager"
        else
            warn "в этой версии ComfyUI нет встроенного Manager — обновите ComfyUI (пункт 4)"
        fi
    fi

    # 2. Отдельно установленная копия в custom_nodes: при встроенном Manager ComfyUI
    #    её блокирует («Blocked by policy»), поэтому убираем в сторону (не удаляем)
    shopt -s nullglob nocaseglob
    for d in "$dir"/custom_nodes/*comfyui-manager*; do
        [[ -d $d ]] || continue
        mkdir -p "$dir/disabled_custom_nodes"
        bak="$dir/disabled_custom_nodes/$(basename "$d")-$(date +%Y%m%d-%H%M%S)"
        mv "$d" "$bak"
        warn "отдельная копия Manager перенесена в ${bak} — используется встроенный"
    done
    shopt -u nullglob nocaseglob

    # 3. Права Manager под режим запуска. Настройки читаются при старте ComfyUI,
    #    поэтому пишем их перед каждым запуском (файл общий для обоих режимов).
    #    personal_cloud — разрешает Manager установку nightly-версий, модели, «Update all»
    #    и снапшоты, когда ComfyUI слушает сеть.
    #    local — все права: security_level weak + установка по Git URL и через pip.
    #    lan   — security_level normal, Git URL и pip запрещены (их нельзя давать всей сети).
    local settings=()
    case $mode in
        local) settings=(network_mode=personal_cloud security_level=weak
                         allow_git_url_install=true allow_pip_install=true) ;;
        lan)   settings=(network_mode=personal_cloud security_level=normal
                         allow_git_url_install=false allow_pip_install=false) ;;
        *)     return 0 ;;
    esac
    cfg="$dir/user/__manager/config.ini"
    "$py" - "$cfg" "${settings[@]}" <<'PY' || warn "не удалось записать $cfg"
import configparser, os, sys
path, pairs = sys.argv[1], [a.split("=", 1) for a in sys.argv[2:]]
os.makedirs(os.path.dirname(path), exist_ok=True)
c = configparser.ConfigParser(strict=False, interpolation=None)
c.read(path)
if not c.has_section("default"):
    c.add_section("default")
changed = [f"{k} = {v}" for k, v in pairs if c["default"].get(k) != v]
for k, v in pairs:
    c["default"][k] = v
if changed:
    with open(path, "w") as f:
        c.write(f)
    print("  Manager: " + ", ".join(changed))
PY
}

# IPv4-адреса компьютера в локальной сети
lan_ips() { hostname -I 2>/dev/null | tr ' ' '\n' | grep -E '^[0-9]+(\.[0-9]+){3}$' || true; }

# Открывает порт ComfyUI в firewalld (один раз; повторно ничего не делает)
open_comfy_port() {
    systemctl is-active -q firewalld 2>/dev/null || return 0
    if sudo firewall-cmd --query-port="${COMFY_PORT}/tcp" >/dev/null 2>&1; then
        return 0
    fi
    if sudo firewall-cmd --permanent --add-port="${COMFY_PORT}/tcp" >/dev/null \
        && sudo firewall-cmd --reload >/dev/null; then
        ok "порт ${COMFY_PORT}/tcp открыт в firewalld"
    else
        warn "не удалось открыть порт ${COMFY_PORT}/tcp в firewalld — с других компьютеров может не открыться"
    fi
}

# Запуск ComfyUI в этом терминале; Ctrl+C останавливает его и возвращает в меню.
# start_comfyui local — только этот компьютер, Manager со всеми правами
# start_comfyui lan   — доступ из локальной сети, Manager без установки по Git URL и pip
start_comfyui() {
    local mode="${1:-lan}" dir="$DOCS_DIR/ComfyUI" ip bound listen
    if [[ ! -x $dir/venv/bin/python ]]; then
        warn "ComfyUI ещё не установлен — выберите пункт 4"
        return 0
    fi
    if curl -fs -o /dev/null --max-time 2 "$COMFY_URL"; then
        # Уже работает — права Manager задаются при старте, поэтому режим сменить на ходу нельзя
        bound="$(ss -Htln "sport = :${COMFY_PORT}" 2>/dev/null | awk '{print $4}' | head -n1)"
        if [[ $bound == 127.0.0.1:* || $bound == "[::1]:"* ]]; then
            if [[ $mode == local ]]; then
                ok "ComfyUI уже запущен локально — открываю браузер"
                xdg-open "$COMFY_URL" >/dev/null 2>&1 || true
            else
                warn "ComfyUI уже запущен, но только для этого компьютера ($bound)."
                warn "Остановите его (Ctrl+C в его окне) и выберите пункт 6 снова."
            fi
        elif [[ $mode == lan ]]; then
            ok "ComfyUI уже запущен и доступен в сети:"
            for ip in $(lan_ips); do echo "    http://${ip}:${COMFY_PORT}"; done
            xdg-open "$COMFY_URL" >/dev/null 2>&1 || true
        else
            warn "ComfyUI уже запущен в режиме для сети ($bound) — Manager там с ограничениями."
            warn "Остановите его (Ctrl+C в его окне) и выберите пункт 5 снова."
        fi
        return 0
    fi
    nvidia-smi -L >/dev/null 2>&1 \
        || warn "nvidia-smi не отвечает — драйвер не загружен (нужна перезагрузка после пункта 2?)"

    if [[ $mode == local ]]; then
        listen=127.0.0.1
        prepare_comfy_manager "$dir" local
        step "Запуск ComfyUI локально, Manager со всеми правами (Ctrl+C — остановить и вернуться в меню)"
        echo "  Адрес: $COMFY_URL (с других компьютеров недоступен)"
        echo "  Manager: кнопка «Manager» на верхней панели; можно ставить ноды по Git URL и через pip."
    else
        listen="$COMFY_LISTEN"
        open_comfy_port
        prepare_comfy_manager "$dir" lan
        step "Запуск ComfyUI для локальной сети (Ctrl+C — остановить и вернуться в меню)"
        echo "  На этом компьютере:     $COMFY_URL"
        for ip in $(lan_ips); do
            echo "  С других компьютеров:   http://${ip}:${COMFY_PORT}"
        done
        echo "  Manager: ноды из каталога, модели, обновления. Git URL и pip — только в пункте 5."
        warn "Пароля у ComfyUI нет — им (и Manager) сможет пользоваться любой в вашей сети."
    fi
    echo

    # Свой обработчик (а не игнор), чтобы Ctrl+C остановил ComfyUI, но не этот скрипт
    trap ':' INT
    (cd "$dir" && exec "$dir/venv/bin/python" main.py --enable-manager \
        --listen "$listen" --port "$COMFY_PORT" --auto-launch) || true
    trap - INT
    echo
    ok "ComfyUI остановлен"
}

# Зависимости между пунктами и подтверждение перед запуском
prepare_selection() {
    if { is_selected nvidia || is_selected cutmovie || is_selected cutmovie_deps; } \
        && ! is_selected rpmfusion && ! step_installed rpmfusion; then
        warn "Нужен RPM Fusion (драйвер NVIDIA / ffmpeg с NVENC) — добавляю пункт 1"
        SELECTED=(rpmfusion "${SELECTED[@]}")
    fi
    local s only_checks=1
    for s in "${SELECTED[@]}"; do step_is_check "$s" || only_checks=0; done
    (( only_checks == 0 )) || return 0
    echo
    echo "  Будет выполнено:"
    for s in "${RUN_ORDER[@]}"; do is_selected "$s" && echo "    • $(step_title "$s")"; done
    ask_yes "Продолжить?" 1
}

# --- main ---------------------------------------------------------------------
main() {
    # Внутри пайплайна с tee set -e надо включить заново, иначе ошибки не остановят установку
    set -Eeuo pipefail
    set_err_trap
    NOTES=(); NEED_REBOOT=0
    local s need_sudo=0
    for s in "${SELECTED[@]}"; do step_no_sudo "$s" || need_sudo=1; done
    preflight "$need_sudo"

    for s in "${RUN_ORDER[@]}"; do
        # Только if, не «&&»: внутри «a && f» bash выполняет f без set -e
        if is_selected "$s"; then run_step "$s"; fi
    done

    step "Готово"
    local n
    for n in ${NOTES[@]+"${NOTES[@]}"}; do echo "  • $n"; done
    if [[ $NEED_REBOOT == 1 ]]; then
        echo
        warn "Нужна перезагрузка, чтобы загрузился драйвер NVIDIA."
        echo "  После неё проверьте: nvidia-smi   и   systemctl status nvidia-power-limit"
        if ask_yes "Перезагрузить сейчас?" 0; then sudo systemctl reboot; fi
    fi
    return 0
}

# Запуск выбранного с записью в лог. Код выхода main — в LAST_RC.
# Вызывать только отдельной командой: в «run_selected || …» bash отключит set -e
# внутри установки и ошибки перестанут её останавливать.
run_selected() {
    set +e
    trap - ERR   # иначе ловушка сработает на пайплайне и затрёт PIPESTATUS
    main 2>&1 | tee -a "$LOG_FILE"
    LAST_RC=${PIPESTATUS[0]}
    set -e
    set_err_trap
    if (( LAST_RC != 0 )); then
        echo "${c_red}Установка прервана из-за ошибки (код $LAST_RC). Лог: $LOG_FILE${c_reset}"
    fi
    return 0
}

# Выполняет SELECTED: установки (с подтверждением и логом), затем запуск ComfyUI, если выбран.
# DID_RUN=1 — если что-то устанавливалось.
do_selection() {
    local comfy_mode="" cut_run=0 dsh_run=0 llm_run="" s rest=()
    if is_selected self_update; then
        # Сначала обновляем сам скрипт; остальные пункты — уже в новой версии (номера могли измениться)
        (( ${#SELECTED[@]} == 1 )) || warn "сначала обновляю скрипт — остальные пункты выберите снова в обновлённом меню"
        LAST_RC=0; DID_RUN=1
        update_self 2>&1 | tee -a "$LOG_FILE"
        update_self_restart
        return 0
    fi
    for s in "${SELECTED[@]}"; do
        case $s in
            comfy_local)  comfy_mode=local ;;
            comfy_lan)    [[ $comfy_mode == local ]] || comfy_mode=lan ;;
            cutmovie_run) cut_run=1 ;;
            strata_run|basalt_run|polystrata_run) ;;   # ниже: одна модель
            dsh_run)      dsh_run=1 ;;
            *)            rest+=("$s") ;;
        esac
    done
    local llm_count=0
    for s in "${LLM_APPS[@]}"; do
        if is_selected "${s}_run"; then llm_run=$s; llm_count=$((llm_count + 1)); fi
    done
    if (( llm_count > 1 )); then
        warn "две большие модели не поместятся в видеопамять — запускаю только $(llm_title "$llm_run")"
    fi
    if [[ -n $comfy_mode && -n $llm_run ]]; then
        warn "$(llm_title "$llm_run") и ComfyUI занимают всю видеопамять — запускаю только $(llm_title "$llm_run"); ComfyUI — после остановки"
        comfy_mode=""
    fi
    if is_selected comfy_local && is_selected comfy_lan; then
        warn "ComfyUI можно запустить только в одном режиме — запускаю локально (пункт 5)"
    fi
    SELECTED=(${rest[@]+"${rest[@]}"})
    LAST_RC=0; DID_RUN=0
    if (( ${#SELECTED[@]} > 0 )); then
        if ! prepare_selection; then return 0; fi
        DID_RUN=1
        run_selected
    fi
    (( LAST_RC == 0 )) || return 0
    # Модель уже работает (в другом окне) — здесь нужен только DeepSeek Harness
    if [[ $dsh_run == 1 && -n $llm_run ]]; then
        llm_use "$llm_run"
        if [[ -n $(llm_running_port) ]]; then llm_run=""; fi
    fi
    # В этом окне работает один сервер (ComfyUI или Strata); Cut Movie и DeepSeek Harness при этом — в фоне
    if [[ -n $comfy_mode || -n $llm_run ]]; then
        (( cut_run == 0 )) || start_cutmovie_bg
        if (( dsh_run == 1 )); then start_dsh_bg "$llm_run"
        elif [[ -n $llm_run ]] && dshd_installed; then
            echo "  Приложение DeepSeek Harness: модель подключится к нему сама, когда загрузится"
            dsh_watch
        fi
        if [[ $llm_run == basalt ]]; then start_basalt
        elif [[ -n $llm_run ]]; then start_llm "$llm_run"
        else start_comfyui "$comfy_mode"; fi
        stop_dsh_bg
        stop_cutmovie_bg
    elif (( dsh_run == 1 )); then
        (( cut_run == 0 )) || start_cutmovie_bg
        start_dsh
        stop_cutmovie_bg
    elif (( cut_run == 1 )); then
        start_cutmovie
    fi
}

# После update_self (он шёл через tee, т.е. в подоболочке) — перезапуск новой версии, если она есть
update_self_restart() {
    local new=""
    if self_is_clone && [[ -n $SELF_START_HEAD ]] \
        && [[ $(git -C "$SCRIPT_DIR" rev-parse HEAD 2>/dev/null) != "$SELF_START_HEAD" ]]; then
        new="$SCRIPT_PATH"
    elif ! self_is_clone && [[ -x $SCRIPT_HOME/fedora-rtx5080-setup.sh ]]; then
        new="$SCRIPT_HOME/fedora-rtx5080-setup.sh"
    fi
    [[ -n $new ]] || return 0
    if [[ $MENU_MODE == 1 ]]; then
        echo
        read -r -p "Enter — открыть меню новой версии: " _ || true
        exec "$new"
    fi
}

detect_env
SELF_START_HEAD="$(git -C "$SCRIPT_DIR" rev-parse HEAD 2>/dev/null || true)"
MENU_MODE=0
SELECTED=()
LAST_RC=0
DID_RUN=0

if (( $# > 0 )); then
    # Пункты переданы аргументами — без меню
    parse_selection "$*" || die "Не понял выбор: «$*». Пример: $0 2 3  или  $0 $MENU_ALL"
    do_selection
    exit "$LAST_RC"
elif [[ -t 0 ]]; then
    MENU_MODE=1
    self_check_quiet
    while true; do
        show_menu
        read -r -p "Выберите пункты: " choice || exit 0
        if [[ ${choice//[[:space:]]/} == "$MENU_EXIT" ]]; then exit 0; fi
        if ! parse_selection "$choice"; then
            warn "Не понял «${choice}» — введите цифры пунктов, например: 2 3"
            continue
        fi
        do_selection
        if (( DID_RUN == 1 )); then
            read -r -p "Enter — вернуться в меню, 0 — выход: " again || exit 0
            if [[ ${again//[[:space:]]/} == 0 ]]; then exit 0; fi
        fi
    done
else
    # Без терминала (например, через ssh без tty) — выполняем «всё по умолчанию»
    parse_selection "$MENU_ALL"
    do_selection
    exit "$LAST_RC"
fi
