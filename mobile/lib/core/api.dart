import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../main.dart';
import 'api/generated/api.dart';

final dioProvider = Provider((ref) => Dio(BaseOptions(baseUrl: apiBaseUrl)));

final apiProvider = Provider<Api>((ref) => Api(ref.watch(dioProvider)));
