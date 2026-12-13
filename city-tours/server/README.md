# Городские экскурсии: сервер (NestJS + TypeORM + MySQL/MariaDB)

Запуск и общие сведения: см. корневой `README.md`. Кратко:
```
npm install --legacy-peer-deps
cp .env.example .env     # DB_PASSWORD, JWT_SECRET
npm run start:dev        # http://localhost:3000, Swagger: /docs
```
База создаётся скриптом `../database/city_tours.sql`.

## Эндпоинты
| Метод | Путь | Доступ |
|---|---|---|
| POST | /auth/register, /auth/login | все |
| GET | /auth/me | авторизованные |
| GET | /groups (поиск, фильтры, страницы), /categories, /excursions/:id | все |
| POST, GET, PATCH | /bookings, /bookings/my, /bookings/:id/cancel | турист |
| GET | /guide/groups | гид |
| PATCH | /guide/groups/:id/complete | гид |
| GET | /users | админ |
| GET, POST | /admin/guides | админ |
| DELETE | /admin/guides/:id | админ |
| GET, POST | /admin/categories | админ |
| PATCH, DELETE | /admin/categories/:id | админ |
| GET, POST | /admin/excursions | админ |
| PATCH, DELETE | /admin/excursions/:id | админ |
| GET, POST | /admin/groups | админ |
| PATCH, DELETE | /admin/groups/:id | админ |
| PATCH | /admin/groups/:id/cancel | админ |
| GET, POST | /admin/excursions/:id/images (multipart, поле `file`, JPEG/PNG/WebP до 5 МБ) | админ |
| DELETE | /admin/images/:id | админ |

Удаление: экскурсия с группами не удаляется, а скрывается (`result: "deactivated"`); группа с записями не удаляется (её отменяют);
гид и категория удаляются, только если на них ничего не ссылается.

## Проверки
`npx tsc --noEmit`, `npm run lint`, `npm test` (модульные), `npm run test:api` (Newman; нужны запущенные сервер и база).
