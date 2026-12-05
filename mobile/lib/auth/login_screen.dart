import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/auth/models/credentials.dart';
import '../ui/ui.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  var _hidePassword = true;
  var _isSubmitting = false;
  var _isRegistering = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitCredentials() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final auth = ref.read(apiProvider).auth;
      final credentials = Credentials(
        username: _usernameController.text,
        password: _passwordController.text,
      );
      final result = _isRegistering
          ? await auth.signUp(body: credentials)
          : await auth.signIn(body: credentials);
      await ref
          .read(secureStorageProvider)
          .write(key: authTokenKey, value: result.token);
      ref.read(dioProvider).options.headers['Authorization'] =
          'Bearer ${result.token}';
      if (mounted) context.go('/');
    } on DioException catch (error) {
      if (!mounted) return;
      final apiUrl = ref.read(dioProvider).options.baseUrl;
      setState(() {
        _errorMessage = switch (error.response?.statusCode) {
          401 => 'The username or password is incorrect.',
          409 => 'That username is already taken.',
          422 => 'Enter a valid username and a password of 8-128 characters.',
          _ => switch (error.type) {
            DioExceptionType.connectionTimeout =>
              'Connection to $apiUrl timed out. Check the API address and backend.',
            DioExceptionType.receiveTimeout =>
              'The API at $apiUrl did not respond in time.',
            DioExceptionType.connectionError =>
              'Cannot reach $apiUrl. For a phone, use your computer LAN IP.',
            _ =>
              _isRegistering
                  ? 'Account creation failed. Please try again.'
                  : 'Sign-in failed. Please try again.',
          },
        };
      });
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _errorMessage = _isRegistering
            ? 'Your account could not be saved securely. Try again.'
            : 'Your sign-in could not be saved securely. Try again.';
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('artapp', style: display(40, weight: 700)),
                      const SizedBox(height: Space.s),
                      Text(
                        'A place for art worth passing on.',
                        style: mono(13),
                      ),
                      const SizedBox(height: Space.xl * 2),
                      Text(
                        _isRegistering ? 'Create your account' : 'Welcome back',
                        style: display(28, weight: 600),
                      ),
                      const SizedBox(height: Space.s),
                      Text(
                        _isRegistering
                            ? 'Join to discover and share artwork.'
                            : 'Sign in to discover and share artwork.',
                        style: mono(12),
                      ),
                      const SizedBox(height: Space.xl),
                      TextFormField(
                        controller: _usernameController,
                        autofillHints: [
                          _isRegistering
                              ? AutofillHints.newUsername
                              : AutofillHints.username,
                        ],
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        style: display(15),
                        decoration: const InputDecoration(
                          labelText: 'Username',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null ||
                              !RegExp(r'^[a-zA-Z0-9_.]{3,30}$')
                                  .hasMatch(value)) {
                            return 'Use 3-30 letters, numbers, underscores, or periods.';
                          }
                          return null;
                        },
                        onChanged: (_) => setState(() => _errorMessage = null),
                      ),
                      const SizedBox(height: Space.l),
                      TextFormField(
                        controller: _passwordController,
                        autofillHints: [
                          _isRegistering
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        obscureText: _hidePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submitCredentials(),
                        style: display(15),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          border: const OutlineInputBorder(),
                          suffixIcon: AppIconButton(
                            icon: _hidePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                            tooltip: _hidePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () =>
                                setState(() => _hidePassword = !_hidePassword),
                          ),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.length < 8 ||
                              value.length > 128) {
                            return 'Password must be 8-128 characters.';
                          }
                          return null;
                        },
                        onChanged: (_) => setState(() => _errorMessage = null),
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: Space.l),
                        Text(
                          _errorMessage!,
                          style: mono(12, color: Colors.red.shade800),
                        ),
                      ],
                      const SizedBox(height: Space.xl),
                      AppButton(
                        label: _isSubmitting
                            ? 'Please wait...'
                            : _isRegistering
                            ? 'Create account'
                            : 'Sign in',
                        onPressed: _isSubmitting ? null : _submitCredentials,
                      ),
                      AppButton(
                        kind: AppButtonKind.quiet,
                        label: _isRegistering
                            ? 'Already have an account? Sign in'
                            : 'Create an account',
                        onPressed: _isSubmitting
                            ? null
                            : () => setState(() {
                                _isRegistering = !_isRegistering;
                                _errorMessage = null;
                              }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
