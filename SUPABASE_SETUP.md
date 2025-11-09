# Настройка Supabase для MoneyGramm

## 1. Создание проекта Supabase

1. Перейдите на [supabase.com](https://supabase.com)
2. Создайте новый проект
3. Получите URL проекта и анонимный ключ

## 2. Обновление конфигурации

Откройте файл `MoneyGramm/Services/Config.swift` и замените значения:

```swift
enum Config {
    static let supabaseURL = "YOUR_SUPABASE_URL"
    static let supabaseAnonKey = "YOUR_SUPABASE_ANON_KEY"
}
```

## 3. Добавление Supabase SDK

1. В Xcode: File → Add Package Dependencies
2. Введите URL: `https://github.com/supabase/supabase-swift`
3. Выберите последнюю версию
4. Добавьте пакет в проект

## 4. Создание таблиц базы данных

Выполните следующие SQL команды в Supabase SQL Editor:

```sql
-- Таблица пользователей (расширение auth.users)
CREATE TABLE public.users (
    id UUID REFERENCES auth.users NOT NULL PRIMARY KEY,
    full_name TEXT,
    avatar_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Баланс пользователя
CREATE TABLE public.user_balance (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) NOT NULL,
    amount DECIMAL(15,2) DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Категории
CREATE TABLE public.categories (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) NOT NULL,
    name TEXT NOT NULL,
    icon TEXT NOT NULL,
    color TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Транзакции
CREATE TABLE public.transactions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    description TEXT NOT NULL,
    transaction_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    category_id UUID REFERENCES public.categories(id) NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
    input_method TEXT NOT NULL CHECK (input_method IN ('manual', 'automatic', 'import')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Цели
CREATE TABLE public.goals (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) NOT NULL,
    title TEXT NOT NULL,
    target_amount DECIMAL(15,2) NOT NULL,
    current_amount DECIMAL(15,2) DEFAULT 0,
    due_date DATE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Сберегательные цели
CREATE TABLE public.savings_goals (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) NOT NULL,
    title TEXT NOT NULL,
    target_amount DECIMAL(15,2) NOT NULL,
    current_amount DECIMAL(15,2) DEFAULT 0,
    due_date DATE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

## 5. Настройка Row Level Security (RLS)

```sql
-- Включить RLS для всех таблиц
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_balance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.savings_goals ENABLE ROW LEVEL SECURITY;

-- Политики для users
CREATE POLICY "Users can view own data" ON public.users
    FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own data" ON public.users
    FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own data" ON public.users
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Политики для user_balance
CREATE POLICY "Users can view own balance" ON public.user_balance
    FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update own balance" ON public.user_balance
    FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own balance" ON public.user_balance
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Политики для categories
CREATE POLICY "Users can view own categories" ON public.categories
    FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own categories" ON public.categories
    FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own categories" ON public.categories
    FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own categories" ON public.categories
    FOR DELETE USING (auth.uid() = user_id);

-- Политики для transactions
CREATE POLICY "Users can view own transactions" ON public.transactions
    FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own transactions" ON public.transactions
    FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own transactions" ON public.transactions
    FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own transactions" ON public.transactions
    FOR DELETE USING (auth.uid() = user_id);

-- Политики для goals
CREATE POLICY "Users can view own goals" ON public.goals
    FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own goals" ON public.goals
    FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own goals" ON public.goals
    FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own goals" ON public.goals
    FOR DELETE USING (auth.uid() = user_id);

-- Политики для savings_goals
CREATE POLICY "Users can view own savings goals" ON public.savings_goals
    FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own savings goals" ON public.savings_goals
    FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own savings goals" ON public.savings_goals
    FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own savings goals" ON public.savings_goals
    FOR DELETE USING (auth.uid() = user_id);
```

## 6. Триггеры для автоматического обновления

```sql
-- Триггер для обновления updated_at в user_balance
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_user_balance_updated_at
    BEFORE UPDATE ON public.user_balance
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
```

## 7. Добавление тестовых данных

Для демонстрации работы приложения выполните SQL скрипт из файла `test_data.sql` в Supabase SQL Editor. Этот скрипт создаст:

- Демо-пользователя с ID: `79594d62-5472-4d5a-8743-86788f8b8b8b`
- Баланс пользователя: 10800.00 RUB
- Категории транзакций
- Тестовые транзакции
- Финансовые цели

## 8. Настройка для демо-режима

Для работы в демо-режиме без аутентификации добавьте временную политику:

```sql
-- Временная политика для демо-режима (удалить в продакшене)
CREATE POLICY "Allow demo access" ON public.users
    FOR SELECT USING (true);
    
CREATE POLICY "Allow demo access" ON public.user_balance
    FOR SELECT USING (true);
    
CREATE POLICY "Allow demo access" ON public.categories
    FOR SELECT USING (true);
    
CREATE POLICY "Allow demo access" ON public.transactions
    FOR SELECT USING (true);
    
CREATE POLICY "Allow demo access" ON public.goals
    FOR SELECT USING (true);
    
CREATE POLICY "Allow demo access" ON public.savings_goals
    FOR SELECT USING (true);
```

## 9. Тестирование подключения

После настройки:

1. Запустите приложение
2. Приложение автоматически подключится к демо-пользователю
3. Проверьте, что баланс отображается корректно (10800.00 RUB)
4. Добавьте тестовые транзакции и категории

## Примечания

- Убедитесь, что email confirmation отключен в настройках Authentication
- Проверьте, что все таблицы созданы корректно
- Протестируйте RLS политики
- В production используйте service role key только на бэкенде
- Для демо-режима временно отключите RLS или используйте политики выше 