import 'package:flutter/material.dart';

import 'package:app_fuxion_mka/services/biometric_authenticator.dart';

class BiometricLockGate extends StatefulWidget {
  const BiometricLockGate({
    super.key,
    required this.authenticator,
    required this.child,
  });

  final BiometricAuthenticator authenticator;
  final Widget child;

  @override
  State<BiometricLockGate> createState() => _BiometricLockGateState();
}

class _BiometricLockGateState extends State<BiometricLockGate> {
  bool _isAuthenticating = false;
  bool _isUnlocked = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;
    setState(() {
      _isAuthenticating = true;
      _error = null;
    });

    try {
      final authenticated = await widget.authenticator.authenticate();
      if (!mounted) return;
      setState(() {
        _isUnlocked = authenticated;
        _isAuthenticating = false;
        if (!authenticated) {
          _error = 'Authentication was not completed. Try again to continue.';
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isUnlocked = false;
        _isAuthenticating = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isUnlocked) return widget.child;

    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.fingerprint,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  'Unlock Campaign Monitor',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _error?.toString() ??
                      'Authenticate with Face ID or Touch ID to view sensitive tenant data.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                if (_isAuthenticating)
                  const CircularProgressIndicator()
                else
                  FilledButton.icon(
                    onPressed: _authenticate,
                    icon: const Icon(Icons.lock_open),
                    label: const Text('Try again'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
