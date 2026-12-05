import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api/generated/api.dart';

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000',
);
const authTokenKey = 'auth_token';

String resolveApiBaseUrl({required String dartDefine, String? dotenvValue}) {
  if (dartDefine.isNotEmpty) return dartDefine;
  if (dotenvValue != null && dotenvValue.isNotEmpty) return dotenvValue;
  return apiBaseUrl;
}

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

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

final dioProvider = Provider<Dio>((ref) => createDio());

final apiProvider = Provider<Api>((ref) => Api(ref.watch(dioProvider)));
