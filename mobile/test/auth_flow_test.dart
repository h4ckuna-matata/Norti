import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:artapp/app/app.dart';
import 'package:artapp/core/api.dart';
import 'package:artapp/feed/feed_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sign out revokes the bearer session and clears local auth', (
    tester,
  ) async {
    final adapter = _RecordingAdapter();
    final storage = _MemorySecureStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenProvider.overrideWith(() => TokenNotifier('session-token')),
          dioProvider.overrideWith(
            (ref) => createDio(token: ref.watch(tokenProvider))..httpClientAdapter = adapter,
          ),
          secureStorageProvider.overrideWithValue(storage),
          feedProvider.overrideWith((ref) async => []),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Wyloguj'));
    await tester.pumpAndSettle();

    expect(find.text('Witaj ponownie'), findsOneWidget);
    final signOut = adapter.requests.singleWhere((r) => r.path == '/auth/sign-out');
    expect(signOut.method, 'POST');
    expect(signOut.headers['Authorization'], 'Bearer session-token');
    expect(storage.deletedKey, authTokenKey);
    final container = ProviderScope.containerOf(tester.element(find.byType(App)));
    expect(container.read(tokenProvider), isNull);
  });
}

class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString('', 204);
  }

  @override
  void close({bool force = false}) {}
}

class _MemorySecureStorage extends FlutterSecureStorage {
  String? deletedKey;

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    deletedKey = key;
  }
}
