

import 'failure.dart';

/// Контейнер для возврата данных или объекта Failure
class Result<T> {
  final T? _data;
  final Failure? _failure;

  Result._(this._data, this._failure);

  /// Успешное завершение с данными
  factory Result.success(T data) => Result._(data, null);

  /// Завершение с ошибкой [Failure]
  factory Result.error(Failure failure) => Result._(null, failure);

  bool get isSuccess => _failure == null;
  bool get isError => _failure != null;

  /// Возвращает данные. Вызывать только если [isSuccess] == true
  T get data => _data!;

  /// Возвращает ошибку. Вызывать только если [isError] == true
  Failure get failure => _failure!;

  /// Удобный способ обработки результата:
  /// result.fold(
  ///   (data) => print('Успех: $data'),
  ///   (error) => print('Ошибка: ${error.message}'),
  /// );
  R fold<R>(
    R Function(T data) onSuccess,
    R Function(Failure failure) onError,
  ) {
    if (isError) {
      return onError(_failure!);
    } else {
      return onSuccess(_data as T);
    }
  }

  Result<R> next<R>(Result<R> Function(T data) transform) {
    if (isError) {
      return Result.error(
          failure); // Если была ошибка, просто передаем её дальше
    }
    return transform(_data as T); // Если успех — запускаем следующую функцию
  }

  T getOrThrow() {
    if (isError) {
      // Мы выбрасываем твой кастомный объект Failure как исключение.
      // Dart позволяет делать throw для любого объекта.
      throw _failure!;
    }
    return _data as T;
  }
}
