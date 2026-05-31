// ============================================================
// IQBAL TRADERS — Custom Exceptions
// ============================================================

class AppException implements Exception {
  final String message;
  const AppException(this.message);
  @override
  String toString() => message;
}

class InsufficientStockException extends AppException {
  const InsufficientStockException(String msg) : super(msg);
}

class DatabaseException extends AppException {
  const DatabaseException(String msg) : super(msg);
}

class BackupException extends AppException {
  const BackupException(String msg) : super(msg);
}
