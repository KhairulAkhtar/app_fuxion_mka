import 'package:local_auth/local_auth.dart';

abstract interface class BiometricAuthenticator {
  Future<bool> authenticate();
}

class LocalBiometricAuthenticator implements BiometricAuthenticator {
  LocalBiometricAuthenticator({LocalAuthentication? localAuthentication})
    : _localAuthentication = localAuthentication ?? LocalAuthentication();

  final LocalAuthentication _localAuthentication;

  @override
  Future<bool> authenticate() {
    return _localAuthentication.authenticate(
      localizedReason: 'Unlock to view campaign and tenant data',
      biometricOnly: true,
      persistAcrossBackgrounding: true,
    );
  }
}
