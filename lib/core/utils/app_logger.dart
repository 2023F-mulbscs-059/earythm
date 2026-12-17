import 'dart:developer' as developer;

/// Central logger. Never use print() in EARYTHM.
abstract final class AppLogger {
  static const _name = 'EARYTHM';

  static void debug(String message) =>
      developer.log(message, name: _name, level: 500);

  static void info(String message) =>
      developer.log(message, name: _name, level: 800);

  static void warning(String message, [Object? error]) => developer.log(
        message,
        name: _name,
        level: 900,
        error: error,
      );

  static void error(String message, [Object? error, StackTrace? stack]) =>
      developer.log(
        message,
        name: _name,
        level: 1000,
        error: error,
        stackTrace: stack,
      );
}
