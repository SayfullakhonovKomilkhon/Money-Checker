# Активный контекст - MoneyGramm

## Текущая задача
Подключение отображения транзакций из Supabase таблицы `transactions`

## Проблема
Приложение работает в демо-режиме, потому что:
1. **Supabase SDK подключен** к проекту (версия 2.29.3)
2. **Конфигурация настроена** правильно (URL и ключи)
3. **Код готов** для работы с Supabase
4. **НО таблицы в Supabase не созданы** или не настроены правильно

## Диагностика
- Добавлены отладочные методы в `SupabaseManager`:
  - `testSupabaseConnection()` - тестирует подключение к Supabase
  - `checkTablesExist()` - проверяет существование таблиц
- Обновлен `checkAuthStatus()` для диагностики проблем
- Приложение автоматически переключается на демо-режим при ошибках подключения

## Решение
Создан файл `SUPABASE_TABLES_SETUP.md` с полными инструкциями по настройке:

### Что нужно сделать:
1. **Открыть Supabase Dashboard** (проект: `mychlqklujobmqjwwpol`)
2. **Создать таблицы** через SQL Editor:
   - `users` (расширение auth.users)
   - `user_balance` (баланс пользователя)
   - `categories` (категории транзакций)
   - `transactions` (транзакции)
   - `goals` (финансовые цели)
   - `savings_goals` (сберегательные цели)
3. **Настроить RLS политики** для безопасности
4. **Добавить временные политики** для демо-режима
5. **Вставить тестовые данные** из `test_data.sql`

### Структура таблицы transactions:
- `id` (uuid) - первичный ключ
- `user_id` (uuid) - ссылка на пользователя
- `category_id` (uuid) - ссылка на категорию
- `amount` (numeric) - сумма транзакции
- `description` (text) - описание
- `transaction_type` (text) - "income" или "expense"
- `input_method` (text) - "manual", "automatic", "import"
- `transaction_date` (timestamp) - дата транзакции
- `created_at` (timestamp) - дата создания записи

## Текущий статус
- ✅ Supabase SDK подключен
- ✅ Конфигурация настроена
- ✅ Код готов для работы с Supabase
- ❌ Таблицы в Supabase не созданы
- ❌ Приложение работает в демо-режиме

## Следующие шаги
1. Выполнить инструкции из `SUPABASE_TABLES_SETUP.md`
2. Создать таблицы в Supabase
3. Добавить тестовые данные
4. Протестировать подключение
5. Убедиться, что транзакции загружаются из Supabase

## Важные файлы
- `MoneyGramm/Services/SupabaseManager.swift` - основной менеджер Supabase
- `MoneyGramm/Services/Config.swift` - конфигурация Supabase
- `SUPABASE_TABLES_SETUP.md` - инструкции по настройке
- `test_data.sql` - тестовые данные 