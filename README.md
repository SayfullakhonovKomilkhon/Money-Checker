# MoneyGramm

**MoneyGramm** — мобильное iOS-приложение для управления личными финансами с интеграцией Supabase. Позволяет отслеживать доходы и расходы, ставить финансовые цели, анализировать траты и экспортировать данные.

---

## Возможности

### Главная страница
- Отображение текущего баланса
- Круговая диаграмма: доходы, расходы, остаток
- Последние 4 транзакции с сортировкой по дате
- Модальные окна с деталями транзакций

### Транзакции
- Многошаговая форма добавления: сумма → тип → категория → описание
- Поддержка создания пользовательских категорий
- Автоматическое обновление баланса при добавлении
- Три метода ввода: ручной, автоматический, импорт

### История
- Полный список всех транзакций
- Фильтрация: все / доходы / расходы
- Детальные модальные окна для каждой записи

### Аналитика
- Текущий баланс и статистика
- Диаграммы доходов/расходов по периодам
- Группировка по дням и неделям

### Финансовые цели
- Список финансовых целей с прогрессом
- Два типа целей: основные (`goals`) и сберегательные (`savings_goals`)
- Добавление и отслеживание новых целей

### Настройки
- Аутентификация через Supabase Auth
- Профиль пользователя (имя, аватар)
- Выбор валюты (поддержка UZS, USD, EUR, RUB, KZT и других)
- Экспорт данных в CSV
- Демо-режим для работы без подключения к серверу

---

## Технологический стек

| Технология | Назначение |
|---|---|
| **Swift / SwiftUI** | Основной язык и UI-фреймворк |
| **Supabase SDK 2.29.3** | Backend: БД, аутентификация, real-time |
| **Swift Charts** | Диаграммы и визуализация данных |
| **Swift Package Manager** | Управление зависимостями |

**Минимальные требования:** iOS 18.0+, Xcode 16+

---

## Архитектура проекта

```
MoneyGramm/
├── MoneyGrammApp.swift              # Точка входа приложения
├── ContentView.swift                # Корневой роутинг (Login → Currency → Main)
│
├── Models/                          # Модели данных
│   ├── Transaction.swift            # Транзакция и TransactionWithCategory
│   ├── Category.swift               # Категории транзакций
│   ├── User.swift                   # Модель пользователя
│   ├── UserBalance.swift            # Баланс пользователя
│   ├── Goal.swift                   # Финансовые цели
│   ├── SavingsGoal.swift            # Сберегательные цели
│   ├── GoalProtocol.swift           # Общий протокол для целей
│   ├── Saving.swift                 # Модель сбережений
│   ├── Debt.swift                   # Модель долгов
│   ├── PlannedExpense.swift         # Запланированные расходы
│   └── Notification.swift           # Уведомления
│
├── Views/
│   ├── Screens/                     # Экраны приложения
│   │   ├── HomeView.swift           # Главная страница
│   │   ├── HistoryView.swift        # История транзакций
│   │   ├── AnalyticsView.swift      # Аналитика
│   │   ├── GoalsView.swift          # Финансовые цели
│   │   ├── SavingsView.swift        # Сбережения
│   │   ├── SettingsView.swift       # Настройки
│   │   ├── LoginView.swift          # Вход в систему
│   │   ├── MainTabView.swift        # Нижняя навигация (TabBar)
│   │   ├── AddTransactionView.swift # Добавление транзакции
│   │   ├── AddGoalView.swift        # Добавление цели
│   │   ├── GoalDetailView.swift     # Детали цели
│   │   ├── UpdateBalanceView.swift  # Обновление баланса
│   │   └── CurrencyPickerView.swift # Выбор валюты
│   │
│   └── Components/                  # Переиспользуемые компоненты
│       └── TransactionDetailView.swift
│
├── ViewModels/                      # Логика представлений
│   ├── HomeViewModel.swift
│   ├── HistoryViewModel.swift
│   └── GoalsViewModel.swift
│
├── Services/                        # Сервисы
│   ├── SupabaseManager.swift        # Менеджер Supabase (сеть + демо-данные)
│   ├── CurrencyManager.swift        # Менеджер валют
│   └── Config.swift                 # Конфигурация Supabase
│
└── Utils/                           # Утилиты
    ├── Theme.swift                  # Тема, цвета, UI-компоненты
    ├── Color+Extension.swift        # Расширение Color для hex
    └── DataRefreshNotifications.swift
```

---

## Схема базы данных (Supabase)

```
┌──────────────┐     ┌───────────────────┐     ┌──────────────┐
│    users      │     │   transactions     │     │  categories   │
├──────────────┤     ├───────────────────┤     ├──────────────┤
│ id (uuid) PK │◄────│ user_id (uuid) FK  │     │ id (uuid) PK │
│ full_name     │     │ category_id (uuid)─┼────►│ name          │
│ avatar_url    │     │ amount             │     │ icon          │
└──────┬───────┘     │ description        │     │ color         │
       │              │ transaction_type   │     │ user_id (uuid)│
       │              │ transaction_date   │     └──────────────┘
       │              │ input_method       │
       │              │ created_at         │
       │              └───────────────────┘
       │
       │         ┌──────────────┐     ┌───────────────┐
       │         │    goals      │     │ savings_goals  │
       │         ├──────────────┤     ├───────────────┤
       ├────────►│ user_id (FK) │     │ user_id (FK)  │◄───┐
       │         │ title         │     │ title          │    │
       │         │ target_amount │     │ target_amount  │    │
       │         │ current_amount│     │ current_amount │    │
       │         │ due_date      │     │ due_date       │    │
       │         └──────────────┘     └───────────────┘    │
       │                                                     │
       │         ┌───────────────┐                           │
       │         │ user_balance   │                           │
       │         ├───────────────┤                           │
       └────────►│ user_id (FK)  │                           │
                 │ amount         │                           │
                 └───────────────┘                           │
                                                              │
                                              ────────────────┘
```

---

## Установка и запуск

### Предварительные требования
- macOS 14+ (Sonoma)
- Xcode 16+
- Аккаунт [Supabase](https://supabase.com) (опционально — приложение работает в демо-режиме)

### Шаги

1. **Клонируйте репозиторий:**
   ```bash
   git clone https://github.com/SayfullakhonovKomilkhon/Money-Checker.git
   cd Money-Checker
   ```

2. **Откройте проект в Xcode:**
   ```bash
   open MoneyGramm.xcodeproj
   ```

3. **Дождитесь загрузки зависимостей:**
   Xcode автоматически скачает Supabase SDK через Swift Package Manager.

4. **Запустите приложение:**
   Выберите симулятор iPhone и нажмите `Cmd + R`.

Приложение запустится в **демо-режиме** с тестовыми данными. Для работы с реальной базой данных см. раздел ниже.

---

## Настройка Supabase (опционально)

Для подключения реальной базы данных:

1. Создайте проект в [Supabase Dashboard](https://app.supabase.com)

2. Обновите URL и ключ в `MoneyGramm/Services/Config.swift`:
   ```swift
   static let supabaseURL = "https://YOUR_PROJECT.supabase.co"
   static let supabaseAnonKey = "YOUR_ANON_KEY"
   ```

3. Создайте таблицы в SQL Editor Supabase — подробные инструкции в файле [`SUPABASE_TABLES_SETUP.md`](SUPABASE_TABLES_SETUP.md)

4. (Опционально) Вставьте тестовые данные из [`test_data.sql`](test_data.sql)

---

## Дизайн-система

Приложение использует собственную тему с glassmorphism-эффектами:

| Элемент | Цвет | Hex |
|---|---|---|
| Доход (Income) | Зелёный | `#00B894` |
| Расход (Expense) | Красный | `#FF6B6B` |
| Акцент | Фиолетовый | `#6C5CE7` |
| Teal | Бирюзовый | `#00CEC9` |
| Warm | Оранжевый | `#FDCB6E` |

Кастомные UI-компоненты: `GlassCard`, `GradientCard`, `AccentButton`, `SectionHeader`.

---

## Демо-режим

Приложение автоматически переключается в демо-режим, если:
- Нет подключения к Supabase
- Таблицы не созданы в базе данных
- Произошла ошибка аутентификации

В демо-режиме все данные хранятся в памяти и сбрасываются при перезапуске.

---

## Автор

**Сайфуллахонов Комилхон** — [@SayfullakhonovKomilkhon](https://github.com/SayfullakhonovKomilkhon)

---

## Лицензия

Этот проект распространяется для образовательных целей. Свяжитесь с автором для коммерческого использования.
