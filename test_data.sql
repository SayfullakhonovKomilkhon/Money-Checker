-- Тестовые данные для MoneyGramm

-- 1. Создаем тестового пользователя
INSERT INTO public.users (id, full_name, avatar_url, email, created_at)
VALUES (
    '79594d62-5472-4d5a-8743-86788f8b8b8b',
    'Demo User',
    NULL,
    'demo@example.com',
    NOW()
) ON CONFLICT (id) DO NOTHING;

-- 2. Создаем баланс пользователя (как на скриншоте)
INSERT INTO public.user_balance (id, user_id, amount, created_at, updated_at)
VALUES (
    '08d45116-dfa9-4676-9e6c-930659b70b8b',
    '79594d62-5472-4d5a-8743-86788f8b8b8b',
    10800.00,
    '2025-07-04 11:48:39+00',
    '2025-07-05 09:57:47.107+00'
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
INSERT INTO public.transactions (id, user_id, amount, description, transaction_date, category_id, type, input_method, created_at)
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

-- 5. Создаем тестовые цели
INSERT INTO public.goals (id, user_id, title, target_amount, current_amount, due_date, created_at)
VALUES 
    (gen_random_uuid(), '79594d62-5472-4d5a-8743-86788f8b8b8b', 'Накопить на отпуск', 50000.00, 15000.00, '2024-08-01', NOW()),
    (gen_random_uuid(), '79594d62-5472-4d5a-8743-86788f8b8b8b', 'Купить машину', 1500000.00, 300000.00, '2025-01-01', NOW())
ON CONFLICT DO NOTHING;

-- 6. Создаем сберегательные цели
INSERT INTO public.savings_goals (id, user_id, title, target_amount, current_amount, due_date, created_at)
VALUES 
    (gen_random_uuid(), '79594d62-5472-4d5a-8743-86788f8b8b8b', 'Резервный фонд', 100000.00, 25000.00, '2024-12-31', NOW())
ON CONFLICT DO NOTHING; 