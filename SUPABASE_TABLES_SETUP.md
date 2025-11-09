# Настройка таблиц в Supabase для MoneyGramm

## Проблема
Приложение работает в демо-режиме, потому что таблицы в Supabase не созданы или не настроены правильно.

## Решение

### 1. Откройте Supabase Dashboard
1. Перейдите на [supabase.com](https://supabase.com)
2. Войдите в свой аккаунт
3. Откройте проект: `mychlqklujobmqjwwpol`

### 2. Создайте таблицы через SQL Editor

Откройте **SQL Editor** в левом меню и выполните следующие команды:

#### Создание таблиц:

```sql
-- Таблица пользователей (расширение auth.users)
CREATE TABLE public.users (
    id UUID REFERENCES auth.users NOT NULL PRIMARY KEY,
    full_name TEXT,
    avatar_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Баланс пользователя
CREATE TABLE public.user_balance (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) NOT NULL,
    amount DECIMAL(15,2) DEFAULT 0,
    currency TEXT DEFAULT 'USD',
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
    category_id UUID REFERENCES public.categories(id) NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    description TEXT NOT NULL,
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('income', 'expense')),
    input_method TEXT NOT NULL CHECK (input_method IN ('manual', 'automatic', 'import')),
    transaction_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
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

#### Настройка Row Level Security (RLS):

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

#### Триггеры для автоматического обновления:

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

### 3. Добавьте тестовые данные

Выполните SQL скрипт из файла `test_data.sql` в SQL Editor:

```sql
-- Тестовые данные для MoneyGramm

-- 1. Создаем тестового пользователя
INSERT INTO public.users (id, full_name, avatar_url, created_at)
VALUES (
    '79594d62-5472-4d5a-8743-86788f8b8b8b',
    'Demo User',
    NULL,
    NOW()
) ON CONFLICT (id) DO NOTHING;

-- 2. Создаем баланс пользователя
INSERT INTO public.user_balance (id, user_id, amount, currency, created_at, updated_at)
VALUES (
    '08d45116-dfa9-4676-9e6c-930659b70b8b',
    '79594d62-5472-4d5a-8743-86788f8b8b8b',
    10800.00,
    'RUB',
    NOW(),
    NOW()
) ON CONFLICT (id) DO UPDATE SET
    amount = EXCLUDED.amount,
    updated_at = EXCLUDED.updated_at;

-- 3. Создаем категории
INSERT INTO public.categories (id, user_id, name, icon, color, created_at)
VALUES 
    (gen_random_uuid(), '79594d62-5472-4d5a-8743-86788f8b8b8b', 'Продукты', 'cart.fill', '007AFF', NOW()),
    (gen_random_uuid(), '79594d62-5472-4d5a-8743-86788f8b8b8b', 'Транспорт', 'car.fill', 'FF3B30', NOW()),
    (gen_random_uuid(), '79594d62-5472-4d5a-8743-86788f8b8b8b', 'Развлечения', 'gamecontroller.fill', 'FF9500', NOW()),
    (gen_random_uuid(), '79594d62-5472-4d5a-8743-86788f8b8b8b', 'Здоровье', 'heart.fill', 'FF2D92', NOW()),
    (gen_random_uuid(), '79594d62-5472-4d5a-8743-86788f8b8b8b', 'Зарплата', 'briefcase.fill', '4CAF50', NOW())
ON CONFLICT DO NOTHING;

-- 4. Создаем тестовые транзакции
WITH category_ids AS (
    SELECT id FROM public.categories 
    WHERE user_id = '79594d62-5472-4d5a-8743-86788f8b8b8b'
    LIMIT 5
)
INSERT INTO public.transactions (id, user_id, amount, description, transaction_date, category_id, transaction_type, input_method, created_at)
SELECT 
    gen_random_uuid(),
    '79594d62-5472-4d5a-8743-86788f8b8b8b',
    CASE 
        WHEN t.type = 'income' THEN 15000.00
        ELSE 150.00
    END,
    CASE 
        WHEN t.type = 'income' THEN 'Зарплата'
        ELSE 'Покупка продуктов'
    END,
    NOW() - (t.days_ago || ' days')::interval,
    c.id,
    t.type,
    'manual',
    NOW()
FROM category_ids c
CROSS JOIN (
    VALUES 
        ('income', 0),
        ('expense', 1),
        ('expense', 2),
        ('expense', 3)
) AS t(type, days_ago)
ON CONFLICT DO NOTHING;
```

### 4. Проверьте настройки аутентификации

1. Перейдите в **Authentication** → **Settings**
2. Убедитесь, что **Email confirmations** отключены для демо-режима
3. В **URL Configuration** добавьте:
   - Site URL: `http://localhost:3000`
   - Redirect URLs: `http://localhost:3000/auth/callback`

### 4.1. Временные политики для демо-режима (ВАЖНО!)

Для работы приложения в демо-режиме без аутентификации добавьте временные политики:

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

**⚠️ ВНИМАНИЕ:** Эти политики позволяют доступ к данным без аутентификации. Удалите их в продакшене!

### 5. Тестирование

После создания таблиц:

1. Запустите приложение
2. Проверьте консоль на наличие отладочных сообщений
3. Приложение должно подключиться к Supabase и загрузить реальные данные

### 6. Устранение проблем

Если приложение все еще работает в демо-режиме:

1. Проверьте консоль на наличие ошибок подключения
2. Убедитесь, что все таблицы созданы
3. Проверьте RLS политики
4. Убедитесь, что тестовые данные добавлены

## Примечания

- Все таблицы должны быть в схеме `public`
- RLS политики должны быть настроены правильно
- Тестовые данные должны соответствовать структуре таблиц
- Приложение автоматически переключится на реальные данные после настройки 