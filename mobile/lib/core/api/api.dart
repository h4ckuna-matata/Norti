import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dio.dart';
import 'generated/api.dart';

final apiProvider = Provider<Api>((ref) => Api(ref.watch(dioProvider)));
