# **Lesson 3: Docker & ML Inference**

Цей проєкт містить скрипти для автоматичного налаштування середовища розробки та розгортання оптимізованого ML-сервісу на базі PyTorch у Docker.

## **Структура файлів**

* install\_dev\_tools.sh \- Bash-скрипт для встановлення Docker, Python та залежностей.  
* export\_model.py \- Скрипт завантаження та збереження моделі (TorchScript).  
* inference.py \- Скрипт інференсу моделі (класифікація зображень).  
* Dockerfile.fat \- Неоптимізований "важкий" Dockerfile.  
* Dockerfile.slim \- Оптимізований Dockerfile (Multi-stage \+ CPU PyTorch).  
* report.md \- Аналіз образів.

## **Покрокова інструкція запуску**

### **Крок 1: Підготовка середовища**

Надайте права на виконання скрипту та запустіть його:

chmod \+x install\_dev\_tools.sh  
./install\_dev\_tools.sh

### **Крок 2: Генерація моделі (.pt)**

Оскільки модель важить кілька мегабайт, її потрібно згенерувати локально перед збіркою контейнерів:

python3 export\_model.py

*В результаті у директорії з'явиться файл model.pt.*

### **Крок 3: Завантаження тестового зображення**

# Завантажте будь-яке зображення для тестування (наприклад, кота):

wget -U "Mozilla/5.0" -O cat.jpg "https://upload.wikimedia.org/wikipedia/commons/thumb/3/3a/Cat03.jpg/1200px-Cat03.jpg"

### **Крок 4: Збірка Docker-образів**

Зберіть обидва образи для порівняння:

\# Збірка важкого образу  
docker build \-t ml-app:fat \-f Dockerfile.fat .

\# Збірка легкого образу  
docker build \-t ml-app:slim \-f Dockerfile.slim .

Перевірте їх розміри:

docker images | grep ml-app

### **Крок 5: Запуск інференсу через Docker**

Щоб передати зображення всередину контейнера, використовуємо volume (-v):

\# Запуск через slim-образ  
docker run \--rm \-v $(pwd)/cat.jpg:/app/image.jpg ml-app:slim /app/image.jpg  
