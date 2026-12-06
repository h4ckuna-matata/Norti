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
    final l = context.l10n;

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
      await ref.read(tokenProvider.notifier).set(result.token);
      if (mounted) context.go('/');
    } on DioException catch (error) {
      if (!mounted) return;
      final apiUrl = ref.read(dioProvider).options.baseUrl;
      setState(() {
        _errorMessage = switch (error.response?.statusCode) {
          401 => l.authWrongCredentials,
          409 => l.authUsernameTaken,
          422 => l.authInvalidInput,
          _ => switch (error.type) {
            DioExceptionType.connectionTimeout => l.authConnectTimeout(apiUrl),
            DioExceptionType.receiveTimeout => l.authReceiveTimeout(apiUrl),
            DioExceptionType.connectionError => l.authUnreachable(apiUrl),
            _ => _isRegistering ? l.authSignUpFailed : l.authSignInFailed,
          },
        };
      });
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _errorMessage = _isRegistering ? l.authSignUpSaveFailed : l.authSignInSaveFailed;
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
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
                      Text('artapp', style: context.display(40, weight: 700)),
                      const SizedBox(height: Space.s),
                      Text(
                        l.authTagline,
                        style: context.mono(13),
                      ),
                      const SizedBox(height: Space.xl * 2),
                      Text(
                        _isRegistering ? l.authSignUpTitle : l.authSignInTitle,
                        style: context.display(28, weight: 600),
                      ),
                      const SizedBox(height: Space.s),
                      Text(
                        _isRegistering ? l.authSignUpSubtitle : l.authSignInSubtitle,
                        style: context.mono(12),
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
                        style: context.display(15),
                        decoration: InputDecoration(
                          labelText: l.authUsername,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null ||
                              !RegExp(r'^[a-zA-Z0-9_.]{3,30}$')
                                  .hasMatch(value)) {
                            return l.authUsernameInvalid;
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
                        style: context.display(15),
                        decoration: InputDecoration(
                          labelText: l.authPassword,
                          border: const OutlineInputBorder(),
                          suffixIcon: AppIconButton(
                            icon: _hidePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                            tooltip: _hidePassword ? l.authShowPassword : l.authHidePassword,
                            onPressed: () =>
                                setState(() => _hidePassword = !_hidePassword),
                          ),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.length < 8 ||
                              value.length > 128) {
                            return l.authPasswordInvalid;
                          }
                          return null;
                        },
                        onChanged: (_) => setState(() => _errorMessage = null),
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: Space.l),
                        Text(
                          _errorMessage!,
                          style: context.mono(12, color: Theme.of(context).colorScheme.error),
                        ),
                      ],
                      const SizedBox(height: Space.xl),
                      AppButton(
                        label: _isSubmitting
                            ? l.authPleaseWait
                            : _isRegistering
                            ? l.authSignUp
                            : l.authSignIn,
                        onPressed: _isSubmitting ? null : _submitCredentials,
                      ),
                      AppButton(
                        kind: AppButtonKind.quiet,
                        label: _isRegistering ? l.authHaveAccount : l.authNoAccount,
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
