import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

// Overridden in main() because the cookie jar needs an async path lookup.
final dioProvider = Provider<Dio>((ref) => throw UnimplementedError());

Future<Dio> createDio(String baseUrl) async {
  final dir = await getApplicationSupportDirectory();
  final jar = PersistCookieJar(storage: FileStorage('${dir.path}/cookies'));
  return Dio(BaseOptions(baseUrl: baseUrl))..interceptors.add(CookieManager(jar));
}
