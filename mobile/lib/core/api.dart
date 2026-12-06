import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../main.dart';
import 'api/generated/api.dart';

// Without timeouts an unreachable backend leaves the app loading forever.
final dioProvider = Provider(
  (ref) => Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 15),
    ),
  ),
);

final apiProvider = Provider<Api>((ref) => Api(ref.watch(dioProvider)));
