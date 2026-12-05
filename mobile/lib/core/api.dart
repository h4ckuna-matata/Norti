import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../main.dart';
import 'api/generated/api.dart';

/// Bearer token for the API; null means signed out. Kept in memory only.
class TokenNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? token) => state = token;
}

final tokenProvider = NotifierProvider<TokenNotifier, String?>(TokenNotifier.new);

final dioProvider = Provider((ref) {
  final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = ref.read(tokenProvider);
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
    ),
  );
  return dio;
});

final apiProvider = Provider<Api>((ref) => Api(ref.watch(dioProvider)));

/// The signed-in profile; fails (401) when signed out.
final meProvider = FutureProvider<ProfileOut>((ref) {
  ref.watch(tokenProvider);
  return ref.watch(apiProvider).auth.getMe();
});

/// Full URL of a file the API stores under /media.
String mediaUrl(String path) => '$apiBaseUrl/media/$path';
