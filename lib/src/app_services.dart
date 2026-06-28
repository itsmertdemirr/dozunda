import 'data/app_database.dart';
import 'data/medication_repository.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/security_service.dart';

class AppServices {
  AppServices._({
    required this.security,
    required this.database,
    required this.repository,
    required this.auth,
    required this.notifications,
  });

  factory AppServices.production() {
    final security = SecurityService();
    final database = AppDatabase(security);
    return AppServices._(
      security: security,
      database: database,
      repository: MedicationRepository(database),
      auth: AuthService(),
      notifications: NotificationService(),
    );
  }

  final SecurityService security;
  final AppDatabase database;
  final MedicationRepository repository;
  final AuthService auth;
  final NotificationService notifications;

  Future<void> dispose() => database.close();
}
