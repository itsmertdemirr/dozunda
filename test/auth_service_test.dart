import 'package:dozunda/src/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthenticationClient implements AuthenticationClient {
  bool supported = true;
  bool authenticated = true;
  bool throwOnAuth = false;
  bool stopped = false;

  @override
  Future<bool> isDeviceSupported() async => supported;

  @override
  Future<bool> authenticate({required String reason}) async {
    if (throwOnAuth) throw StateError('platform error');
    return authenticated;
  }

  @override
  Future<void> stopAuthentication() async => stopped = true;
}

void main() {
  test('unsupported device fails closed', () async {
    final client = FakeAuthenticationClient()..supported = false;
    final result = await AuthService(client: client).authenticate();
    expect(result, AuthenticationResult.unavailable);
  });

  test('cancelled authentication does not unlock', () async {
    final client = FakeAuthenticationClient()..authenticated = false;
    final result = await AuthService(client: client).authenticate();
    expect(result, AuthenticationResult.cancelled);
  });

  test('platform failure returns failed instead of authenticated', () async {
    final client = FakeAuthenticationClient()..throwOnAuth = true;
    final result = await AuthService(client: client).authenticate();
    expect(result, AuthenticationResult.failed);
  });
}
