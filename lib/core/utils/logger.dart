import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';

final appLogger = Logger(
  printer: PrettyPrinter(
    methodCount: 2,
    errorMethodCount: 8,
    lineLength: 120,
    colors: true,
    printEmojis: true,
  ),
  // Only log in debug mode
  level: kDebugMode ? Level.debug : Level.warning,
);
