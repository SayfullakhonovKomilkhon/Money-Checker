# Инструкции по интеграции Supabase SDK

## Шаг 1: Добавить Supabase SDK в Xcode

1. Откройте проект MoneyGramm в Xcode
2. Выберите проект MoneyGramm в навигаторе
3. Выберите target MoneyGramm
4. Перейдите на вкладку "Package Dependencies"
5. Нажмите "+" для добавления новой зависимости
6. Вставьте URL: `https://github.com/supabase-community/supabase-swift`
7. Нажмите "Add Package"
8. Выберите следующие продукты:
   - `Supabase`
   - `Auth`
   - `PostgREST`
   - `Realtime`
9. Нажмите "Add Package"

## Шаг 2: Обновить код для работы с реальными данными

После добавления SDK, нужно:

1. **Убрать условную компиляцию** - удалить `#if canImport(Supabase)` блоки
2. **Обновить импорты** - добавить `import Supabase` в нужные файлы
3. **Протестировать подключение** - проверить, что данные загружаются из Supabase

## Шаг 3: Настроить таблицы в Supabase

Убедитесь, что в вашем проекте Supabase есть следующие таблицы:

### Таблица `users`
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Таблица `user_balance`
```sql
CREATE TABLE user_balance (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  balance DECIMAL(10,2) DEFAULT 0,
  currency TEXT DEFAULT 'USD',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Таблица `transactions`
```sql
CREATE TABLE transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  amount DECIMAL(10,2) NOT NULL,
  description TEXT,
  transaction_date DATE NOT NULL,
  category TEXT,
  type TEXT CHECK (type IN ('income', 'expense')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Таблица `goals`
```sql
CREATE TABLE goals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  title TEXT NOT NULL,
  target_amount DECIMAL(10,2) NOT NULL,
  current_amount DECIMAL(10,2) DEFAULT 0,
  due_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Таблица `savings_goals`
```sql
CREATE TABLE savings_goals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  title TEXT NOT NULL,
  target_amount DECIMAL(10,2) NOT NULL,
  current_amount DECIMAL(10,2) DEFAULT 0,
  monthly_contribution DECIMAL(10,2) DEFAULT 0,
  deadline DATE,
  category TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

## Шаг 4: Настроить Row Level Security (RLS)

Для каждой таблицы включите RLS и создайте политики:

```sql
-- Включить RLS для всех таблиц
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_balance ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE savings_goals ENABLE ROW LEVEL SECURITY;

-- Политики для users
CREATE POLICY "Users can view own profile" ON users
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON users
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);

-- Политики для user_balance
CREATE POLICY "Users can view own balance" ON user_balance
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own balance" ON user_balance
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own balance" ON user_balance
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Политики для transactions
CREATE POLICY "Users can view own transactions" ON transactions
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own transactions" ON transactions
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own transactions" ON transactions
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own transactions" ON transactions
  FOR DELETE USING (auth.uid() = user_id);

-- Политики для goals
CREATE POLICY "Users can view own goals" ON goals
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own goals" ON goals
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own goals" ON goals
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own goals" ON goals
  FOR DELETE USING (auth.uid() = user_id);

-- Политики для savings_goals
CREATE POLICY "Users can view own savings goals" ON savings_goals
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own savings goals" ON savings_goals
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own savings goals" ON savings_goals
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own savings goals" ON savings_goals
  FOR DELETE USING (auth.uid() = user_id);
```

## Шаг 5: Обновить код приложения

После добавления SDK нужно обновить следующие файлы:

1. **SupabaseManager.swift** - убрать условную компиляцию
2. **Config.swift** - убедиться, что URL и ключи правильные
3. **Все ViewModels** - обновить для работы с реальными данными

## Шаг 6: Тестирование

1. Запустите приложение
2. Попробуйте войти с существующим аккаунтом
3. Проверьте, что данные загружаются из Supabase
4. Протестируйте создание новых транзакций и целей

## Текущий статус

✅ **Модели данных обновлены** - Соответствуют структуре таблиц Supabase
✅ **SupabaseManager готов** - Настроен для работы с реальными данными
✅ **Конфигурация готова** - URL и ключи настроены
⏳ **SDK не добавлен** - Нужно добавить через Xcode
⏳ **Таблицы не созданы** - Нужно создать в Supabase Dashboard 