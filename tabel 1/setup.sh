#!/bin/bash

# Настройки подключения к SFTP
SFTP_USER=server
SFTP_HOST=192.168.0.212
SFTP_PATH="/run/media/server/D/ТЭСИС-26/Задания Табель"
TABLES_FILE="Табель СПО СВО осень26 ТЭСИС-26, ОИБ-26, ИС-24, ОИБ-24.docx"

# Создаем локальную структуру проекта
mkdir -p attendance-system
cd attendance-system

# Создаем основные директории
mkdir -p \
    src/ \
    src/controllers \
    src/services \
    src/components \
    public/ \
    public/css \
    public/js \
    data/ \
    data/templates \
    data/reports \
    config/

# Создаем конфигурационные файлы
touch config/config.json
touch config/secrets.json

# Создаем основные файлы приложения
touch index.html
touch package.json
touch README.md

# Создаем файлы для работы с SFTP
touch src/services/SFTPService.js
touch src/controllers/TabelController.js

# Создаем структуру для хранения данных
mkdir -p data/tabels

# Создаем шаблон табеля
cat << EOF > data/templates/tabel_template.html
<!DOCTYPE html>
<html>
<head>
    <title>Табель посещаемости</title>
</head>
<body>
    <h1>Табель посещаемости групп</h1>
    <table border="1">
        <thead>
            <tr>
                <th>Группа</th>
                <th>Студент</th>
                <th>Присутствовал</th>
                <th>Отсутствовал</th>
                <th>На больничном</th>
            </tr>
        </thead>
        <tbody>
            <!-- Данные будут добавлены скриптом -->
        </tbody>
    </table>
</body>
</html>
EOF

# Функция подключения к SFTP
sftp_connect() {
    sftp ${SFTP_USER}@${SFTP_HOST}:${SFTP_PATH}
}

# Функция загрузки файла табеля
download_tabel() {
    sftp ${SFTP_USER}@${SFTP_HOST} <<EOF
    cd ${SFTP_PATH}
    get "${TABLES_FILE}" "./data/tabels/${TABLES_FILE}"
    quit
EOF
}

# Загружаем файл табеля
download_tabel

# Создаем package.json
cat << EOF > package.json
{
    "name": "attendance-system",
    "version": "1.0.0",
    "dependencies": {
        "axios": "^1.0.0",
        "lodash": "^4.17.21",
        "exceljs": "^4.3.0"
    },
    "scripts": {
        "start": "node src/index.js",
        "build": "webpack --mode production"
    }
}
EOF

echo "Структура проекта создана успешно!"
echo "Для начала работы выполните:"
echo "1. npm install"
echo "2. npm run start"

# Устанавливаем права доступа
chmod +x src/*.js
chmod +x public/*.js

