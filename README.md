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

В меню есть пункт **«Обновить этот скрипт с GitHub»** (26). При запуске меню скрипт сам проверяет,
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
| 10 | Мониторинг: установить / обновить VictoriaMetrics + Grafana (`monitoring/setup-monitoring.sh`) |
| 11 | Мониторинг: запустить в фоне и включить автозапуск при загрузке |
| 12 | Мониторинг: остановить и убрать из автозапуска |
| 13 | Swap-файл: создать / изменить размер |
| 14 | Swap: удалить (файл, zram или раздел) |
| 15 | Установка .deb-пакета (Ubuntu-контейнер через distrobox или alien) |
| 16 | Cut Movie: проверить, каких пакетов не хватает |
| 17 | Cut Movie: установить ([drone_cut_mov](https://github.com/obotkov/drone_cut_mov)) |
| 18 | Cut Movie: установить все нужные пакеты — и нейросети CLIP, YOLO, Ollama + qwen2.5vl |
| 19 | Cut Movie: проверить обновления на GitHub |
| 20 | Cut Movie: установить обновления |
| 21 | ▶ Запуск Cut Movie — ссылки для этого компьютера и для локальной сети |
| 22 | Strata ([architectds/Strata](https://github.com/architectds/Strata)): Qwen3.8-Flash-Next 125B на одной видеокарте |
| 23 | ▶ Запуск Strata — внутренний и внешний адрес для локальной сети |
| 24 | PolyStrata ([simplexai-labs/PolyStrata](https://github.com/simplexai-labs/PolyStrata)): Qwen4-35B-A3B, GLM 5.3 Flash, DeepSeek V4 Flash, Qwen3.6, Gemma 4, LFM2.5 и др.; последний релиз, повторный запуск — обновление |
| 25 | ▶ Запуск PolyStrata — внутренний и внешний адрес для локальной сети |
| 26 | Обновить этот скрипт с GitHub |
| 27 | Всё по умолчанию (1 2 3 4 7 8) |

Можно выбрать несколько пунктов: `2 3`, `4,5`, `1-3`. Без меню — номерами в аргументах:

```bash
./fedora-rtx5080-setup.sh 2 3       # драйвер и power limit
./fedora-rtx5080-setup.sh 20 21     # обновить Cut Movie и запустить
./fedora-rtx5080-setup.sh 12        # остановить мониторинг
```

## Порты

Серверы не мешают друг другу: если порт занят, Cut Movie и Strata берут следующий свободный
и пропускают порты остальных программ.

| Программа | Порт |
|---|---|
| Cut Movie | 8000+ |
| Strata | 8090+ (у самой Strata по умолчанию 8080 — он занят llama-server) |
| PolyStrata | 8120+ (тоже 8080 по умолчанию) |
| llama-server | 8080 |
| ComfyUI | 8188 |
| LM Studio | 1234 |
| Ollama | 11434 |
| Grafana | 3000 |
| VictoriaMetrics | 8428 (только этот компьютер) |

## Мониторинг

Пункт 10 ставит VictoriaMetrics, node_exporter, nvidia_gpu_exporter и Grafana, пункты 11 и 12
запускают и останавливают их в фоне (службы systemd с автозапуском при загрузке).
Компьютер опрашивается раз в 15 с, видеокарта — тоже раз в 15 с: частый вызов `nvidia-smi`
не даёт ей уйти в простой. Чаще — `GPU_SCRAPE=5s` перед пунктом 10.
Порт 8428 помечается для SELinux, иначе Grafana не может читать метрики («permission denied»).

## Strata и PolyStrata: общие файлы модели

Обе программы качают Qwen3.8-Flash-Next с одной ревизии и кладут её одинаково (`models/<размер>/`).
Перед установкой и после неё (пункты 22 и 24) скрипт отдаёт уже скачанные файлы второй программе через
reflink (btrfs: место не тратится, файлы остаются независимыми), а если reflink недоступен — жёсткой
ссылкой. Свои `packs/` и `mtp/` у каждой программы остаются отдельными: их собирает движок своей версии.

## PolyStrata: версия и параметры

Пункт 24 ставит последний релиз PolyStrata с GitHub (сейчас `v0.2.20-poly.12`): для релиза есть готовый
движок, ничего не собирается. Повторный запуск переходит на новый релиз, если он вышел. Ветка `main`
обычно новее релиза, и движок для неё пришлось бы собирать из исходников, поэтому по умолчанию она не берётся.

```bash
POLYSTRATA_REF=v0.2.20-poly.10 ./fedora-rtx5080-setup.sh 24   # конкретный релиз
POLYSTRATA_REF=main ./fedora-rtx5080-setup.sh 24              # свежая ветка (сборка движка)
POLYSTRATA_FAMILY=qwen4 POLYSTRATA_BASINKV=1 ./fedora-rtx5080-setup.sh 24   # сразу Qwen4 и BasinKV
```

BasinKV (с `v0.2.20-poly.10`) держит длинный контекст, до 256K, почти без роста видеопамяти: история
разговора уходит в RAM. Скрипт спрашивает о нём при установке новой модели.

## Настройки

Переменные окружения перед запуском, например:

```bash
POWER_LIMIT_W=280 SWAP_SIZE_GB=32 ./fedora-rtx5080-setup.sh 3 13
STRATA_API_KEY=секрет ./fedora-rtx5080-setup.sh 23
```

Лог установки — `~/fedora-rtx5080-setup.log`.
