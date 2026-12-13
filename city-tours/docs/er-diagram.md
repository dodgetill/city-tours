# ER-диаграмма базы данных city_tours

Диаграмма написана на Mermaid. Её можно открыть на https://mermaid.live (вставить код, затем Actions → PNG/SVG)
или просматривать прямо в GitHub/GitLab. Для пояснительной записки сохраните картинку из mermaid.live.

```mermaid
erDiagram
    users ||--o| guide_profiles : "профиль гида"
    categories ||--o{ excursions : "содержит"
    excursions ||--o{ excursion_images : "фотографии"
    excursions ||--o{ tour_groups : "проводится"
    guide_profiles ||--o{ tour_groups : "ведёт"
    tour_groups ||--o{ bookings : "записи"
    users ||--o{ bookings : "записывается"

    users {
        int id PK
        varchar email UK
        varchar password_hash
        varchar full_name
        varchar phone
        enum role
        datetime created_at
    }
    guide_profiles {
        int user_id PK, FK
        text bio
        tinyint experience_years
    }
    categories {
        int id PK
        varchar name UK
    }
    excursions {
        int id PK
        int category_id FK
        varchar title
        text description
        smallint duration_min
        decimal price
        varchar meeting_point
        boolean is_active
    }
    excursion_images {
        int id PK
        int excursion_id FK
        varchar file_path
        enum mime_type
        int size_bytes
        datetime uploaded_at
    }
    tour_groups {
        int id PK
        int excursion_id FK
        int guide_id FK, UK "уникально вместе с starts_at"
        datetime starts_at UK "уникально вместе с guide_id"
        smallint capacity
        enum status
    }
    bookings {
        int id PK
        int group_id FK, UK "уникально вместе с user_id и active_flag"
        int user_id FK, UK "уникально вместе с group_id и active_flag"
        tinyint seats
        decimal price_per_seat
        enum status
        datetime created_at
        tinyint active_flag UK "вычисляемый: NULL у отменённой записи"
    }
```

## Правила, которые выполняет сама база

| Что | Как |
| --- | --- |
| Турист записан в группу не более одного раза | уникальный индекс `uq_active_booking (group_id, user_id, active_flag)`; `active_flag` вычисляется и равен NULL у отменённой записи |
| Профиль гида только у пользователя с ролью `guide` | триггер `trg_guide_profiles_role` |
| Нельзя снять роль `guide`, пока есть профиль гида | триггер `trg_users_keep_guide_role` |
| Гид не ведёт две пересекающиеся по времени экскурсии | триггеры `trg_tour_groups_no_overlap_ins` и `..._upd` (начало + длительность экскурсии) |
| Размер фото не больше 5 МБ, допустимые типы JPEG/PNG/WebP | `CHECK` и `ENUM` в `excursion_images` |
| Положительные цена, длительность, вместимость, от 1 до 10 мест в записи | ограничения `CHECK` |

Лимит мест в группе (сумма мест в неотменённых записях не больше `capacity`) проверяет сервер в транзакции
с блокировкой строки группы (`SELECT ... FOR UPDATE`), см. `server/src/bookings/bookings.service.ts`.
Длительность экскурсии при её изменении тоже проверяет сервер: триггеры срабатывают только на изменение групп.
