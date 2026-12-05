import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../ui/ui.dart';

/// Dummy sign-in: paste a token from the backend. Empty field continues signed out.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _token = TextEditingController();

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  void _submit() {
    final token = _token.text.trim();
    ref.read(tokenProvider.notifier).set(token.isEmpty ? null : token);
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Token', style: display(28, weight: 600)),
              const SizedBox(height: Space.l),
              TextField(
                controller: _token,
                style: mono(13, color: ink),
                decoration: const InputDecoration(hintText: 'Bearer token'),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: Space.l),
              AppButton(label: 'Zaloguj', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
