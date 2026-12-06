import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api/generated/api.dart';

// localhost works on Linux, and on Android devices after `adb reverse tcp:8000 tcp:8000`.
const apiBaseUrl = 'http://localhost:8000';
const authTokenKey = 'auth_token';

String resolveApiBaseUrl({required String dartDefine, String? dotenvValue}) {
  if (dartDefine.isNotEmpty) return dartDefine;
  if (dotenvValue != null && dotenvValue.isNotEmpty) return dotenvValue;
  return apiBaseUrl;
}

/// The API address resolved at startup; overridden in main.
final baseUrlProvider = Provider<String>((ref) => apiBaseUrl);

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

/// Bearer token for the API; null means signed out. Saved in secure storage.
class TokenNotifier extends Notifier<String?> {
  TokenNotifier([this._saved]);

  final String? _saved;

  @override
  String? build() => _saved;

  Future<void> set(String? token) async {
    final storage = ref.read(secureStorageProvider);
    if (token == null) {
      await storage.delete(key: authTokenKey);
    } else {
      await storage.write(key: authTokenKey, value: token);
    }
    state = token;
  }
}

final tokenProvider = NotifierProvider<TokenNotifier, String?>(TokenNotifier.new);

Dio createDio({String? baseUrl, String? token}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl ?? apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  if (token != null) dio.options.headers['Authorization'] = 'Bearer $token';
  return dio;
}

final dioProvider = Provider<Dio>(
  (ref) => createDio(baseUrl: ref.watch(baseUrlProvider), token: ref.watch(tokenProvider)),
);

final apiProvider = Provider<Api>((ref) => Api(ref.watch(dioProvider)));

/// The signed-in profile; fails (401) when signed out.
final meProvider = FutureProvider<ProfileOut>((ref) {
  ref.watch(tokenProvider);
  return ref.watch(apiProvider).auth.getMe();
});

final citiesProvider = FutureProvider<List<CityOut>>((ref) => ref.watch(apiProvider).cities.listCities());

/// Name of a city by id; null while the cities load or when the id is null or unknown.
final cityNameProvider = Provider.family<String?, int?>((ref, id) {
  final cities = ref.watch(citiesProvider).value ?? const <CityOut>[];
  return cities.where((c) => c.id == id).firstOrNull?.name;
});

/// Full URL of a file the API stores under /media.
String mediaUrl(String baseUrl, String path) => '$baseUrl/media/$path';
