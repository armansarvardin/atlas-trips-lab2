# Диагностика ошибки разбора валюты

**Симптом.** Каталог падает при ответе с числовым кодом валюты. Для воспроизведения в отдельной копии парсера проверку типа заменили на `return value as T` и вызвали `Currency.fromJson({'code': 42, 'name': 'Tenge'})`. Ниже фактический стек запуска Dart. В путях опущен общий временный каталог.

```text
Unhandled exception:
type 'int' is not a subtype of type 'String?' in type cast
#0 field (lib/core/api/json_fields.dart:6:16)
#1 new Currency.fromJson (lib/features/catalogue/currency.dart:8:5)
#2 main (reproduce.dart:3:12)
```

**Первый кадр приложения.** В строке 6, столбце 16 выполнялось принудительное приведение типа. Кадр 1 указывает на поле `code`, для которого API обещает строку или null. Число в другом поле, например в `population`, допустимо.

**Исправление.** Функция `field<T>` проверяет `value is T` и при несовпадении выбрасывает `BadResponseException('country.currencies.code')`. Модель списка переводит это исключение в видимое состояние ошибки с Retry. Тест `currency round-trips and nullable values survive` ловит подмену обратно на прямое приведение.

```sh
flutter test test/features/catalogue/catalogue_test.dart
```
