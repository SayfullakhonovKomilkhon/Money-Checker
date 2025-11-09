# Исправление ошибок линковки Supabase

## Проблема
Ошибки "Undefined symbol" указывают на то, что Supabase SDK не подключен к Xcode проекту.

## Решение

### 1. Добавить Supabase SDK в Xcode проект

1. Откройте проект `MoneyGramm.xcodeproj` в Xcode
2. Выберите проект в навигаторе (корневой элемент)
3. Выберите target `MoneyGramm`
4. Перейдите на вкладку "Package Dependencies"
5. Нажмите "+" для добавления новой зависимости
6. Вставьте URL: `https://github.com/supabase-community/supabase-swift`
7. Нажмите "Add Package"
8. Выберите версию "Up to Next Major" с версии 2.29.3
9. Нажмите "Add Package"

### 2. Добавить зависимость в target

1. После добавления пакета, выберите target `MoneyGramm`
2. Перейдите на вкладку "General"
3. В разделе "Frameworks, Libraries, and Embedded Content"
4. Нажмите "+" и добавьте:
   - `Supabase`
   - `Auth`
   - `PostgREST`
   - `Realtime`
   - `Storage`

### 3. Проверить импорты в коде

Убедитесь, что в файлах используются правильные импорты:

```swift
import Supabase
import Auth
import PostgREST
```

### 4. Очистить и пересобрать проект

1. Product → Clean Build Folder (Cmd+Shift+K)
2. Product → Build (Cmd+B)

## Альтернативное решение через командную строку

Если Xcode не работает, можно добавить зависимость через командную строку:

```bash
cd "/Users/mac/Desktop/first ios app /MoneyGramm"
xcodebuild -resolvePackageDependencies
```

## Проверка

После выполнения этих шагов ошибки линковки должны исчезнуть, и проект должен успешно компилироваться. 