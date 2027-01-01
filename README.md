# rtx_fedora — настройка Fedora под RTX 5080

Скрипт с меню для чистой Fedora (проверялся с Fedora 44, KDE) и видеокарты NVIDIA RTX 5080:
драйвер, power limit, ComfyUI, llama.cpp, LM Studio, Ollama, мониторинг, swap, .deb-пакеты,
а также установка, обновление и запуск Cut Movie, Strata, Basalt и PolyStrata. Пункты выбираются цифрами.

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

В меню есть пункт **«Обновить этот скрипт с GitHub»** (34). При запуске меню скрипт сам проверяет,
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
| 9 | Ollama — установить / обновить и показать адрес службы (http://127.0.0.1:11434) |
| 10 | Ollama: запустить с автозапуском / остановить — смотря что сейчас |
| 11 | Мониторинг: установить / обновить VictoriaMetrics + Grafana (`monitoring/setup-monitoring.sh`) |
| 12 | Мониторинг: запустить в фоне и включить автозапуск при загрузке |
| 13 | Мониторинг: остановить и убрать из автозапуска |
| 14 | Swap-файл: создать / изменить размер |
| 15 | Swap: удалить (файл, zram или раздел) |
| 16 | Установка .deb-пакета (Ubuntu-контейнер через distrobox или alien) |
| 17 | Cut Movie: проверить, каких пакетов не хватает |
| 18 | Cut Movie: установить ([drone_cut_mov](https://github.com/obotkov/drone_cut_mov)) |
| 19 | Cut Movie: установить все нужные пакеты — и нейросети CLIP, YOLO, Ollama + qwen2.5vl |
| 20 | Cut Movie: проверить обновления на GitHub |
| 21 | Cut Movie: установить обновления |
| 22 | ▶ Запуск Cut Movie — ссылки для этого компьютера и для локальной сети |
| 23 | Strata ([architectds/Strata](https://github.com/architectds/Strata)): Qwen3.8-Flash-Next 125B на одной видеокарте |
| 24 | ▶ Запуск Strata — внутренний и внешний адрес для локальной сети |
| 25 | Basalt ([jesdga95/basalt](https://github.com/jesdga95/basalt)): Qwen4-35B-A3B, Gemma 4, Mistral 5 Nano, Qwen3.8-Flash-Next; последний релиз, повторный запуск — обновление |
| 26 | ▶ Запуск Basalt — внутренний и внешний адрес для локальной сети, вход по ключу |
| 27 | PolyStrata ([simplexai-labs/PolyStrata](https://github.com/simplexai-labs/PolyStrata)): Qwen4-35B-A3B, GLM 5.3 Flash, DeepSeek V4 Flash, Qwen3.6, Gemma 4, LFM2.5 и др.; последний релиз, повторный запуск — обновление |
| 28 | ▶ Запуск PolyStrata — внутренний и внешний адрес для локальной сети |
| 29 | Кулер Ocypus Iota A62: температура процессора на дисплее (обычный режим) |
| 30 | Кулер Ocypus Iota A62: температура видеокарты на дисплее |
| 31 | DeepSeek Harness ([deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)): установить / обновить и подключить модели работающих Strata / Basalt / PolyStrata |
| 32 | ▶ Запуск DeepSeek Harness с моделью Strata / Basalt / PolyStrata |
| 33 | DeepSeek Harness — приложение для рабочего стола: установить / обновить и подключить модели |
| 34 | Обновить этот скрипт с GitHub |
| 35 | Всё по умолчанию (1 2 3 4 7 8) |

Можно выбрать несколько пунктов: `2 3`, `4,5`, `1-3`. Без меню — номерами в аргументах:

```bash
./fedora-rtx5080-setup.sh 2 3       # драйвер и power limit
./fedora-rtx5080-setup.sh 21 22     # обновить Cut Movie и запустить
./fedora-rtx5080-setup.sh 13        # остановить мониторинг
./fedora-rtx5080-setup.sh 10        # запустить / остановить Ollama
./fedora-rtx5080-setup.sh 26 32     # Basalt и DeepSeek Harness вместе
```

## Порты

Серверы не мешают друг другу: если порт занят, Cut Movie и Strata берут следующий свободный
и пропускают порты остальных программ.

| Программа | Порт |
|---|---|
| Cut Movie | 8000+ |
| Strata | 8090+ (у самой Strata по умолчанию 8080 — он занят llama-server) |
| PolyStrata | 8120+ (тоже 8080 по умолчанию) |
| Basalt | 8150+ (тоже 8080 по умолчанию) |
| DeepSeek Harness | 3080+ (только этот компьютер) |
| llama-server | 8080 |
| ComfyUI | 8188 |
| LM Studio | 1234 |
| Ollama | 11434 |
| Grafana | 3000 |
| VictoriaMetrics | 8428 (только этот компьютер) |

## Мониторинг

Пункт 11 ставит VictoriaMetrics, node_exporter, nvidia_gpu_exporter и Grafana, пункты 12 и 13
запускают и останавливают их в фоне (службы systemd с автозапуском при загрузке).
Компьютер опрашивается раз в 15 с, видеокарта — тоже раз в 15 с: частый вызов `nvidia-smi`
не даёт ей уйти в простой. Чаще — `GPU_SCRAPE=5s` перед пунктом 11.
Порт 8428 помечается для SELinux, иначе Grafana не может читать метрики («permission denied»).

## Strata и PolyStrata: общие файлы модели

Обе программы качают Qwen3.8-Flash-Next с одной ревизии и кладут её одинаково (`models/<размер>/`).
Перед установкой и после неё (пункты 23 и 27) скрипт отдаёт уже скачанные файлы второй программе через
reflink (btrfs: место не тратится, файлы остаются независимыми), а если reflink недоступен — жёсткой
ссылкой. Свои `packs/` и `mtp/` у каждой программы остаются отдельными: их собирает движок своей версии.

## Basalt

Пункт 25 ставит готовый релиз [Basalt](https://github.com/jesdga95/basalt) в `~/Documents/Basalt`; пункт 26 запускает
его с веб-страницей и API (порт 8150). Форк [Basalt-Ada](https://github.com/KurrynDev13/Basalt-Ada) рассчитан только
на RTX 40, поэтому на RTX 50 скрипт берёт исходный проект, а на RTX 40 — форк.

- Модели: Qwen4-35B-A3B (32 ГБ или сжатая 27 ГБ), Gemma 4 26B (18 ГБ), Mistral 5 Nano 95B (56 ГБ), Qwen3.8-Flash-Next (82 ГБ).
  Файлы `.basalt` свои: модели Strata и PolyStrata не подходят.
- При скачивании модели видна полоса: проценты, объём и скорость. При запуске Basalt сам показывает, сколько ГБ загружено в память.
- Доступ по ключу из файла `api_key`; скрипт показывает его при запуске.
- Токен Hugging Face необязателен: модели открытые, но с токеном выше лимиты скачивания. Пункт 25 спросит его, проверит
  и сохранит в `~/.cache/huggingface/token` — стандартное место, его видят и другие программы для Hugging Face.
  Создать токен (тип Read): <https://huggingface.co/settings/tokens>. Удалить или заменить: сотрите этот файл и запустите пункт снова.
- Настройки моделей — в `basalt_config.json`; модель, стоящая первой, загружается при запуске.

```bash
BASALT_MODEL=gemma4 ./fedora-rtx5080-setup.sh 25      # сразу эта модель: qwen4, qwen4-stq, gemma4, mistral5, flash-next
BASALT_REF=v0.12.0 ./fedora-rtx5080-setup.sh 25       # конкретный релиз
HF_TOKEN=hf_... ./fedora-rtx5080-setup.sh 25          # токен только на один запуск, без сохранения
BASALT_API_KEY=секрет ./fedora-rtx5080-setup.sh 26    # свой ключ
```

## PolyStrata: версия и параметры

Пункт 27 ставит последний релиз PolyStrata с GitHub (сейчас `v0.2.20-poly.12`): для релиза есть готовый
движок, ничего не собирается. Повторный запуск переходит на новый релиз, если он вышел. Ветка `main`
обычно новее релиза, и движок для неё пришлось бы собирать из исходников, поэтому по умолчанию она не берётся.

```bash
POLYSTRATA_REF=v0.2.20-poly.10 ./fedora-rtx5080-setup.sh 27   # конкретный релиз
POLYSTRATA_REF=main ./fedora-rtx5080-setup.sh 27              # свежая ветка (сборка движка)
POLYSTRATA_FAMILY=qwen4 POLYSTRATA_BASINKV=1 ./fedora-rtx5080-setup.sh 27   # сразу Qwen4 и BasinKV
```

BasinKV (с `v0.2.20-poly.10`) держит длинный контекст, до 256K, почти без роста видеопамяти: история
разговора уходит в RAM. Скрипт спрашивает о нём при установке новой модели.

## DeepSeek Harness

Пункт 31 ставит агента [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) (`dsh`, пакет npm
`@deepseek-ai/dsh`) и Node 24 из Fedora рядом с другими версиями Node. Пункт 32 открывает его веб-интерфейс.

- Одной командой вместе с моделью: `24 32` (Strata), `26 32` (Basalt) или `28 32` (PolyStrata). Модель работает в окне, DSH — в фоне.
- Если модель уже запущена в другом окне, достаточно пункта 32. Если запустить её позже, она подключится сама.
- Имя модели, размер контекста и поддержка картинок берутся у работающего сервера. Новые сессии начинаются с этой модели.
- Нужен контекст от 64K: служебный текст DSH большой, а автосжатие разговора на меньшем окне не включается.
- Агент выполняет команды и меняет файлы, а сам проект — предварительная версия без аудита безопасности.
  Поэтому он работает в отдельной папке `~/Documents/dsh` и доступен только с этого компьютера.

Модели подключаются слоем `~/.config/rtx_fedora/dsh-models.yml`; свои настройки веб-версии (`~/.dsh`) скрипт не меняет.

```bash
DSH_WORKDIR=~/projects/site ./fedora-rtx5080-setup.sh 32   # другая рабочая папка
DSH_VERSION=0.4.0-rc.2 ./fedora-rtx5080-setup.sh 31        # конкретная версия
```

### Приложение для рабочего стола

Пункт 33 ставит официальное приложение DeepSeek Harness (AppImage, около 400 МБ) в `~/Applications` и добавляет ярлык
в меню приложений. Веб-версия (пункты 31 и 32) для него не нужна. Файл скачивается с сервера DeepSeek и сверяется
по SHA-512. Обновить — тем же пунктом или в самом приложении.

- Модели Strata / Basalt / PolyStrata подключаются сами, когда запущены из этого меню (пункты 24, 26, 28).
- Сначала запустите модель, потом приложение. Если открыть его раньше, оно попросит войти: нажмите Add API Key → Set up later.
- Если модель запущена не отсюда, выберите пункт 33 ещё раз: он подключит работающую.
- Модель, выбранную в приложении вручную, скрипт не меняет.

Если сервер DeepSeek отвечает ошибкой 522 (бывает при подключении из России), скачайте
[файл](https://download.deepseek.com/desktop/dsh-latest-linux-x64.AppImage) через VPN или на другом компьютере, положите
в «Загрузки» и снова запустите пункт 33. Другое место — `DSHD_FILE=/путь/к/файлу`.

Приложение не принимает отдельный слой настроек, поэтому скрипт добавляет строки `llm-rtx-*` и модель по умолчанию
в `~/.dsh/profiles/desktop/cordis.patch.yml`, а ключи серверов — в `~/.dsh/.env`. Остальные настройки сохраняются.

Удалить: закройте приложение через значок в трее, затем

```bash
rm ~/Applications/DeepSeek-Harness.AppImage ~/.local/share/applications/deepseek-harness.desktop
```

## Кулер Ocypus Iota A62

Пункт 29 ставит драйвер дисплея [DerKyberTakt/ocypus-a62-linux](https://github.com/DerKyberTakt/ocypus-a62-linux)
(один файл на Python, версия закреплена по контрольной сумме) и службу `ocypus-a62` с автозапуском.
Датчик выбирается сам: `k10temp` у AMD, `coretemp` у Intel. Дисплей двузначный: от 99 °C показывает 99.
Кабель кулера подключается к разъёму USB 2.0 на материнской плате.

Пункт 30 переключает дисплей на температуру видеокарты (из драйвера NVIDIA, как в `nvidia-smi`), пункт 29 возвращает
процессор. Выбор сохраняется после перезагрузки. Температура всегда в °C. Что выбрано сейчас, видно в меню:
сам дисплей источник не показывает.

[Проект для A40](https://github.com/moyunkz/ocypus-a40-digital-linux) для A62 не подходит: USB-код тот же,
но формат команды другой.

```bash
COOLER_METHOD=output ./fedora-rtx5080-setup.sh 29   # если дисплей не загорается
sudo systemctl disable --now ocypus-a62             # выключить
```

## Настройки

Переменные окружения перед запуском, например:

```bash
POWER_LIMIT_W=280 SWAP_SIZE_GB=32 ./fedora-rtx5080-setup.sh 3 14
STRATA_API_KEY=секрет ./fedora-rtx5080-setup.sh 24
```

Лог установки — `~/fedora-rtx5080-setup.log`.
