import 'package:local_auth/local_auth.dart';

import '../core/app_logger.dart';

enum AuthenticationResult {
  authenticated,
  cancelled,
  unavailable,
  failed,
}

abstract interface class AuthenticationClient {
  Future<bool> isDeviceSupported();
  Future<bool> authenticate({required String reason});
  Future<void> stopAuthentication();
}

class LocalAuthenticationClient implements AuthenticationClient {
  LocalAuthenticationClient({LocalAuthentication? authentication})
      : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  @override
  Future<bool> isDeviceSupported() => _authentication.isDeviceSupported();

  @override
  Future<bool> authenticate({required String reason}) =>
      _authentication.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );

  @override
  Future<void> stopAuthentication() =>
      _authentication.stopAuthentication();
}

/// Cihazın yerel kimlik doğrulamasını güvenli ve fail-closed biçimde yönetir.
class AuthService {
  AuthService({AuthenticationClient? client})
      : _client = client ?? LocalAuthenticationClient();

  final AuthenticationClient _client;

  Future<bool> canAuthenticate() async {
    try {
      return await _client.isDeviceSupported();
    } on LocalAuthException catch (error, stackTrace) {
      AppLogger.warning(
        'Cihaz kimlik doğrulama desteği okunamadı: ${error.code}',
        error,
        stackTrace,
      );
      return false;
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Cihaz kimlik doğrulama desteği okunamadı',
        error,
        stackTrace,
      );
      return false;
    }
  }

  Future<AuthenticationResult> authenticate({
    String reason = 'İlaç planınıza erişmek için kimliğinizi doğrulayın.',
  }) async {
    try {
      if (!await canAuthenticate()) return AuthenticationResult.unavailable;
      final authenticated = await _client.authenticate(reason: reason);
      return authenticated
          ? AuthenticationResult.authenticated
          : AuthenticationResult.cancelled;
    } on LocalAuthException catch (error, stackTrace) {
      AppLogger.warning(
        'Kimlik doğrulama tamamlanamadı: ${error.code}',
        error,
        stackTrace,
      );
      return AuthenticationResult.failed;
    } catch (error, stackTrace) {
      AppLogger.warning('Kimlik doğrulama tamamlanamadı', error, stackTrace);
      return AuthenticationResult.failed;
    }
  }

  Future<void> cancelAuthentication() async {
    try {
      await _client.stopAuthentication();
    } catch (error, stackTrace) {
      AppLogger.warning('Kimlik doğrulama kapatılamadı', error, stackTrace);
    }
  }
}
