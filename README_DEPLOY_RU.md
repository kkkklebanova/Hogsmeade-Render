# Hogsmeade — лабораторная работа №5
## Развёртывание C++ REST API и PostgreSQL на Render

В комплекте подготовлены Dockerfile, переносимый CMakeLists.txt, конфигурация Render Blueprint, SQL-скрипты и отдельная статическая Swagger UI-страница.

## 1. Что потребуется

- аккаунт GitHub;
- аккаунт Render;
- репозиторий GitHub с файлами этой папки в корне;
- браузер и терминал CLion на macOS.

## 2. Загрузка проекта в GitHub

1. Распакуйте архив `Hogsmeade-Render.zip`.
2. Создайте на GitHub новый пустой репозиторий, например `hogsmeade-lab5`.
3. Откройте Terminal в CLion и перейдите в папку распакованного проекта. Команды ниже выполняются именно там:

```bash
git init
git add .
git commit -m "Prepare Hogsmeade for Render deployment"
git branch -M main
git remote add origin https://github.com/ВАШ_ЛОГИН/hogsmeade-lab5.git
git push -u origin main
```

Если Git сообщает, что `origin` уже существует, используйте:

```bash
git remote set-url origin https://github.com/ВАШ_ЛОГИН/hogsmeade-lab5.git
git push -u origin main
```

## 3. Создание сервисов Render

1. Откройте https://dashboard.render.com/ и войдите в аккаунт.
2. Нажмите **New → Blueprint**.
3. Подключите GitHub и выберите репозиторий `hogsmeade-lab5`, ветку `main`.
4. Render прочитает `render.yaml`. Проверьте, что в списке есть три ресурса:
   - `hogsmeade-api` — Docker web service;
   - `hogsmeade-swagger` — статическая Swagger UI-страница;
   - `hogsmeade-db` — PostgreSQL.
5. Подтвердите создание (**Apply / Deploy Blueprint**).
6. Дождитесь окончания сборки API и публикации Swagger. При ошибке откройте **Logs** у `hogsmeade-api`.

В `render.yaml` секрет `HOGSMEADE_API_KEY` генерируется Render автоматически, а `DATABASE_URL` берётся из созданной базы. Не публикуйте эти значения в отчёте или GitHub.

## 4. Инициализация PostgreSQL

После создания базы нужно один раз выполнить SQL-скрипты. В Render откройте ресурс `hogsmeade-db` → **Connect** и скопируйте **External Database URL**. На Mac установите клиент PostgreSQL, если его ещё нет:

```bash
brew install libpq
```

В терминале перейдите в корень распакованного проекта. Вставьте URL в переменную окружения (не отправляйте его в чат и не добавляйте в Git):

```bash
export DATABASE_URL='ВСТАВЬТЕ_EXTERNAL_DATABASE_URL'
```

Затем выполните по очереди:

```bash
/opt/homebrew/opt/libpq/bin/psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f db/01_schema.sql
/opt/homebrew/opt/libpq/bin/psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f db/02_seed.sql
/opt/homebrew/opt/libpq/bin/psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f db/03_demo_passwords.sql
```

Если `psql` находится в другом месте, проверьте путь командой `which psql` и используйте найденный путь. Скрипты схемы и начальных данных выполняются только один раз на новой пустой базе. Не запускайте их повторно поверх уже заполненной БД.

После импорта откройте `hogsmeade-api` → **Manual Deploy → Deploy latest commit** или перезапустите сервис, затем проверьте логи.

## 5. Настройка Swagger URL

1. В Render откройте `hogsmeade-api` и скопируйте его публичный адрес вида `https://hogsmeade-api-XXXX.onrender.com`.
2. В локальной копии проекта откройте `openapi.yaml` и `swagger/openapi.yaml`.
3. В обоих файлах замените `https://YOUR-RENDER-SERVICE.onrender.com/api/v1` на `https://ВАШ-АДРЕС-API.onrender.com/api/v1`.
4. Сохраните и отправьте изменения в GitHub:

```bash
git add openapi.yaml swagger/openapi.yaml
git commit -m "Set deployed API URL in OpenAPI spec"
git push
```

5. Render автоматически обновит Swagger static site. Публичный адрес Swagger будет указан в ресурсе `hogsmeade-swagger` → **Settings / URL** и будет иметь вид `https://hogsmeade-swagger-XXXX.onrender.com`.

## 6. Проверка после развёртывания

Откройте в браузере:

```text
https://ВАШ-АДРЕС-API.onrender.com/api/v1/health
https://ВАШ-АДРЕС-API.onrender.com/api/v1/sections
https://ВАШ-АДРЕС-API.onrender.com/api/v1/items
```

Проверка через терминал:

```bash
curl -i https://ВАШ-АДРЕС-API.onrender.com/api/v1/health
curl -i https://ВАШ-АДРЕС-API.onrender.com/api/v1/sections
curl -i https://ВАШ-АДРЕС-API.onrender.com/api/v1/items
```

Ожидаемый результат: HTTP 200 и JSON. Первый запрос к бесплатному Render Web Service после простоя может выполняться около минуты: бесплатный сервис засыпает после 15 минут без входящих запросов.

## 7. Учебные аккаунты

После успешного выполнения `db/03_demo_passwords.sql` у демонстрационных аккаунтов одинаковый учебный пароль: `Hogsmeade123!`.

| Роль | Email | ФИО |
|---|---|---|
| ADMIN | admin@hogsshop.example | Смирнова Елена Викторовна |
| OPERATOR | operator@hogsshop.example | Орлов Дмитрий Сергеевич |
| USER | ivanov@hogsshop.example | Иванов Иван Иванович |
| USER | petrova@hogsshop.example | Петрова Анна Олеговна |
| USER | sidorov@hogsshop.example | Сидоров Алексей Петрович |
| USER | kuznetsov@hogsshop.example | Кузнецов Игорь Николаевич |

Это демонстрационные данные лабораторной. У Сидорова email не подтверждён, аккаунт Кузнецова заблокирован. Для публичной демонстрации лучше после проверки сменить учебные пароли и не использовать эти аккаунты в реальном приложении.

## 8. Скриншоты для отчёта

Сделайте скриншоты:
1. GitHub — файлы проекта, включая Dockerfile и render.yaml.
2. Render Blueprint — три созданных ресурса.
3. Render — успешный Deploy / Build Logs сервиса `hogsmeade-api`.
4. Render — созданная PostgreSQL база.
5. SQL-клиент — таблицы/данные в базе после импорта.
6. Браузер — ответ `/api/v1/health` со статусом 200.
7. Браузер — ответ `/api/v1/sections`.
8. Браузер — ответ `/api/v1/items`.
9. Публичная Swagger UI-страница с методами API.
10. Swagger — успешный запрос к развёрнутому серверу.

## 9. Ограничения бесплатного Render

Бесплатный web service засыпает после 15 минут без входящих запросов и обычно просыпается примерно за минуту. Бесплатная PostgreSQL Render действует 30 дней, имеет лимит хранения 1 ГБ и не предназначена для production. Это важно указать в отчёте. Если база уже создана, следите за сроком её действия и заранее сохраните экспорт.

## 10. Что изменено для удалённого запуска

- приложение читает `DATABASE_URL` (или локальные `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`);
- порт HTTP-сервера берётся из `PORT`;
- секрет административного API-ключа читается из `HOGSMEADE_API_KEY`;
- добавлена обработка CORS preflight для запросов Swagger UI;
- CMake больше не использует локальные пути Homebrew;
- Dockerfile собирает приложение в Linux-контейнере.

**Важно:** не отправляйте в GitHub `.env`, пароль базы, External Database URL или значение `HOGSMEADE_API_KEY`. В этом комплекте секреты не записаны в исходники.
