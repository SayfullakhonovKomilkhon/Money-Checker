# MoneyGramm iOS App - Project Brief

## Project Overview
MoneyGramm - это мобильное приложение для управления личными финансами с полной интеграцией Supabase. Приложение позволяет отслеживать доходы, расходы, ставить финансовые цели и анализировать траты.

## Core Requirements

### 1. Главная страница (Home)
- Отображение текущего баланса (user_balance.amount)
- Круговая диаграмма: доход (синий), расход (красный), остаток (зелёный)
- Последние 4 транзакции (expenses) с сортировкой по дате
- Модальные окна с деталями транзакций и кнопкой редактирования

### 2. Добавление транзакций
- Многошаговая форма: сумма → тип → категория → описание
- Поддержка создания новых категорий
- Автоматическое обновление баланса

### 3. История транзакций
- Полный список всех транзакций
- Фильтрация: все/доходы/расходы
- Детальные модальные окна

### 4. Аналитика
- Текущий баланс
- Диаграммы доходов/расходов по периодам
- Группировка по дням/неделям

### 5. Цели (Goals)
- Список финансовых целей
- Поддержка двух типов целей (goals + savings_goals)
- Добавление новых целей

### 6. Настройки
- Supabase аутентификация
- Профиль пользователя (имя, аватар)
- Экспорт данных в CSV
- Выход из системы

## Database Schema (Supabase)
- `users`: full_name, avatar_url
- `user_balance`: amount, user_id
- `transactions`: amount, description, transaction_date, category_id, type, input_method, user_id
- `categories`: name, icon, color, user_id
- `goals`: title, target_amount, current_amount, due_date, user_id
- `savings_goals`: title, target_amount, current_amount, due_date, user_id

## Technical Stack
- iOS (SwiftUI)
- Supabase SDK
- Charts framework для диаграмм
- Authentication через Supabase Auth

## Key Features
- Полная оффлайн/онлайн синхронизация
- Real-time обновления данных
- Интуитивный пользовательский интерфейс
- Безопасная аутентификация
- Экспорт данных 