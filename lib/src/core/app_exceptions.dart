import 'app_failure.dart';

sealed class AppException extends AppFailure {
  const AppException(
    super.userMessage, {
    super.technicalMessage,
    super.cause,
    this.retryable = false,
  });

  final bool retryable;
}

class DatabaseAppException extends AppException {
  const DatabaseAppException(
    super.userMessage, {
    super.technicalMessage,
    super.cause,
    super.retryable = true,
  });
}

class SecurityAppException extends AppException {
  const SecurityAppException(
    super.userMessage, {
    super.technicalMessage,
    super.cause,
    super.retryable = false,
  });
}

class NotificationAppException extends AppException {
  const NotificationAppException(
    super.userMessage, {
    super.technicalMessage,
    super.cause,
    super.retryable = true,
  });
}

class AuthenticationAppException extends AppException {
  const AuthenticationAppException(
    super.userMessage, {
    super.technicalMessage,
    super.cause,
    super.retryable = true,
  });
}

class BackupAppException extends AppException {
  const BackupAppException(
    super.userMessage, {
    super.technicalMessage,
    super.cause,
    super.retryable = true,
  });
}

class NetworkAppException extends AppException {
  const NetworkAppException(
    super.userMessage, {
    super.technicalMessage,
    super.cause,
    super.retryable = true,
  });
}

class ValidationAppException extends AppException {
  const ValidationAppException(
    super.userMessage, {
    super.technicalMessage,
    super.cause,
  });
}

class PermissionAppException extends AppException {
  const PermissionAppException(
    super.userMessage, {
    super.technicalMessage,
    super.cause,
    super.retryable = true,
  });
}
