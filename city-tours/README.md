# Городские экскурсии

Курсовой проект: запись на экскурсии по городу с ограничением мест в группе.
Роли: турист, гид, администратор. NestJS + TypeORM + MySQL, клиент на Vue 3.

```
city-tours/
├── database/   city_tours.sql (структура + тестовые данные), dump.sql (дамп)
├── docs/       ER-диаграмма, соответствие требованиям
├── server/     NestJS REST API, Swagger, Postman-коллекция (server/postman)
└── client/     Vue 3 + Vite
```

## Что нужно установить
Node.js 22 LTS и MySQL 8 (подойдёт также MariaDB из XAMPP).

## Запуск

**1. База данных.** Выполните `database/city_tours.sql` целиком (MySQL Workbench: File → Open SQL Script, затем Ctrl+Shift+Enter;
phpMyAdmin: вкладка «Импорт»; командная строка: `mysql -u root -p --default-character-set=utf8mb4 < database/city_tours.sql`).
Скрипт сам пересоздаёт базу `city_tours`. Даты тестовых групп считаются от текущего дня.
Готовый дамп того же содержимого: `database/dump.sql`.

**2. Сервер.**
```
cd server
npm install --legacy-peer-deps
cp .env.example .env        # впишите DB_PASSWORD и JWT_SECRET (не короче 32 символов)
npm run start:dev
```
Сервер: http://localhost:3000, Swagger: http://localhost:3000/docs.

**3. Клиент.**
```
cd client
npm install --legacy-peer-deps
npm run dev
```
Сайт: http://localhost:5173.

## Тестовые пользователи
| Роль | Логин | Пароль |
| --- | --- | --- |
| Администратор | admin@test.ru | Admin123! |
| Гид | guide1@test.ru … guide4@test.ru | Guide123! |
| Турист | tourist1@test.ru … tourist8@test.ru | Tourist123! |

## Проверки качества (папка server)
```
npx tsc --noEmit     # типы
npm run lint         # линтер
npm test             # модульные тесты
npm run test:api     # автотесты Postman (Newman); сервер и база должны быть запущены
```
Коллекцию можно открыть и в Postman: `server/postman/city-tours.postman_collection.json`
(окружение `city-tours.postman_environment.json`; в Settings → Working directory укажите папку `server/postman`,
там лежат файлы для проверки загрузки). Запускайте коллекцию целиком: запросы передают друг другу id.
После прогона в базе остаются скрытые и отменённые тестовые записи; чтобы вернуть чистые данные, заново выполните `city_tours.sql`.

## Дополнительно
- Загруженные фото хранятся в `server/uploads` (в git не входят).
- CORS открыт для любых адресов: так задумано для разработки.
- ER-диаграмма и правила базы: `docs/er-diagram.md`, соответствие требованиям: `docs/requirements-checklist.md`.
