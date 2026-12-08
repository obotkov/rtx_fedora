#!/usr/bin/env bash
# Установка и обновление скрипта настройки Fedora + RTX 5080 из GitHub.
#
#   curl -fsSL https://raw.githubusercontent.com/obotkov/rtx_fedora/main/install.sh | bash
#
# Скачивает репозиторий в ~/rtx_fedora (или обновляет, если он уже там) и открывает меню.
# Другая папка: RTX_FEDORA_DIR=~/somewhere bash install.sh
set -euo pipefail

REPO="${RTX_FEDORA_REPO:-https://github.com/obotkov/rtx_fedora.git}"
DIR="${RTX_FEDORA_DIR:-$HOME/rtx_fedora}"

if [[ $EUID -eq 0 ]]; then
    echo "Запустите от обычного пользователя (не через sudo): скрипт сам спросит пароль, когда нужно." >&2
    exit 1
fi

if ! command -v git >/dev/null 2>&1; then
    echo "==> Устанавливаю git (sudo спросит пароль)"
    sudo dnf install -y git
fi

if [[ -d $DIR/.git ]]; then
    echo "==> Обновляю $DIR"
    git -C "$DIR" pull --ff-only
else
    echo "==> Скачиваю $REPO → $DIR"
    git clone "$REPO" "$DIR"
fi
chmod +x "$DIR"/*.sh "$DIR"/monitoring/*.sh 2>/dev/null || true

echo
echo "Готово. Меню запускается так:"
echo "    $DIR/fedora-rtx5080-setup.sh"
echo "Обновить скрипт потом — пункт «Обновить этот скрипт» в меню (или снова эта команда)."
echo

# При «curl … | bash» стандартный ввод занят скриптом — меню читает ответы с терминала
if [[ -r /dev/tty ]] && { : </dev/tty; } 2>/dev/null; then
    exec "$DIR/fedora-rtx5080-setup.sh" </dev/tty
fi
