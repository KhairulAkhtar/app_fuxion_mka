import 'package:app_fuxion_mka/services/biometric_authenticator.dart';
import 'package:app_fuxion_mka/views/biometric_lock_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('keeps sensitive content locked until biometric success', (
    WidgetTester tester,
  ) async {
    final authenticator = _FakeBiometricAuthenticator([false, true]);

    await tester.pumpWidget(
      MaterialApp(
        home: BiometricLockGate(
          authenticator: authenticator,
          child: const Text('Sensitive tenant data'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sensitive tenant data'), findsNothing);
    expect(find.text('Unlock Campaign Monitor'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Sensitive tenant data'), findsOneWidget);
    expect(authenticator.calls, 2);
  });
}

class _FakeBiometricAuthenticator implements BiometricAuthenticator {
  _FakeBiometricAuthenticator(this._results);

  final List<bool> _results;
  int calls = 0;

  @override
  Future<bool> authenticate() async {
    calls++;
    return _results.removeAt(0);
  }
}
