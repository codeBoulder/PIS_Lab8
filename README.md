# GrantSync · Модель C4

[![Docker · Structurizr](https://github.com/codeBoulder/PIS_Lab8/actions/workflows/structurizr.yml/badge.svg)](https://github.com/codeBoulder/PIS_Lab8/actions/workflows/structurizr.yml)

GrantSync координує підготовку грантової заявки, перевірку комплектності, рецензування та фіксацію підписаної версії.

## Запуск у Docker

Завантажте репозиторій і відкрийте термінал у каталозі з файлом compose.yaml. Для запуску потрібен Docker з підтримкою Linux-контейнерів та Docker Compose.

```sh
docker compose pull
docker compose run --rm --no-deps structurizr validate -workspace /usr/local/structurizr/workspace.dsl
docker compose up -d
```

У Linux, якщо каталог належить користувачу з UID або GID, відмінними від 1000, перед командами Compose виконайте `export LOCAL_UID=$(id -u) LOCAL_GID=$(id -g)`. У GitHub Actions ці параметри визначаються автоматично, а контейнеру надається окрема робоча копія моделі.

Відкрийте [Structurizr local](http://localhost:18080) і перейдіть до Diagrams. Після завершення виконайте `docker compose down`. Щоб змінити порт, задайте змінну середовища GRANTSYNC_PORT перед запуском.

Модель зберігається у [workspace.dsl](workspace.dsl), координати блоків і ліній — у [workspace.json](workspace.json). Залиште обидва файли поруч із каталогами [docs](docs/) та [adr](adr/). У compose.yaml зафіксовано образ structurizr/structurizr за SHA-256. GitHub Actions перевіряє файл моделі й запускає Structurizr local у тимчасовому контейнері.

## Подання

| Ключ | Зміст |
| --- | --- |
| [Context](diagrams/8.1_Context.svg) | Сім ролей, GrantSync і чотири зовнішні системи |
| [Containers](diagrams/8.2_Containers.svg) | Вебінтерфейс, API, база заявок і архів квитанцій |
| [Components](diagrams/8.3_Components.svg) | Десять компонентів API у трьох шарах |
| [UC12](diagrams/8.4_UC12.svg) | Одинадцять кроків підписання та фіксації версії |
| [ProductionView](diagrams/8.5_ProductionView.svg) | Розташування чотирьох екземплярів контейнерів |

## Експорт

Усі п’ять SVG у таблиці експортовано зі Structurizr у світлому режимі. Для перевірки відкрийте [Inspections](http://localhost:18080/workspace/1/inspections). Щоб зберегти потрібне подання, у [Diagrams](http://localhost:18080/workspace/1/diagrams) виберіть Export diagram and key/legend to PNG/SVG. 

Після зміни моделі або її опису GitHub Actions запускає Docker Compose на порту 8080 тимчасової машини, перевіряє синтаксис і формує архів GrantSync-Structurizr. У ньому є PNG і SVG для кожного подання та його легенди. Завантажити архів можна в розділі Artifacts успішного запуску. Завдання не змінює файли гілки main. Для повторного запуску вручну відкрийте [Actions](https://github.com/codeBoulder/PIS_Lab8/actions/workflows/structurizr.yml) і виберіть Run workflow.

## Архітектурні рішення

1. **ADR-01.** Сервер організовано як модульний моноліт. Модулі редагування, підписання та супроводу використовують спільні правила доступу.
2. **ADR-02.** MariaDB зберігає номер версії й етап заявки в одній транзакції. Повторне підтвердження того самого результату не повинно створювати ще одну версію.
3. **ADR-03.** Квитанція засвідчує перевірку конкретного підпису. Лише успішний запис фінальної версії завершує сценарій.
4. **ADR-04.** ORCID використовується для читання. Недоступність профілю не знищує введений текст. Великі матеріали зберігаються у зовнішньому сховищі.
