#!/bin/bash
# install_dev_tools.sh - Скрипт для налаштування середовища (Docker, Python, ML бібліотеки)

LOG_FILE="install.log"
VENV_DIR="venv"

# Функція для логування
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

check_sudo() {
    if [ "$EUID" -ne 0 ]; then
        log "Увага: Деякі команди потребують sudo. Можливо, буде потрібен пароль."
    fi
}

log "=== Початок налаштування середовища ==="
check_sudo

# 1. Встановлення Docker
if command -v docker &> /dev/null; then
    log "Docker вже встановлено: $(docker --version)"
else
    log "Docker не знайдено. Встановлюємо Docker..."
    sudo apt-get update -y | tee -a "$LOG_FILE"
    sudo apt-get install -y docker.io | tee -a "$LOG_FILE"
    sudo systemctl start docker || log "Не вдалося запустити systemctl (нормально для WSL)"
    sudo systemctl enable docker || true
    log "Docker успішно встановлено."
fi

# 2. Встановлення Docker Compose
if docker compose version &> /dev/null || command -v docker-compose &> /dev/null; then
    log "Docker Compose вже встановлено."
else
    log "Docker Compose не знайдено. Встановлюємо..."
    sudo apt-get install -y docker-compose-v2 docker-compose | tee -a "$LOG_FILE"
    log "Docker Compose успішно встановлено."
fi

# 3. Встановлення системного Python та venv
log "Перевірка системних пакетів Python..."
sudo apt-get update -y
# Встановлюємо python3-full, щоб точно отримати модуль venv
sudo apt-get install -y python3 python3-full | tee -a "$LOG_FILE"

# 4. Створення віртуального середовища
if [ ! -d "$VENV_DIR" ]; then
    log "Створюємо віртуальне середовище у папці $VENV_DIR..."
    python3 -m venv "$VENV_DIR"
else
    log "Віртуальне середовище $VENV_DIR вже існує."
fi

# Визначаємо шляхи до python та pip всередині venv
VENV_PYTHON="./$VENV_DIR/bin/python"
VENV_PIP="./$VENV_DIR/bin/pip"

# Перевірка чи успішно створився venv
if [ ! -f "$VENV_PIP" ]; then
    log "ПОМИЛКА: Не вдалося створити віртуальне середовище. $VENV_PIP не знайдено."
    exit 1
fi

# Оновлюємо pip всередині venv
log "Оновлюємо pip..."
$VENV_PIP install --upgrade pip | tee -a "$LOG_FILE"

# 5. Встановлення Python-залежностей (Django, torch, torchvision, pillow)
log "Перевірка та встановлення ML-залежностей..."

# Функція для перевірки наявності пакета в venv
check_and_install() {
    PACKAGE=$1
    INSTALL_NAME=${2:-$1} # Якщо ім'я для pip відрізняється (наприклад pillow для PIL)
    
    if $VENV_PYTHON -c "import $PACKAGE" &> /dev/null; then
        log "Пакет $PACKAGE вже встановлено."
    else
        log "Встановлюємо $INSTALL_NAME..."
        $VENV_PIP install "$INSTALL_NAME" | tee -a "$LOG_FILE"
    fi
}

check_and_install "django"
check_and_install "PIL" "pillow"

# Для torch та torchvision використовуємо CPU-версію
if $VENV_PYTHON -c "import torch" &> /dev/null && $VENV_PYTHON -c "import torchvision" &> /dev/null; then
    log "torch та torchvision вже встановлені."
else
    log "Встановлюємо torch та torchvision..."
    $VENV_PIP install torch torchvision --index-url https://download.pytorch.org/whl/cpu | tee -a "$LOG_FILE"
fi

# 6. Підсумковий звіт
log "=== Налаштування завершено ==="
log "Перевірка версій:"
docker --version | tee -a "$LOG_FILE"
docker compose version 2>/dev/null || docker-compose --version | tee -a "$LOG_FILE"
$VENV_PYTHON --version | tee -a "$LOG_FILE"
$VENV_PIP --version | tee -a "$LOG_FILE"
$VENV_PYTHON -c "import django, torch, torchvision, PIL; print(f'Django: {django.__version__}, Torch: {torch.__version__}, Torchvision: {torchvision.__version__}, Pillow: {PIL.__version__}')" | tee -a "$LOG_FILE"

echo "==================================================================="
echo "Усі дії залоговані у файл $LOG_FILE"
echo ""
echo "УВАГА: Ваше середовище встановлено у папку $VENV_DIR."
echo "Перед тим як запускати інші Python скрипти, активуйте його командою:"
echo ""
echo "    source $VENV_DIR/bin/activate"
echo ""
echo "==================================================================="