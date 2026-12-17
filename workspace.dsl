workspace "GrantSync" "Підготовка та перевірка готовності грантових заявок" {
  !impliedRelationships false
  model {
    lead = person "Керівник заявки" "Координує підготовку"
    manager = person "Грантовий менеджер" "Визначає умови конкурсу"
    author = person "Дослідник" "Готує науковий розділ"
    partner = person "Представник партнера" "Надає матеріали й підписує"
    fin = person "Фінансовий фахівець" "Уточнює бюджет"
    rev = person "Внутрішній рецензент" "Оцінює готовність"
    admin = person "Адміністратор" "Керує обліковими записами"
    portal = softwareSystem "Портал конкурсу" "Публікує умови й шаблони" "External"
    orcid = softwareSystem "ORCID" "Надає дані профілю" "External"
    kep = softwareSystem "Сервіс КЕП" "Накладає й перевіряє підпис" "External"
    cloud = softwareSystem "Хмарне сховище" "Зберігає файли партнерів" "External"
    gs = softwareSystem "GrantSync" "Координує підготовку грантових заявок" {
      !docs docs
      !adrs adr
      web = container "Вебінтерфейс" "Форми учасників" "TypeScript, React" "Browser"
      db = container "База заявок" "Вісім таблиць заявки" "MariaDB, InnoDB" "Database"
      vault = container "Архів квитанцій" "Докази перевірки КЕП" "S3 Object Lock" "Storage"
      api = container "API заявок" "Застосовує правила заявки" "Java, Spring Boot" {
        group "Представлення" {
          gate = component "Вхід і маршрути" "Перевіряє роль і доступ" "Spring MVC"
        }
        group "Застосунок і домен" {
          manage = component "Супровід заявки" "Контролює готовність" "Java"
          edit = component "Редагування" "Перевіряє текст розділу" "Java"
          sign = component "Підписання" "Фіксує фінальну версію" "Java"
        }
        group "Інфраструктура" {
          calls = component "Адаптер конкурсу" "Імпортує шаблони" "HTTP Client"
          files = component "Адаптер файлів" "Передає документи" "HTTP Client"
          repo = component "Сховище заявок" "Виконує транзакції" "JDBC"
          profile = component "Адаптер ORCID" "Читає профіль" "HTTP Client"
          cert = component "Адаптер КЕП" "Отримує підпис" "HTTP Client"
          audit = component "Архівування квитанцій" "Фіксує доказ перевірки" "S3 SDK"
        }
      }
    }
    lead -> gs "Розподіляє розділи" "Кабінет"
    manager -> gs "Задає вимоги" "Кабінет"
    author -> gs "Редагує розділ" "Редактор"
    partner -> gs "Підписує пакет" "Кабінет"
    fin -> gs "Уточнює суми" "Форма бюджету"
    rev -> gs "Подає висновок" "Кабінет"
    admin -> gs "Призначає ролі" "Панель керування"
    gs -> portal "Отримує умови" "Імпорт"
    gs -> orcid "Читає профіль" "Запит"
    gs -> kep "Запитує підпис" "Запит"
    gs -> cloud "Передає файли" "Обмін"
    lead -> web "Розподіляє розділи" "HTTPS"
    manager -> web "Задає вимоги" "HTTPS"
    author -> web "Редагує розділ" "HTTPS"
    partner -> web "Підписує пакет" "HTTPS"
    fin -> web "Уточнює суми" "HTTPS"
    rev -> web "Подає висновок" "HTTPS"
    admin -> web "Призначає ролі" "HTTPS"
    web -> partner "Показує результат" "Екран"
    web -> api "Передає запити" "JSON / HTTPS"
    api -> web "Повертає стан" "JSON / HTTPS"
    api -> db "Читає й записує" "SQL / TLS"
    api -> vault "Архівує квитанцію" "S3 / HTTPS"
    api -> portal "Читає умови" "GET / HTTPS"
    api -> orcid "Читає профіль" "GET / HTTPS"
    api -> kep "Підписує пакет" "HTTPS"
    api -> cloud "Передає файли" "HTTPS"
    web -> gate "Подає запит" "HTTPS"
    gate -> manage "Передає дію" "Java"
    gate -> edit "Подає зміни" "Java"
    gate -> sign "Передає згоду" "Java"
    manage -> calls "Запитує умови" "Java"
    manage -> files "Надає файл" "Java"
    manage -> repo "Оновлює стан" "Java"
    edit -> repo "Зберігає текст" "Java"
    edit -> profile "Імпортує дані" "Java"
    sign -> repo "Фіксує версію" "Java"
    sign -> cert "Запитує КЕП" "Java"
    sign -> audit "Архівує доказ" "Java"
    calls -> portal "Читає умови" "HTTPS"
    files -> cloud "Передає файл" "HTTPS"
    repo -> db "Записує дані" "SQL / TLS"
    profile -> orcid "Читає дані" "HTTPS"
    cert -> kep "Накладає КЕП" "HTTPS"
    audit -> vault "Пише квитанцію" "S3 / HTTPS"
    prod = deploymentEnvironment "Production" {
      deploymentNode "Пристрій учасника" "Робоче місце" "ПК або смартфон" {
        deploymentNode "Браузер" "Виконує інтерфейс" "Chrome, Firefox" {
          containerInstance web
        }
      }
      deploymentNode "Приватна мережа" "Серверна частина" "TCP/IP" {
        deploymentNode "Сервер застосунку" "Обробляє запити" "Linux, JVM" {
          containerInstance api
        }
        deploymentNode "Сегмент даних" "Доступ за роллю API" "VLAN" {
          deploymentNode "Сервер БД" "Виконує транзакції" "Linux, MariaDB" {
            containerInstance db
          }
          deploymentNode "Вузол архіву" "Захищає квитанції" "MinIO, Object Lock" {
            containerInstance vault
          }
        }
      }
    }
  }
  views {
    systemContext gs "Context" "Системний контекст GrantSync" {
      include *
    }
    container gs "Containers" "Контейнери GrantSync" {
      include *
    }
    component api "Components" "Компоненти API заявок" {
      include *
    }
    dynamic gs "UC12" "UC-12. Підписати й зафіксувати фінальну версію" {
      1: partner -> web "Обирає пакет"
      2: web -> api "Запитує допуск"
      3: api -> db "Читає заявку і права"
      4: api -> web "Надає допуск"
      5: partner -> web "Підтверджує КЕП"
      6: web -> api "Передає згоду"
      7: api -> kep "Запитує підпис і перевірку"
      8: api -> vault "Зберігає квитанцію"
      9: api -> db "Фіксує версію та етап"
      10: api -> web "Повертає номер версії"
      11: web -> partner "Показує підписану версію"
    }
    deployment gs prod "ProductionView" "Розгортання GrantSync у Production" {
      include *
    }
    properties {
      "structurizr.metadata" "false"
      "structurizr.description" "false"
      "structurizr.title" "false"
    }
    styles {
      element "Element" {
        color #ffffff
        stroke #555555
        metadata true
        width 420
        height 266
        fontSize 30
      }
      element "Person" {
        shape Person
        height 360
        background #08427b
      }
      element "Software System" {
        background #2167a5
      }
      element "External" {
        background #626c77
      }
      element "Container" {
        background #2167a5
      }
      element "Browser" {
        shape WebBrowser
      }
      element "Database" {
        shape Cylinder
      }
      element "Storage" {
        shape Folder
      }
      element "Component" {
        background #c2def5
        color #000000
      }
      element "Deployment Node" {
        color #000000
        background #ffffff
      }
      relationship "Relationship" {
        style solid
        fontSize 29
        width 300
        thickness 3
        color #555555
      }
    }
  }
  configuration {
    scope softwaresystem
  }
}
