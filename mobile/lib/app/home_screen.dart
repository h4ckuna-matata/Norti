import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/api.dart';

final healthProvider = FutureProvider<String>(
  (ref) async => (await ref.watch(apiProvider).health.getHealth()).status,
);

/// Placeholder: shows whether the app can reach the backend.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('artapp')),
      body: Center(
        child: health.when(
          data: (status) => Text('Backend: $status'),
          loading: () => const CircularProgressIndicator(),
          error: (e, _) => Text('Backend error: $e'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.invalidate(healthProvider),
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
