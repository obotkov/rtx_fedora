# rtx_fedora — настройка Fedora под RTX 5080

Скрипт с меню для чистой Fedora (проверялся с Fedora 44, KDE) и видеокарты NVIDIA RTX 5080:
драйвер, power limit, ComfyUI, llama.cpp, LM Studio, Ollama, мониторинг, swap, .deb-пакеты,
а также установка, обновление и запуск Cut Movie и Strata. Пункты выбираются цифрами.

## Установка

Одной командой — скачает репозиторий в `~/rtx_fedora` и откроет меню:

```bash
curl -fsSL https://raw.githubusercontent.com/obotkov/rtx_fedora/main/install.sh | bash
```

Или вручную:

```bash
sudo dnf install -y git
git clone https://github.com/obotkov/rtx_fedora.git ~/rtx_fedora
~/rtx_fedora/fedora-rtx5080-setup.sh
```

Запускать от обычного пользователя, не через `sudo`: пароль скрипт спросит сам, когда он нужен.

## Обновление

В меню есть пункт **«Обновить этот скрипт с GitHub»** (22). При запуске меню скрипт сам проверяет,
есть ли новая версия, и пишет об этом вверху. Обновление — `git pull` и перезапуск меню.
Повторный запуск команды установки тоже обновляет скрипт.

## Пункты меню

| № | Что делает |
|---|---|
| 1 | RPM Fusion (free + nonfree) и обновление системы |
| 2 | Драйвер NVIDIA через akmods (+ CUDA-библиотеки, suspend/resume) |
| 3 | Power limit видеокарты (250 Вт) — сразу и при каждой загрузке (`nvidia-power-limit.service`) |
| 4 | ComfyUI в «Документах» (venv, PyTorch cu130, ComfyUI-Manager) |
| 5 | ▶ Запуск ComfyUI локально — Manager со всеми правами |
| 6 | ▶ Запуск ComfyUI для локальной сети (порт 8188) — Manager без установки по Git URL и pip |
| 7 | llama.cpp, собранный под CUDA (sm_120), запасной вариант — Vulkan |
| 8 | LM Studio (AppImage + ярлык) |
| 9 | Ollama |
| 10 | Мониторинг: VictoriaMetrics + Grafana (`monitoring/setup-monitoring.sh`) |
| 11 | Swap-файл: создать / изменить размер |
| 12 | Swap: удалить (файл, zram или раздел) |
| 13 | Установка .deb-пакета (Ubuntu-контейнер через distrobox или alien) |
| 14 | Cut Movie: проверить, каких пакетов не хватает |
| 15 | Cut Movie: установить ([drone_cut_mov](https://github.com/obotkov/drone_cut_mov)) |
| 16 | Cut Movie: установить все нужные пакеты — и нейросети CLIP, YOLO, Ollama + qwen2.5vl |
| 17 | Cut Movie: проверить обновления на GitHub |
| 18 | Cut Movie: установить обновления |
| 19 | ▶ Запуск Cut Movie — ссылки для этого компьютера и для локальной сети |
| 20 | Strata ([architectds/Strata](https://github.com/architectds/Strata)): Qwen3.8-Flash-Next 125B на одной видеокарте |
| 21 | ▶ Запуск Strata — внутренний и внешний адрес для локальной сети |
| 22 | Обновить этот скрипт с GitHub |
| 23 | Всё по умолчанию (1 2 3 4 7 8) |

Можно выбрать несколько пунктов: `2 3`, `4,5`, `1-3`. Без меню — номерами в аргументах:

```bash
./fedora-rtx5080-setup.sh 2 3       # драйвер и power limit
./fedora-rtx5080-setup.sh 18 19     # обновить Cut Movie и запустить
```

## Порты

Серверы не мешают друг другу: если порт занят, Cut Movie и Strata берут следующий свободный
и пропускают порты остальных программ.

| Программа | Порт |
|---|---|
| Cut Movie | 8000+ |
| Strata | 8090+ (у самой Strata по умолчанию 8080 — он занят llama-server) |
| llama-server | 8080 |
| ComfyUI | 8188 |
| LM Studio | 1234 |
| Ollama | 11434 |
| Grafana | 3000 |
| VictoriaMetrics | 8428 (только этот компьютер) |

## Настройки

Переменные окружения перед запуском, например:

```bash
POWER_LIMIT_W=280 SWAP_SIZE_GB=32 ./fedora-rtx5080-setup.sh 3 11
STRATA_API_KEY=секрет ./fedora-rtx5080-setup.sh 21
```

Лог установки — `~/fedora-rtx5080-setup.log`.
