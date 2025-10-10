# Дипломная работа 

## Цель:  
#### Разработка системы аналитики на примере  онлайн-маркетплейса, включающей следующие компоненты:

* Создание автоматизированной системы сбора данных через API-интерфейс

* Реализация хранилища данных с ежедневным обновлением данных

* Разработка аналитического дашборда для мониторинга ключевых показателей

* Проведение анализа ассортиментной  матрицы и клиентской базы  для оптимизации бизнес-процессов


## Содержание:

 ### 1. Техническая реализация проекта

 *  1.1 Разработка скрипта для сбора данных через API
 *  1.2 Создание и настройка базы данных
 *  1.3 Автоматизация процесса сбора данных
 *  1.4 Развертывание и настройка Metabase
 *  1.5 Создание дашборда для мониторинга метрик

 ### 2. Аналитическое исследование ассортиментной  матрицы и клиентской базы 
 
 *  2.1 Анализ ассортиментной матрицы 
 *  2.2 Анализ клиентской базы

## 1.1 Разработка скрипта для сбора данных через API
 
Для реализации процесса сбора данных  применяются два скрипта и конфигурационный файл:  

* **First_get_data.ipynb**
Назначение скрипта: первичная загрузка исторических данных из API в базу данных

* **Regular_get_data.ipynb**
Назначение скрипта: регулярное ежедневное обновление базы данных (внесение данных за прошлый день)

* **Config.ini** 
Конфигурационный файл.
Содержит все необходимые параметры для выполнения скриптов.

## 1.2 Создание и настройка базы данных

В файле config.ini укажите параметры подключения к вашей базе данных:

    [Database]
    host = your_host
    database = your_database
    user = your_postgres_user
    password = your_postgres_password


**Откройте DBeaver и создайте новое подключение:**

* Database → New Database Connection

* В списке выберите PostgreSQL

**Настройте параметры подключения:**

* Введите Host (localhost)

* Укажите Port (порт, по умолчанию 5432)

* Введите Database (имя базы данных)

* Укажите User (пользователь Postgres)

* Введите Password (пароль пользователя Postgres)

**Настройте SSH-туннель:**

* Перейдите на вкладку SSH

* Установите флажок Use SSH tunnel

Заполните поля:

* SSH Host (хост SSH-сервера)

* SSH Port (порт SSH, по умолчанию 22)

* SSH User (имя пользователя SSH)

* SSH Password  (пароль)

**Проверьте подключение:**
* Нажмите Test Connection, чтобы убедиться подключение работает.

* Сохраните подключение:

* Если тест прошёл успешно, нажмите Finish для сохранения настроек подключения.

**Выполнение DDL-запроса для создания таблицы**
* Выберите созданное подключение к базе данных

* Откройте новый редактор SQL

* Выполните DDL-запрос из папки SQL (файл **DDL.sql**)

## 1.3 Автоматизация процесса сбора данных
 
**Установка  на  сервер**

Клонируйте репозиторий на сервер:

    git clone https://github.com/your-username/your-repo.git
    cd your-repo

Создайте и активируйте виртуальное окружение (venv):

    python -m venv venv
    source venv/bin/activate  # Для Unix/Linux/macOS
    .\venv\Scripts\activate   # Для Windows    

Установите необходимые Python-пакеты. Файл requirements.txt содержит список всех библиотек, необходимых для работы проекта.

    pip install -r requirements.txt

**Преобразуйте файлы Jupyter Notebook в Python-скрипты:**

Для преобразования файлов Fake_data_upload.ipynb и fake_data_creation.ipynb в Python-скрипты , используйте nbconvert:

    pip install nbconvert
    jupyter nbconvert --to script First_get_data.ipynb
    jupyter nbconvert --to script Regular_get_data.ipynb

**Запуск**

Для первичной загрузки исторических данных  запускаем скрипт .
     
     Python3 First_get_data.py

Для автоматизации  регулярного ежедненвного обновленя  базы данных неходимо использовать следущую запись в CRONTAB
    
    00 07 * * *  cd /home/FINAL_PROJECT && /home/FINAL_PROJECT/venv/bin/python3 /home/FINAL_PROJECT/Regular_get_data.py


## 1.4 Развертывание и настройка Metabase

**Установка Docker**

    apt update
#

    apt install apt-transport-https ca-certificates curl software-properties-common
#
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg |  apt-key add -

# 

    add-apt-repository "deb [arch=amd64] https://download.docker.com/linux/ubuntu focal stable"
#
    apt install docker-ce

**Установка MetaBase**

    docker pull metabase/metabase:latest
#
    docker run -d -p 3000:3000 --name metabase metabase/metabase


**Установка  Nginx**
    
    apt install nginx

Добавление  данных в файл **nginx.conf**

    ets/nginx#  nano nginx.conf

    server {
        listen 3000;
        location \ {
            proxy_pass http:\\127.0.0.1:3000;
        }
    {

**Подключение к базе данных в MetaBase**

    Database type:  PostgreSQL
    Display name:   your_database_name
    Host:           Localhost
    Port:           5432
    Database name:  your_database
    Username:       your_postgres_user
    Password:       your_postgres_password
    
    Use an SSH-tunnel:ON
    SSH tunnel host: 79.174.85.23
    SSH tunnel port: 22
    SSH tunnel password: 8pbVXO0QuXNoZm4q

    
## 1.5 Создание дашборда для мониторинга метрик

В  MetaBase реализовано два дашборда 

[Дашборд с финансовыми показателями](http://79.174.85.23:3000/public/dashboard/5b3a1955-34a9-4fa5-9ff1-f44864e7d42a)

Скрипты: SQL\Sripts_for_Dash1.sql

[Дашборд с метриками вовлеченности](http://79.174.85.23:3000/public/dashboard/15776852-14bb-4159-844c-72537661bc05)

Скрипты: SQL\Sripts_for_Dash2.sql



